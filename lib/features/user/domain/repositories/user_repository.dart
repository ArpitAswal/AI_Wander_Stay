import '../../../auth/domain/entities/app_user.dart';
import '../../data/models/user_profile_dto.dart';

abstract class UserRepository {
  Future<void> saveUserProfile(UserProfileDto dto);
  Future<AppUser?> fetchUserProfile(String email);
  Future<void> updateEmailVerified(String email, bool emailVerified);
}
