import '../../../auth/domain/entities/app_user.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_remote_datasource.dart';
import '../models/user_profile_dto.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource _remoteDataSource;

  UserRepositoryImpl(this._remoteDataSource);

  @override
  Future<void> saveUserProfile(UserProfileDto dto) async {
    try {
      await _remoteDataSource.saveUserProfile(dto);
    } catch (e) {
      // Intentionally swallow write errors to allow silent retries on next login
      // as decided in implementation plan Option A
    }
  }

  @override
  Future<AppUser?> fetchUserProfile(String email) async {
    try {
      final dto = await _remoteDataSource.fetchUserProfile(email);
      return dto?.toEntity();
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> updateEmailVerified(String email, bool emailVerified) async {
    try {
      await _remoteDataSource.updateEmailVerified(email, emailVerified);
    } catch (e) {
      // Silent fail
    }
  }
}
