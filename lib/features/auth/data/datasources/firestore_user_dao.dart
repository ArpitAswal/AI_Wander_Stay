import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wanderstay/core/constants/firestore_paths.dart';
import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/core/storage/dao/base_dao.dart';
import 'package:wanderstay/features/auth/data/models/user_profile_dto.dart';

/// Data Access Object encapsulating Cloud Firestore operations on `users/{uid}`.
class FirestoreUserDao implements BaseDao {
  /// Creates a [FirestoreUserDao] backed by [_firestore].
  const FirestoreUserDao(this._firestore);

  final FirebaseFirestore _firestore;

  /// Creates or merges [dto] at `users/{uid}` in Cloud Firestore.
  ///
  /// Throws a typed [AppFirestoreException] if the Firestore operation fails.
  Future<void> upsertUser(UserProfileDto dto) async {
    try {
      await _firestore
          .collection(FirestorePaths.users)
          .doc(dto.uid)
          .set(dto.toJson(), SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw _mapException(e);
    } catch (_) {
      throw const UnknownFirestoreException();
    }
  }

  /// Fetches the user document at `users/{uid}`, returning `null` if absent.
  Future<UserProfileDto?> getUserByUid(String uid) async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> doc =
          await _firestore.collection(FirestorePaths.users).doc(uid).get();
      final Map<String, dynamic>? data = doc.data();
      if (!doc.exists || data == null) return null;
      return UserProfileDto.fromJson(data);
    } on FirebaseException catch (e) {
      throw _mapException(e);
    } catch (_) {
      throw const UnknownFirestoreException();
    }
  }

  /// Deletes the user document at `users/{uid}` when the user confirms account
  /// deletion or discards an unverified account.
  Future<void> deleteUser(String uid) async {
    try {
      await _firestore.collection(FirestorePaths.users).doc(uid).delete();
    } on FirebaseException catch (e) {
      // Treat already-absent cloud documents as deleted cleanly.
      if (e.code == 'not-found') return;
      throw _mapException(e);
    } catch (_) {
      throw const UnknownFirestoreException();
    }
  }

  static AppFirestoreException _mapException(FirebaseException error) {
    return switch (error.code) {
      'permission-denied' => const FirestorePermissionDeniedException(),
      'not-found' => const FirestoreNotFoundException(),
      'unavailable' => const FirestoreUnavailableException(),
      'deadline-exceeded' => const FirestoreDeadlineExceededException(),
      _ => const UnknownFirestoreException(),
    };
  }
}
