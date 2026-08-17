import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/firestore_paths.dart';
import '../models/user_profile_dto.dart';
import 'user_remote_datasource.dart';

/// Concrete remote data source implementation communicating with Cloud Firestore.
class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<void> saveUserProfile(UserProfileDto dto) async {
    // Write user profile to the centralized userProfile location
    await FirestorePaths.userProfile(_firestore, dto.email)
        .set(dto.toJson(), SetOptions(merge: true));
  }

  @override
  Future<UserProfileDto?> fetchUserProfile(String email) async {
    // Read user profile from the centralized userProfile location
    final docSnapshot = await FirestorePaths.userProfile(_firestore, email).get();
    if (docSnapshot.exists && docSnapshot.data() != null) {
      return UserProfileDto.fromJson(
        docSnapshot.data() as Map<String, dynamic>,
      );
    }
    return null;
  }

  @override
  Future<void> updateEmailVerified(String email, bool emailVerified) async {
    // Update the email verification status node in the centralized location
    await FirestorePaths.userProfile(_firestore, email).set({
      'email_verified': emailVerified,
      'updated_at': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));
  }
}
