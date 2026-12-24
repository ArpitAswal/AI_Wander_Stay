import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_state.dart';
import 'package:wanderstay/features/cart/domain/entities/cart_item.dart';
import 'package:wanderstay/features/cart/domain/repositories/cart_repository.dart';
import 'package:wanderstay/features/cart/presentation/viewmodels/cart_state.dart';

/// App-wide singleton [Cubit] managing the user's stay cart backed by Cloud
/// Firestore (`users/{uid}/cart/{hotelId}`) and Firestore's offline cache.
///
/// Flow:
/// 1. Listens to [SessionCubit]: guests keep an empty state with no local DB
///    persistence; signed-in users (`unverified` or `verified`) attach the live
///    Firestore stream `watchCart(uid)`.
/// 2. Every mutation (`addToCart`, `updateRoomQty`, `removeItem`, `clearCart`)
///    applies an optimistic update in memory immediately, then serializes the
///    Firestore write per `hotelId` via FIFO futures.
/// 3. Firestore's SDK queues offline writes automatically; if the server rejects
///    a write (e.g., `permission-denied`), the optimistic override is cleared to
///    roll back UI state and [CartState.syncErrorKey] surfaces the error.
class CartCubit extends Cubit<CartState> {
  /// Creates a [CartCubit] bound to [_repository] and optional [_sessionCubit].
  CartCubit(
    this._repository, {
    SessionCubit? sessionCubit,
    DateTime Function()? now,
    this.offlineDebounceDuration = const Duration(milliseconds: 1500),
  })  : _sessionCubit = sessionCubit,
        _now = now ?? DateTime.now,
        super(const CartState()) {
    if (_sessionCubit != null) {
      _handleSessionState(_sessionCubit.state);
      _sessionSub = _sessionCubit.stream.listen(_handleSessionState);
    }
  }

  /// Delay before showing offline banner so brief cache-first snapshots on
  /// online cold starts never flicker the banner.
  final Duration offlineDebounceDuration;

  final CartRepository _repository;
  final SessionCubit? _sessionCubit;
  final DateTime Function() _now;

  StreamSubscription<SessionState>? _sessionSub;
  StreamSubscription<CartSyncSnapshot>? _remoteSub;

  String? _activeUid;
  List<CartItem> _remoteItems = const <CartItem>[];
  final Map<String, Future<void>> _pendingQueues = <String, Future<void>>{};
  final Map<String, int> _queueGeneration = <String, int>{};
  final Map<String, CartItem?> _optimisticOverrides = <String, CartItem?>{};
  Timer? _offlineBannerTimer;
  int _syncGeneration = 0;

  /// Adds [item] (or replaces trip dates/rooms) optimistically for the active
  /// signed-in user. Returns `false` if no signed-in user is active.
  Future<bool> addToCart(CartItem item) async {
    final String? uid = _activeUid;
    if (uid == null) return false;

    final int nowMs = _now().toUtc().millisecondsSinceEpoch;
    final CartItem? existing = state.itemFor(item.id) ??
        state.itemForTrip(
          hotelId: item.hotelId,
          arrivalDate: item.arrivalDate,
          departureDate: item.departureDate,
        );
    // Preserve existing cartDocId (including legacy hotelId docs) and original
    // addedAtMs on updates so Firestore rules keep them consistent & immutable.
    final int addedAtMs = existing?.addedAtMs ?? item.addedAtMs;
    final CartItem entry = item.copyWith(
      cartDocId: existing?.cartDocId,
      addedAtMs: addedAtMs > 0 ? addedAtMs : nowMs,
      updatedAtMs: nowMs >= addedAtMs ? nowMs : addedAtMs,
    );

    _applyOptimistic(entry.id, entry);
    await _enqueueForStay(entry.id, () async {
      await _repository.upsertCartItem(uid, entry);
      _upsertRemoteMirror(entry);
    });
    return true;
  }

  /// Updates [roomQty] for [stayId] optimistically within valid bounds.
  Future<void> updateRoomQty(String stayId, int roomQty) async {
    final String? uid = _activeUid;
    final CartItem? existing = state.itemFor(stayId);
    if (uid == null || existing == null) return;

    final int clampedQty = roomQty.clamp(1, existing.maxSelectableRooms);
    if (clampedQty == existing.roomQty) return;

    final int nowMs = _now().toUtc().millisecondsSinceEpoch;
    final CartItem updated = existing.copyWith(
      roomQty: clampedQty,
      updatedAtMs: nowMs >= existing.addedAtMs ? nowMs : existing.addedAtMs,
    );

    _applyOptimistic(stayId, updated);
    await _enqueueForStay(stayId, () async {
      await _repository.upsertCartItem(uid, updated);
      _upsertRemoteMirror(updated);
    });
  }

  /// Optimistically removes [stayId] and deletes it from Firestore.
  Future<void> removeItem(String stayId) async {
    final String? uid = _activeUid;
    if (uid == null) return;

    _applyOptimistic(stayId, null);
    await _enqueueForStay(stayId, () async {
      await _repository.removeCartItem(uid, stayId);
      _removeRemoteMirror(stayId);
    });
  }

  /// Clears every item in the signed-in user's cart optimistically and runs a
  /// chunked Firestore batch delete.
  Future<void> clearCart() async {
    final String? uid = _activeUid;
    if (uid == null || state.items.isEmpty) return;

    final List<String> idsToDelete =
        state.items.map((CartItem e) => e.id).toList(growable: false);

    // Bump per-item queue generation so any in-flight optimistic write for the
    // cleared stays won't overwrite the empty state afterward.
    for (final String id in idsToDelete) {
      _queueGeneration[id] = (_queueGeneration[id] ?? 0) + 1;
    }

    final List<CartItem> previousRemote = _remoteItems;
    _optimisticOverrides.clear();
    _remoteItems = const <CartItem>[];
    if (!isClosed) {
      emit(state.copyWith(items: const <CartItem>[], clearSyncError: true));
    }

    try {
      await _repository.clearCart(uid, idsToDelete);
    } catch (error) {
      // Restore last known server items on rejection so failed clear is visible.
      _remoteItems = previousRemote;
      if (!isClosed) {
        emit(
          state.copyWith(
            items: previousRemote,
            syncErrorKey: _mapSyncError(error),
          ),
        );
      }
    }
  }

  /// Clears any displayed sync error banner after user acknowledgment.
  void dismissSyncError() {
    if (isClosed || state.syncErrorKey == null) return;
    emit(state.copyWith(clearSyncError: true));
  }

  /// Resets in-memory cart state and detaches Firestore listeners on sign-out.
  Future<void> handleSignOut() async {
    _syncGeneration++;
    _activeUid = null;
    await _remoteSub?.cancel();
    _remoteSub = null;
    _offlineBannerTimer?.cancel();
    _offlineBannerTimer = null;
    _optimisticOverrides.clear();
    _pendingQueues.clear();
    _remoteItems = const <CartItem>[];
    if (!isClosed) {
      emit(const CartState());
    }
  }

  void _handleSessionState(SessionState session) {
    final AuthUser? user = session.user;
    if (session.tier == AuthTier.guest || user == null) {
      if (_activeUid != null || state.items.isNotEmpty || state.isLoading) {
        unawaited(handleSignOut());
      }
      return;
    }

    if (_activeUid == user.uid && _remoteSub != null) return;

    _activeUid = user.uid;
    final int generation = ++_syncGeneration;
    _remoteItems = const <CartItem>[];
    _optimisticOverrides.clear();
    _offlineBannerTimer?.cancel();
    unawaited(_remoteSub?.cancel());

    if (!isClosed) {
      emit(
        const CartState(isLoading: true),
      );
    }

    // Attach owner-scoped Firestore cart stream (with metadata for offline note).
    _remoteSub = _repository.watchCart(user.uid).listen(
      (CartSyncSnapshot snapshot) {
        if (isClosed || generation != _syncGeneration) return;
        _remoteItems = snapshot.items;
        _handleOfflineMetadata(snapshot.isFromCache);
        _emitMerged(isLoading: false, clearSyncError: true);
      },
      onError: (Object error) {
        if (isClosed || generation != _syncGeneration) return;
        emit(
          state.copyWith(
            isLoading: false,
            syncErrorKey: _mapSyncError(error),
          ),
        );
      },
    );
  }

  void _handleOfflineMetadata(bool isFromCache) {
    if (!isFromCache) {
      _offlineBannerTimer?.cancel();
      _offlineBannerTimer = null;
      if (!isClosed && state.isOfflineCache) {
        emit(state.copyWith(isOfflineCache: false));
      }
      return;
    }

    if (state.isOfflineCache || (_offlineBannerTimer?.isActive ?? false)) {
      return;
    }
    _offlineBannerTimer = Timer(offlineDebounceDuration, () {
      if (!isClosed && _activeUid != null) {
        emit(state.copyWith(isOfflineCache: true));
      }
    });
  }

  void _applyOptimistic(String stayId, CartItem? value) {
    _optimisticOverrides[stayId] = value;
    _emitMerged(clearSyncError: true);
  }

  /// Chains mutations for the same [stayId] sequentially so rapid taps (e.g.,
  /// quick +/- roomQty taps) execute in strict FIFO order without races.
  Future<void> _enqueueForStay(
    String stayId,
    Future<void> Function() task,
  ) {
    final int generation = _queueGeneration[stayId] ?? 0;
    final Future<void> previous =
        _pendingQueues[stayId] ?? Future<void>.value();
    final Future<void> next =
        previous.catchError((Object _) {}).then((_) async {
      if (isClosed || generation != (_queueGeneration[stayId] ?? 0)) return;
      try {
        await task();
      } catch (error) {
        if (!isClosed) {
          emit(state.copyWith(syncErrorKey: _mapSyncError(error)));
        }
      } finally {
        // Drop optimistic override only if no newer queued write superseded it.
        if (generation == (_queueGeneration[stayId] ?? 0) &&
            identical(_pendingQueues[stayId], null) == false) {
          _optimisticOverrides.remove(stayId);
          _emitMerged();
        }
      }
    });
    _pendingQueues[stayId] = next.whenComplete(() {
      if (identical(_pendingQueues[stayId], next)) {
        _pendingQueues.remove(stayId);
      }
    });
    return _pendingQueues[stayId]!;
  }

  void _upsertRemoteMirror(CartItem item) {
    final List<CartItem> copy = List<CartItem>.from(_remoteItems);
    final int index = copy.indexWhere((CartItem e) => e.id == item.id);
    if (index >= 0) {
      copy[index] = item;
    } else {
      copy.add(item);
    }
    copy.sort((CartItem a, CartItem b) => b.addedAtMs.compareTo(a.addedAtMs));
    _remoteItems = List<CartItem>.unmodifiable(copy);
  }

  void _removeRemoteMirror(String stayId) {
    _remoteItems = List<CartItem>.unmodifiable(
      _remoteItems.where((CartItem e) => e.id != stayId),
    );
  }

  void _emitMerged({bool? isLoading, bool clearSyncError = false}) {
    if (isClosed) return;
    final Map<String, CartItem> mergedById = <String, CartItem>{
      for (final CartItem item in _remoteItems) item.id: item,
    };

    for (final MapEntry<String, CartItem?> override
        in _optimisticOverrides.entries) {
      if (override.value == null) {
        mergedById.remove(override.key);
      } else {
        mergedById[override.key] = override.value!;
      }
    }

    final List<CartItem> sorted = mergedById.values.toList()
      ..sort((CartItem a, CartItem b) => b.addedAtMs.compareTo(a.addedAtMs));

    emit(
      state.copyWith(
        items: List<CartItem>.unmodifiable(sorted),
        isLoading: isLoading ?? state.isLoading,
        clearSyncError: clearSyncError,
      ),
    );
  }

  CartSyncErrorKey _mapSyncError(Object error) {
    if (error is FirestorePermissionDeniedException) {
      return CartSyncErrorKey.permissionDenied;
    }
    if (error is FirestoreUnavailableException ||
        error is FirestoreDeadlineExceededException) {
      return CartSyncErrorKey.offline;
    }
    return CartSyncErrorKey.unknown;
  }

  @override
  Future<void> close() async {
    _offlineBannerTimer?.cancel();
    await _sessionSub?.cancel();
    await _remoteSub?.cancel();
    return super.close();
  }
}
