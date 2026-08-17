import '../models/user_profile_dto.dart';

abstract class UserRemoteDataSource {
  Future<void> saveUserProfile(UserProfileDto dto);
  Future<UserProfileDto?> fetchUserProfile(String email);
  Future<void> updateEmailVerified(String email, bool emailVerified);
}
