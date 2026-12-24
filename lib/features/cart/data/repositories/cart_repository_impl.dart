import 'package:wanderstay/features/cart/data/datasources/firestore_cart_dao.dart';
import 'package:wanderstay/features/cart/domain/entities/cart_item.dart';
import 'package:wanderstay/features/cart/domain/repositories/cart_repository.dart';

/// Firestore-backed [CartRepository] relying on Cloud Firestore's built-in
/// offline cache for persistence and automatic offline write queuing.
class CartRepositoryImpl implements CartRepository {
  /// Creates a [CartRepositoryImpl] backed by [remoteDao].
  const CartRepositoryImpl({
    FirestoreCartDao? remoteDao,
  }) : _remoteDao = remoteDao;

  final FirestoreCartDao? _remoteDao;

  @override
  Stream<CartSyncSnapshot> watchCart(String uid) {
    final FirestoreCartDao? dao = _remoteDao;
    if (dao == null) {
      return Stream<CartSyncSnapshot>.value(
        const CartSyncSnapshot(items: <CartItem>[]),
      );
    }
    return dao.watchAll(uid);
  }

  @override
  Future<void> upsertCartItem(String uid, CartItem item) async {
    final FirestoreCartDao? dao = _remoteDao;
    if (dao == null) return;
    await dao.upsert(uid, item);
  }

  @override
  Future<void> removeCartItem(String uid, String stayId) async {
    final FirestoreCartDao? dao = _remoteDao;
    if (dao == null) return;
    await dao.delete(uid, stayId);
  }

  @override
  Future<void> clearCart(String uid, List<String> stayIds) async {
    final FirestoreCartDao? dao = _remoteDao;
    if (dao == null || stayIds.isEmpty) return;
    await dao.deleteAll(uid, stayIds);
  }
}
