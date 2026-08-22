import 'dart:developer' as developer;

import '../../../auth/domain/entities/app_user.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_remote_datasource.dart';
import '../models/user_profile_dto.dart';

/// Concrete repository implementation that mediates user profile data access on Cloud Firestore.
class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource _remoteDataSource;

  UserRepositoryImpl(this._remoteDataSource);

  @override
  Future<void> saveUserProfile(UserProfileDto dto) async {
    try {
      // Log the incoming request details and payload
      developer.log(
        '--> FIRESTORE REQUEST: Save User Profile for ${dto.email}\n'
        'Payload: ${dto.toJson()}',
        name: 'UserRepositoryImpl',
      );

      await _remoteDataSource.saveUserProfile(dto);

      // Log the success response confirmation
      developer.log(
        '<-- FIRESTORE RESPONSE SUCCESS: true (Profile Saved)',
        name: 'UserRepositoryImpl',
      );
    } catch (e) {
      // Intentionally swallow write errors to allow silent retries on next login
      // as decided in implementation plan Option A
      developer.log(
        '<-- FIRESTORE RESPONSE FAILED (Swallowed Silently): $e',
        name: 'UserRepositoryImpl',
        error: e,
      );
    }
  }

  @override
  Future<AppUser?> fetchUserProfile(String email) async {
    try {
      // Log the fetch request details
      developer.log(
        '--> FIRESTORE REQUEST: Fetch User Profile for $email',
        name: 'UserRepositoryImpl',
      );

      final dto = await _remoteDataSource.fetchUserProfile(email);

      // Log the retrieved profile data if found
      if (dto != null) {
        developer.log(
          '<-- FIRESTORE RESPONSE SUCCESS: true (Profile Found)\n'
          'Profile Data: ${dto.toJson()}',
          name: 'UserRepositoryImpl',
        );
      } else {
        developer.log(
          '<-- FIRESTORE RESPONSE SUCCESS: true (No Profile Found)',
          name: 'UserRepositoryImpl',
        );
      }

      return dto?.toEntity();
    } catch (e) {
      developer.log(
        '<-- FIRESTORE RESPONSE FAILED: $e',
        name: 'UserRepositoryImpl',
        error: e,
      );
      return null;
    }
  }

  @override
  Future<void> updateEmailVerified(String email, bool emailVerified) async {
    try {
      // Log the update request details
      developer.log(
        '--> FIRESTORE REQUEST: Update Email Verified to $emailVerified for $email',
        name: 'UserRepositoryImpl',
      );

      await _remoteDataSource.updateEmailVerified(email, emailVerified);

      // Log the success response status
      developer.log(
        '<-- FIRESTORE RESPONSE SUCCESS: true (Email Verification Status Updated)',
        name: 'UserRepositoryImpl',
      );
    } catch (e) {
      // Silent fail
      developer.log(
        '<-- FIRESTORE RESPONSE FAILED (Swallowed Silently): $e',
        name: 'UserRepositoryImpl',
        error: e,
      );
    }
  }
}
