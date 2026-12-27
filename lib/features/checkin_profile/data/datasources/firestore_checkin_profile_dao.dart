import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wanderstay/core/constants/firestore_paths.dart';
import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/core/storage/dao/base_dao.dart';
import 'package:wanderstay/features/checkin_profile/data/models/checkin_profile_dto.dart';

/// Cloud Firestore DAO persisting guest Check-in Profiles under
/// `WanderStay/data/users/{uid}/checkin_profiles/{profileId}` (`BaseDao`).
class FirestoreCheckinProfileDao implements BaseDao {
  /// Creates a [FirestoreCheckinProfileDao] backed by [_firestore].
  const FirestoreCheckinProfileDao(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection(FirestorePaths.userCheckinProfiles(uid));

  DocumentReference<Map<String, dynamic>> _doc(String uid, String profileId) =>
      _firestore.doc(FirestorePaths.userCheckinProfile(uid, profileId));

  /// Fetches all Check-in Profiles saved for [uid] ordered oldest-first.
  Future<List<CheckinProfileDto>> fetchAll(String uid) async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot =
          await _collection(uid)
              .orderBy('createdAtMs', descending: false)
              .get();
      return snapshot.docs
          .map(
            (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                CheckinProfileDto.fromFirestoreJson(
              doc.data(),
              fallbackId: doc.id,
            ),
          )
          .toList(growable: false);
    } on FirebaseException catch (e) {
      throw _mapError(e);
    } catch (_) {
      throw const UnknownFirestoreException();
    }
  }

  /// Creates or updates `WanderStay/data/users/{uid}/checkin_profiles/{id}`.
  Future<void> upsert(String uid, CheckinProfileDto dto) async {
    try {
      await _doc(uid, dto.id).set(dto.toFirestoreJson());
    } on FirebaseException catch (e) {
      throw _mapError(e);
    } catch (_) {
      throw const UnknownFirestoreException();
    }
  }

  /// Deletes `WanderStay/data/users/{uid}/checkin_profiles/{profileId}`.
  Future<void> delete(String uid, String profileId) async {
    try {
      await _doc(uid, profileId).delete();
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') return;
      throw _mapError(e);
    } catch (_) {
      throw const UnknownFirestoreException();
    }
  }

  static AppFirestoreException _mapError(FirebaseException error) {
    return switch (error.code) {
      'permission-denied' => const FirestorePermissionDeniedException(),
      'not-found' => const FirestoreNotFoundException(),
      'unavailable' => const FirestoreUnavailableException(),
      'deadline-exceeded' => const FirestoreDeadlineExceededException(),
      _ => const UnknownFirestoreException(),
    };
  }
}
