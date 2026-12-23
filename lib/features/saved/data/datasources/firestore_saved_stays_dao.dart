import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wanderstay/core/constants/firestore_paths.dart';
import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/core/storage/dao/base_dao.dart';
import 'package:wanderstay/features/saved/data/models/saved_stay_firestore_dto.dart';
import 'package:wanderstay/features/saved/domain/entities/saved_stay.dart';

/// Cloud Firestore DAO persisting owner-scoped saved stays under
/// `users/{uid}/saved_stays/{stayId}` (`BaseDao`).
class FirestoreSavedStaysDao implements BaseDao {
  /// Creates a [FirestoreSavedStaysDao] backed by [_firestore].
  const FirestoreSavedStaysDao(this._firestore);

  /// Safe chunk size beneath Firestore's 500-operation `WriteBatch` ceiling.
  static const int _maxBatchSize = 450;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(String uid) {
    return _firestore.collection(FirestorePaths.userSavedStays(uid));
  }

  DocumentReference<Map<String, dynamic>> _doc(String uid, String stayId) {
    return _firestore.doc(FirestorePaths.userSavedStay(uid, stayId));
  }

  /// Watches all saved stays for [uid] ordered newest-first, surfacing
  /// Firestore's native `isFromCache` and `hasPendingWrites` flags.
  Stream<SavedSyncSnapshot> watchAll(String uid) {
    return _collection(uid)
        .orderBy('savedAtMs', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
      final List<SavedStay> items = _parseDocs(snapshot.docs);
      return SavedSyncSnapshot(
        items: List<SavedStay>.unmodifiable(items),
        isFromCache: snapshot.metadata.isFromCache,
        hasPendingWrites: snapshot.metadata.hasPendingWrites,
      );
    }).handleError((Object error, StackTrace _) {
      throw _mapError(error);
    });
  }

  /// Performs a one-shot read of all saved stays under `users/{uid}/saved_stays`.
  Future<List<SavedStay>> fetchAll(String uid) async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot =
          await _collection(uid).orderBy('savedAtMs', descending: true).get();
      return List<SavedStay>.unmodifiable(_parseDocs(snapshot.docs));
    } catch (error) {
      throw _mapError(error);
    }
  }

  /// Writes [entry] to `users/{uid}/saved_stays/{entry.id}` (queued offline by
  /// the Firestore SDK until connectivity returns).
  Future<void> upsert(String uid, SavedStay entry) async {
    try {
      final SavedStayFirestoreDto dto = SavedStayFirestoreDto.fromDomain(entry);
      await _doc(uid, dto.id).set(dto.toJson());
    } catch (error) {
      throw _mapError(error);
    }
  }

  /// Writes multiple [entries] in chunked Firestore batches (`<= 450` per commit).
  Future<void> upsertBatch(String uid, List<SavedStay> entries) async {
    if (entries.isEmpty) return;
    try {
      for (int i = 0; i < entries.length; i += _maxBatchSize) {
        final WriteBatch batch = _firestore.batch();
        final Iterable<SavedStay> chunk = entries.skip(i).take(_maxBatchSize);
        for (final SavedStay entry in chunk) {
          final SavedStayFirestoreDto dto =
              SavedStayFirestoreDto.fromDomain(entry);
          batch.set(_doc(uid, dto.id), dto.toJson());
        }
        await batch.commit();
      }
    } catch (error) {
      throw _mapError(error);
    }
  }

  /// Deletes `users/{uid}/saved_stays/{stayId}` (queued offline by Firestore).
  Future<void> delete(String uid, String stayId) async {
    try {
      await _doc(uid, stayId).delete();
    } catch (error) {
      throw _mapError(error);
    }
  }

  /// Deletes all [stayIds] under `users/{uid}/saved_stays` in chunked batches.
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

  List<SavedStay> _parseDocs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final List<SavedStay> items = <SavedStay>[];
    for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in docs) {
      final SavedStay? parsed = SavedStayFirestoreDto.fromJson(
        doc.data(),
        fallbackId: doc.id,
      ).toDomainOrNull();
      if (parsed != null) items.add(parsed);
    }
    items
        .sort((SavedStay a, SavedStay b) => b.savedAtMs.compareTo(a.savedAtMs));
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
