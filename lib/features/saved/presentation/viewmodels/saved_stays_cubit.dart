import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_state.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/saved/domain/entities/saved_stay.dart';
import 'package:wanderstay/features/saved/domain/repositories/saved_stays_repository.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_state.dart';

/// App-wide singleton [Cubit] acting as the single source of truth for heart
/// bookmarks across Explore, Search, Stay Detail, and the Saved tab.
///
/// Supports immediate optimistic UI updates, per-`stayId` FIFO write
/// serialization, reversible Undo deletes on the Saved tab, local SQLite
/// persistence for guests, and owner-scoped Firestore sync for signed-in users.
class SavedStaysCubit extends Cubit<SavedStaysState> {
  /// Creates a [SavedStaysCubit] bound to [_repository] and optional
  /// [_sessionCubit] for automatic sign-in merge, cloud sync, and sign-out wipe.
  SavedStaysCubit(
    this._repository, {
    SessionCubit? sessionCubit,
    DateTime Function()? now,
    this.offlineDebounceDuration = const Duration(milliseconds: 1500),
  })  : _sessionCubit = sessionCubit,
        _now = now ?? DateTime.now,
        super(const SavedStaysState()) {
    _localSub = _repository.watchSavedStays().listen(
      (List<SavedStay> stays) {
        if (isClosed) return;
        _latestLocal = stays;
        _emitResolved(stays, isLoading: false);
      },
      onError: (_) {
        if (!isClosed) {
          emit(state.copyWith(isLoading: false));
        }
      },
    );

    if (_sessionCubit != null) {
      _handleSessionState(_sessionCubit.state);
      _sessionSub = _sessionCubit.stream.listen(_handleSessionState);
    }
  }

  /// Delay before surfacing `isOfflineCache = true` so brief initial cache
  /// snapshots while online never flash the offline banner.
  final Duration offlineDebounceDuration;

  final SavedStaysRepository _repository;
  final SessionCubit? _sessionCubit;
  final DateTime Function() _now;

  StreamSubscription<List<SavedStay>>? _localSub;
  StreamSubscription<SessionState>? _sessionSub;
  StreamSubscription<SavedSyncSnapshot>? _remoteSub;

  String? _activeUid;
  List<SavedStay> _latestLocal = const <SavedStay>[];
  final Map<String, Future<void>> _pendingQueues = <String, Future<void>>{};
  final Map<String, int> _queueGeneration = <String, int>{};
  final Map<String, SavedStay?> _optimisticOverrides = <String, SavedStay?>{};
  Timer? _offlineBannerTimer;
  int _syncGeneration = 0;

  /// Saves [listing] optimistically and enqueues ordered local writes while
  /// dispatching Firestore sync in the background so offline mode never blocks.
  Future<void> saveStay(StayListing listing) {
    final int nowMs = _now().toUtc().millisecondsSinceEpoch;
    final SavedStay entry = SavedStay(
      listing: listing,
      savedAtMs: nowMs,
      updatedAtMs: nowMs,
    );
    _applyOptimistic(listing.id, entry);
    return _enqueueForStay(listing.id, () async {
      await _repository.upsertLocal(entry);
      _upsertLatestLocal(entry);
      final String? uid = _activeUid;
      if (uid != null && _repository.supportsRemoteSync) {
        unawaited(_pushUpsertInBackground(uid, entry));
      }
    });
  }

  /// Removes [stayId] optimistically, persists locally, and dispatches
  /// Firestore deletion in the background so offline mode never blocks.
  Future<SavedStay?> removeStay(String stayId) async {
    final SavedStay? removed = state.entryFor(stayId);
    _applyOptimistic(stayId, null);

    await _enqueueForStay(stayId, () async {
      await _repository.removeLocal(stayId);
      _removeLatestLocal(stayId);
      final String? uid = _activeUid;
      if (uid != null && _repository.supportsRemoteSync) {
        unawaited(_pushDeleteInBackground(uid, stayId));
      }
    });

    return removed;
  }

  /// Toggles saved status for [listing]; returns `true` when saved after toggle
  /// and `false` when removed.
  Future<bool> toggleSaved(StayListing listing) async {
    if (state.isSaved(listing.id)) {
      await removeStay(listing.id);
      return false;
    }
    await saveStay(listing);
    return true;
  }

  /// Clears the user's entire wishlist locally (and in Firestore when signed in).
  Future<void> clearAllWishlist() =>
      _clearAllWishlistInternal(awaitRemote: false);

  /// Clears all saved stays from Firestore and local SQLite before permanent
  /// account deletion, awaiting the remote batch delete while auth is valid.
  Future<void> deleteAllForAccountDeletion() =>
      _clearAllWishlistInternal(awaitRemote: true);

  Future<void> _clearAllWishlistInternal({required bool awaitRemote}) async {
    final List<String> idsToDelete = state.savedIds.toList(growable: false);
    _optimisticOverrides.clear();
    _latestLocal = const <SavedStay>[];
    if (!isClosed) {
      emit(
        state.copyWith(
          savedStays: const <SavedStay>[],
          savedIds: const <String>{},
          isLoading: false,
        ),
      );
    }
    final List<Future<void>> inFlight =
        _pendingQueues.values.toList(growable: false);
    if (inFlight.isNotEmpty) {
      await Future.wait(inFlight);
      _optimisticOverrides.clear();
      _latestLocal = const <SavedStay>[];
      if (!isClosed) {
        emit(
          state.copyWith(
            savedStays: const <SavedStay>[],
            savedIds: const <String>{},
            isLoading: false,
          ),
        );
      }
    }
    await _repository.clearSavedStays();
    final String? uid = _activeUid;
    if (uid != null &&
        _repository.supportsRemoteSync &&
        idsToDelete.isNotEmpty) {
      if (awaitRemote) {
        await _pushDeleteAllInBackground(uid, idsToDelete);
      } else {
        unawaited(_pushDeleteAllInBackground(uid, idsToDelete));
      }
    }
  }

  /// Stops cloud sync and clears local SQLite saved stays on sign-out.
  Future<void> handleSignOut() async {
    _syncGeneration++;
    _cancelOfflineBannerTimer();
    await _remoteSub?.cancel();
    _remoteSub = null;

    _activeUid = null;
    _optimisticOverrides.clear();
    _latestLocal = const <SavedStay>[];
    await _repository.clearSavedStays();

    if (!isClosed) {
      emit(
        const SavedStaysState(
          isLoading: false,
          isSyncing: false,
          isOfflineCache: false,
          hasPendingWrites: false,
        ),
      );
    }
  }

  /// Clears all locally bookmarked stays (kept for teardown/account deletion).
  Future<void> clear() => handleSignOut();

  void _handleSessionState(SessionState session) {
    if (session.isSigningOut) return;
    final AuthUser? user = session.user;
    if (session.tier == AuthTier.guest || user == null) {
      _syncGeneration++;
      _cancelOfflineBannerTimer();
      unawaited(_remoteSub?.cancel());
      _remoteSub = null;
      _activeUid = null;
      if (!isClosed) {
        emit(
          state.copyWith(
            isSyncing: false,
            isOfflineCache: false,
            hasPendingWrites: false,
            clearSyncError: true,
          ),
        );
      }
      return;
    }

    if (_activeUid == user.uid) return;
    _activeUid = user.uid;
    if (_repository.supportsRemoteSync) {
      unawaited(_startSyncForUser(user.uid));
    }
  }

  Future<void> _startSyncForUser(String uid) async {
    final int generation = ++_syncGeneration;
    await _remoteSub?.cancel();
    _remoteSub = null;

    if (!isClosed) {
      emit(state.copyWith(isSyncing: true, clearSyncError: true));
    }

    try {
      final List<SavedStay> merged = await _repository.mergeGuestAndRemote(uid);
      if (isClosed || generation != _syncGeneration || _activeUid != uid) {
        return;
      }
      _latestLocal = merged;
      _emitResolved(merged, isLoading: false, isSyncing: false);
    } catch (error) {
      if (isClosed || generation != _syncGeneration || _activeUid != uid) {
        return;
      }
      emit(
        state.copyWith(
          isSyncing: false,
          isOfflineCache: error is FirestoreUnavailableException ||
              error is FirestoreDeadlineExceededException,
          syncErrorKey: _mapSyncError(error),
          syncErrorSequence: state.syncErrorSequence + 1,
        ),
      );
    }

    if (isClosed || generation != _syncGeneration || _activeUid != uid) {
      return;
    }

    _remoteSub = _repository.watchRemote(uid).listen(
      (SavedSyncSnapshot snapshot) {
        if (isClosed || generation != _syncGeneration || _activeUid != uid) {
          return;
        }
        unawaited(_applyRemoteSnapshot(snapshot, generation, uid));
      },
      onError: (Object error) {
        if (isClosed || generation != _syncGeneration || _activeUid != uid) {
          return;
        }
        _emitSyncError(error);
      },
    );
  }

  Future<void> _applyRemoteSnapshot(
    SavedSyncSnapshot snapshot,
    int generation,
    String uid,
  ) async {
    final List<SavedStay> filtered = snapshot.items;

    if (!_sameEntries(_latestLocal, filtered)) {
      _latestLocal = filtered;
      try {
        await _repository.replaceLocalAll(filtered);
      } catch (_) {}
    }

    if (isClosed || generation != _syncGeneration || _activeUid != uid) return;
    _updateOfflineCacheState(snapshot.isFromCache);
    _emitResolved(
      filtered,
      isLoading: false,
      isSyncing: false,
      hasPendingWrites: snapshot.hasPendingWrites,
      clearSyncError: !snapshot.isFromCache,
    );
  }

  void _updateOfflineCacheState(bool isFromCache) {
    if (!isFromCache) {
      _cancelOfflineBannerTimer();
      if (state.isOfflineCache && !isClosed) {
        emit(state.copyWith(isOfflineCache: false));
      }
      return;
    }

    if (state.isOfflineCache) return;
    if (offlineDebounceDuration == Duration.zero) {
      if (!isClosed) {
        emit(state.copyWith(isOfflineCache: true));
      }
      return;
    }

    _offlineBannerTimer ??= Timer(offlineDebounceDuration, () {
      _offlineBannerTimer = null;
      if (!isClosed && _activeUid != null) {
        emit(state.copyWith(isOfflineCache: true));
      }
    });
  }

  void _cancelOfflineBannerTimer() {
    _offlineBannerTimer?.cancel();
    _offlineBannerTimer = null;
  }

  void _upsertLatestLocal(SavedStay entry) {
    final List<SavedStay> next = <SavedStay>[
      entry,
      ..._latestLocal.where((SavedStay item) => item.id != entry.id),
    ]..sort((SavedStay a, SavedStay b) => b.savedAtMs.compareTo(a.savedAtMs));
    _latestLocal = List<SavedStay>.unmodifiable(next);
  }

  void _removeLatestLocal(String stayId) {
    _latestLocal = List<SavedStay>.unmodifiable(
      _latestLocal.where((SavedStay item) => item.id != stayId),
    );
  }

  void _applyOptimistic(String stayId, SavedStay? nextEntry) {
    _optimisticOverrides[stayId] = nextEntry;
    _emitResolved(_latestLocal, isLoading: false);
  }

  Future<void> _enqueueForStay(
    String stayId,
    Future<void> Function() action,
  ) {
    final int nextGen = (_queueGeneration[stayId] ?? 0) + 1;
    _queueGeneration[stayId] = nextGen;
    final Future<void> previous =
        _pendingQueues[stayId] ?? Future<void>.value();

    final Future<void> chained = previous.then((_) => action()).catchError(
      (Object error) {
        if (!isClosed) {
          _emitSyncError(error);
        }
      },
    ).whenComplete(() {
      if (_queueGeneration[stayId] == nextGen) {
        _pendingQueues.remove(stayId);
        _optimisticOverrides.remove(stayId);
        if (!isClosed) {
          _emitResolved(_latestLocal, isLoading: false);
        }
      }
    });

    _pendingQueues[stayId] = chained;
    return chained;
  }

  void _emitResolved(
    List<SavedStay> base, {
    bool? isLoading,
    bool? isSyncing,
    bool? isOfflineCache,
    bool? hasPendingWrites,
    bool clearSyncError = false,
  }) {
    final Map<String, SavedStay> byId = <String, SavedStay>{
      for (final SavedStay item in base) item.id: item,
    };

    for (final MapEntry<String, SavedStay?> override
        in _optimisticOverrides.entries) {
      final SavedStay? value = override.value;
      if (value == null) {
        byId.remove(override.key);
      } else {
        byId[override.key] = value;
      }
    }

    final List<SavedStay> sorted = byId.values.toList(growable: false)
      ..sort(
        (SavedStay a, SavedStay b) => b.savedAtMs.compareTo(a.savedAtMs),
      );
    final Set<String> ids = sorted.map((SavedStay s) => s.id).toSet();

    emit(
      state.copyWith(
        savedStays: List<SavedStay>.unmodifiable(sorted),
        savedIds: Set<String>.unmodifiable(ids),
        isLoading: isLoading,
        isSyncing: isSyncing,
        isOfflineCache: isOfflineCache,
        hasPendingWrites: hasPendingWrites,
        clearSyncError: clearSyncError,
      ),
    );
  }

  Future<void> _pushUpsertInBackground(String uid, SavedStay entry) async {
    try {
      await _repository.pushUpsert(uid, entry);
    } catch (error) {
      _emitSyncError(error);
    }
  }

  Future<void> _pushDeleteInBackground(String uid, String stayId) async {
    try {
      await _repository.pushDelete(uid, stayId);
    } catch (error) {
      _emitSyncError(error);
    }
  }

  Future<void> _pushDeleteAllInBackground(
    String uid,
    List<String> stayIds,
  ) async {
    try {
      await _repository.pushDeleteAll(uid, stayIds);
    } catch (error) {
      _emitSyncError(error);
    }
  }

  void _emitSyncError(Object error) {
    if (isClosed) return;
    final SavedSyncErrorKey key = _mapSyncError(error);
    emit(
      state.copyWith(
        isOfflineCache:
            key == SavedSyncErrorKey.offline || state.isOfflineCache,
        syncErrorKey: key,
        syncErrorSequence: state.syncErrorSequence + 1,
      ),
    );
  }

  SavedSyncErrorKey _mapSyncError(Object error) {
    if (error is FirestorePermissionDeniedException) {
      return SavedSyncErrorKey.permissionDenied;
    }
    if (error is FirestoreUnavailableException ||
        error is FirestoreDeadlineExceededException) {
      return SavedSyncErrorKey.offline;
    }
    return SavedSyncErrorKey.unknown;
  }

  bool _sameEntries(List<SavedStay> a, List<SavedStay> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Future<void> close() async {
    _syncGeneration++;
    _cancelOfflineBannerTimer();
    await _remoteSub?.cancel();
    await _sessionSub?.cancel();
    await _localSub?.cancel();
    return super.close();
  }
}
