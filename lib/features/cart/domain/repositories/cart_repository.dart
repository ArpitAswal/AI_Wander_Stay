import 'package:wanderstay/features/cart/domain/entities/cart_item.dart';

/// Domain repository contract for owner-scoped cart persistence and live sync.
///
/// Backed by Cloud Firestore (`users/{uid}/cart/{hotelId}`) and Firestore's own
/// persistent offline cache — guests cannot create or view cart records.
abstract class CartRepository {
  /// Emits ordered cart items (`addedAtMs` descending) with Firestore metadata
  /// (`isFromCache`, `hasPendingWrites`) for the authenticated [uid].
  Stream<CartSyncSnapshot> watchCart(String uid);

  /// Creates or updates [item] under `users/{uid}/cart/{item.id}`.
  Future<void> upsertCartItem(String uid, CartItem item);

  /// Removes [stayId] from `users/{uid}/cart`.
  Future<void> removeCartItem(String uid, String stayId);

  /// Removes all [stayIds] from `users/{uid}/cart` in batched writes.
  Future<void> clearCart(String uid, List<String> stayIds);
}
