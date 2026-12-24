import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wanderstay/core/constants/firestore_paths.dart';
import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/core/storage/dao/base_dao.dart';
import 'package:wanderstay/features/cart/data/models/cart_item_firestore_dto.dart';
import 'package:wanderstay/features/cart/domain/entities/cart_item.dart';

/// Cloud Firestore DAO persisting owner-scoped cart items under
/// `users/{uid}/cart/{hotelId}` (`BaseDao`).
class FirestoreCartDao implements BaseDao {
  /// Creates a [FirestoreCartDao] backed by [_firestore].
  const FirestoreCartDao(this._firestore);

  /// Safe chunk size beneath Firestore's 500-operation `WriteBatch` ceiling.
  static const int _maxBatchSize = 450;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(String uid) {
    return _firestore.collection(FirestorePaths.userCart(uid));
  }

  DocumentReference<Map<String, dynamic>> _doc(String uid, String hotelId) {
    return _firestore.doc(FirestorePaths.userCartItem(uid, hotelId));
  }

  /// Watches all cart items for [uid] ordered newest-first (`addedAtMs` desc),
  /// forwarding Firestore's `isFromCache` & `hasPendingWrites` flags.
  Stream<CartSyncSnapshot> watchAll(String uid) {
    return _collection(uid)
        .orderBy('addedAtMs', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
      final List<CartItem> items = _parseDocs(snapshot.docs);
      return CartSyncSnapshot(
        items: List<CartItem>.unmodifiable(items),
        isFromCache: snapshot.metadata.isFromCache,
        hasPendingWrites: snapshot.metadata.hasPendingWrites,
      );
    }).handleError((Object error, StackTrace _) {
      throw _mapError(error);
    });
  }

  /// Writes [item] to `users/{uid}/cart/{item.id}` (queued offline by the
  /// Firestore SDK when connectivity is unavailable).
  Future<void> upsert(String uid, CartItem item) async {
    try {
      final CartItemFirestoreDto dto = CartItemFirestoreDto.fromDomain(item);
      await _doc(uid, dto.id).set(dto.toJson());
    } catch (error) {
      throw _mapError(error);
    }
  }

  /// Deletes `users/{uid}/cart/{stayId}` (queued offline by Firestore).
  Future<void> delete(String uid, String stayId) async {
    try {
      await _doc(uid, stayId).delete();
    } catch (error) {
      throw _mapError(error);
    }
  }

  /// Deletes all [stayIds] under `users/{uid}/cart` in chunked batches.
  Future<void> deleteAll(String uid, List<String> stayIds) async {
    if (stayIds.isEmpty) return;
    try {
      for (int i = 0; i < stayIds.length; i += _maxBatchSize) {
        final WriteBatch batch = _firestore.batch();
        for (final String stayId in stayIds.skip(i).take(_maxBatchSize)) {
          batch.delete(_doc(uid, stayId));
        }
        await batch.commit();
      }
    } catch (error) {
      throw _mapError(error);
    }
  }

  List<CartItem> _parseDocs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final List<CartItem> items = <CartItem>[];
    for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in docs) {
      final CartItem? parsed = CartItemFirestoreDto.fromJson(
        doc.data(),
        fallbackId: doc.id,
      ).toDomainOrNull();
      if (parsed != null) items.add(parsed);
    }
    items.sort((CartItem a, CartItem b) => b.addedAtMs.compareTo(a.addedAtMs));
    return items;
  }

  AppFirestoreException _mapError(Object error) {
    if (error is AppFirestoreException) return error;
    if (error is FirebaseException) {
      return switch (error.code) {
        'permission-denied' => const FirestorePermissionDeniedException(),
        'not-found' => const FirestoreNotFoundException(),
        'unavailable' => const FirestoreUnavailableException(),
        'deadline-exceeded' => const FirestoreDeadlineExceededException(),
        _ => const UnknownFirestoreException(),
      };
    }
    return const UnknownFirestoreException();
  }
}
