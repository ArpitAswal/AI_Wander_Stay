import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_state.dart';
import 'package:wanderstay/features/booking/domain/entities/booking_record.dart';
import 'package:wanderstay/features/booking/domain/repositories/booking_repository.dart';
import 'package:wanderstay/features/booking/presentation/viewmodels/trips_state.dart';

/// App-wide singleton [Cubit] managing confirmed & pending-reconciliation
/// stay bookings (`WanderStay/data/users/{uid}/bookings/{bookingId}`).
///
/// Automatically reconciles any locally queued paid bookings whenever a user
/// session attaches (e.g. cold app launch or reconnect) using their original
/// deterministic `attemptId`-based booking document IDs.
class TripsCubit extends Cubit<TripsState> {
  /// Creates a [TripsCubit].
  TripsCubit(
    this._repository, {
    SessionCubit? sessionCubit,
  })  : _sessionCubit = sessionCubit,
        super(const TripsState()) {
    if (_sessionCubit != null) {
      _handleSession(_sessionCubit.state);
      _sessionSub = _sessionCubit.stream.listen(_handleSession);
    }
  }

  final BookingRepository _repository;
  final SessionCubit? _sessionCubit;

  StreamSubscription<SessionState>? _sessionSub;
  StreamSubscription<BookingSyncSnapshot>? _remoteSub;
  String? _activeUid;
  List<BookingRecord> _remoteBookings = const <BookingRecord>[];
  List<BookingRecord> _pendingBookings = const <BookingRecord>[];
  int _syncGeneration = 0;

  void _handleSession(SessionState sessionState) {
    final AuthUser? user = sessionState.user;
    if (sessionState.tier == AuthTier.guest || user == null) {
      if (_activeUid != null) {
        unawaited(handleSignOut());
      } else {
        _resetToEmpty();
      }
      return;
    }

    if (_activeUid == user.uid && _remoteSub != null) return;
    _attachUser(user.uid);
  }

  void _attachUser(String uid) {
    _activeUid = uid;
    final int gen = ++_syncGeneration;
    _remoteSub?.cancel();
    _remoteBookings = const <BookingRecord>[];
    _pendingBookings = const <BookingRecord>[];

    emit(
      state.copyWith(
        isLoading: true,
        clearError: true,
      ),
    );

    unawaited(_loadPendingAndReconcile(uid, gen));

    _remoteSub = _repository.watchBookings(uid).listen(
      (BookingSyncSnapshot snapshot) {
        if (isClosed || gen != _syncGeneration) return;
        _remoteBookings = snapshot.bookings;
        _emitMerged(
          isLoading: false,
          isFromCache: snapshot.isFromCache,
        );
      },
      onError: (Object error) {
        if (isClosed || gen != _syncGeneration) return;
        _emitMerged(
          isLoading: false,
          isFromCache: true,
          errorKey: error is AppFirestoreException ? error : null,
        );
      },
    );
  }

  Future<void> _loadPendingAndReconcile(String uid, int gen) async {
    try {
      _pendingBookings = await _repository.getPendingBookings(uid);
      if (isClosed || gen != _syncGeneration) return;
      _emitMerged(isLoading: false);

      if (_pendingBookings.isNotEmpty) {
        await _repository.reconcilePendingBookings(uid);
        if (isClosed || gen != _syncGeneration) return;
        _pendingBookings = await _repository.getPendingBookings(uid);
        _emitMerged(isLoading: false);
      }
    } catch (_) {
      if (isClosed || gen != _syncGeneration) return;
      _emitMerged(isLoading: false);
    }
  }

  /// Updates the live trips list immediately after Payment confirmation (whether
  /// already committed to Firestore or queued locally for reconciliation).
  void recordCommittedBookings(
    List<BookingRecord> committed, {
    required bool savedToCloud,
  }) {
    if (isClosed || committed.isEmpty) return;
    if (savedToCloud) {
      final Set<String> committedIds =
          committed.map((BookingRecord b) => b.id).toSet();
      _pendingBookings = _pendingBookings
          .where((BookingRecord p) => !committedIds.contains(p.id))
          .toList(growable: false);
      final List<BookingRecord> mergedRemote = List<BookingRecord>.from(
        _remoteBookings,
      );
      for (final BookingRecord booking in committed) {
        final int idx =
            mergedRemote.indexWhere((BookingRecord b) => b.id == booking.id);
        if (idx >= 0) {
          mergedRemote[idx] = booking;
        } else {
          mergedRemote.insert(0, booking);
        }
      }
      _remoteBookings = mergedRemote;
    } else {
      final List<BookingRecord> nextPending = List<BookingRecord>.from(
        _pendingBookings,
      );
      for (final BookingRecord booking in committed) {
        final int idx =
            nextPending.indexWhere((BookingRecord b) => b.id == booking.id);
        if (idx >= 0) {
          nextPending[idx] = booking;
        } else {
          nextPending.insert(0, booking);
        }
      }
      _pendingBookings = nextPending;
    }
    _emitMerged(isLoading: false);
  }

  /// Retries reconciling any queued local pending bookings manually.
  Future<void> reconcileNow() async {
    final String? uid = _activeUid;
    if (uid == null) return;
    await _loadPendingAndReconcile(uid, _syncGeneration);
  }

  void _emitMerged({
    bool? isLoading,
    bool? isFromCache,
    AppFirestoreException? errorKey,
  }) {
    if (isClosed) return;
    final Map<String, BookingRecord> byId = <String, BookingRecord>{};
    for (final BookingRecord remote in _remoteBookings) {
      byId[remote.id] = remote;
    }
    for (final BookingRecord pending in _pendingBookings) {
      byId.putIfAbsent(pending.id, () => pending);
    }
    final List<BookingRecord> combined = byId.values.toList()
      ..sort(
        (BookingRecord a, BookingRecord b) =>
            b.createdAtMs.compareTo(a.createdAtMs),
      );
    final bool hasPending = combined.any((BookingRecord b) => b.isPendingSync);

    emit(
      state.copyWith(
        bookings: List<BookingRecord>.unmodifiable(combined),
        isLoading: isLoading ?? state.isLoading,
        isFromCache: isFromCache ?? state.isFromCache,
        hasPendingSync: hasPending,
        errorKey: errorKey,
        clearError: errorKey == null,
      ),
    );
  }

  /// Clears in-memory and local pending bookings cleanly on sign-out.
  Future<void> handleSignOut() async {
    _syncGeneration++;
    _activeUid = null;
    await _remoteSub?.cancel();
    _remoteSub = null;
    _remoteBookings = const <BookingRecord>[];
    _pendingBookings = const <BookingRecord>[];
    await _repository.clearLocalData();
    _resetToEmpty();
  }

  void _resetToEmpty() {
    if (!isClosed) {
      emit(const TripsState());
    }
  }

  @override
  Future<void> close() async {
    await _sessionSub?.cancel();
    await _remoteSub?.cancel();
    return super.close();
  }
}
