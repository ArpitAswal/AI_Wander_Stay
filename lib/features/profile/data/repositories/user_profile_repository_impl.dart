import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/core/error/local_db_exception.dart';
import 'package:wanderstay/features/auth/data/datasources/firestore_user_dao.dart';
import 'package:wanderstay/features/auth/data/models/user_profile_dto.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/profile/data/datasources/local_user_dao.dart';
import 'package:wanderstay/features/profile/domain/entities/user_profile.dart';
import 'package:wanderstay/features/profile/domain/repositories/user_profile_repository.dart';

/// Repository coordinating user profile reads, writes, and dual-database sync
/// between Cloud Firestore ([FirestoreUserDao]) and on-device SQLite ([LocalUserDao]).
final class UserProfileRepositoryImpl implements UserProfileRepository {
  /// Creates a [UserProfileRepositoryImpl].
  UserProfileRepositoryImpl({
    required FirestoreUserDao firestoreUserDao,
    required LocalUserDao localUserDao,
    DateTime Function()? now,
  })  : _firestoreUserDao = firestoreUserDao,
        _localUserDao = localUserDao,
        _now = now ?? DateTime.now;

  final FirestoreUserDao _firestoreUserDao;
  final LocalUserDao _localUserDao;
  final DateTime Function() _now;

  @override
  Stream<UserProfile?> watchProfile(String uid) {
    final String normalizedUid = uid.trim();
    if (normalizedUid.isEmpty) return Stream<UserProfile?>.value(null);

    // Emit local cache immediately via `LocalUserDao.watchUserByUid`, while
    // kicking off a best-effort remote refresh so stale offline snapshots update
    // seamlessly when Cloud Firestore responds.
    unawaited(_safeRefreshFromRemote(normalizedUid));
    return _localUserDao.watchUserByUid(normalizedUid);
  }

  Future<void> _safeRefreshFromRemote(String uid) async {
    try {
      await getProfile(uid, forceRefresh: true);
    } catch (_) {
      // Offline / transient cloud failures stay non-fatal when watching cache.
    }
  }

  @override
  Future<UserProfile?> getProfile(String uid,
      {bool forceRefresh = false}) async {
    final String normalizedUid = uid.trim();
    if (normalizedUid.isEmpty) return null;

    UserProfile? cached;
    try {
      cached = await _localUserDao.getUserByUid(normalizedUid);
    } on LocalDbException catch (err) {
      if (kDebugMode) {
        debugPrint('[UserProfileRepository] Local read warning: $err');
      }
    }

    if (!forceRefresh && cached != null) {
      return cached;
    }

    try {
      final UserProfileDto? remote =
          await _firestoreUserDao.getUserByUid(normalizedUid);
      if (remote == null) return cached;

      // Write-through to SQLite so subsequent cold starts or offline views hit cache.
      try {
        return await _localUserDao.upsertUser(remote, syncedAt: _now());
      } on LocalDbException catch (err) {
        if (kDebugMode) {
          debugPrint('[UserProfileRepository] Local cache write warning: $err');
        }
        return remote.toUserProfile();
      }
    } on FirestorePermissionDeniedException {
      rethrow;
    } on AppFirestoreException catch (err) {
      if (kDebugMode) {
        debugPrint('[UserProfileRepository] Remote fetch warning: $err');
      }
      // Return offline cache when Firestore is temporarily unreachable.
      if (cached != null) return cached;
      rethrow;
    }
  }

  @override
  Future<UserProfile> syncUserProfile(AuthUser authUser) async {
    UserProfileDto? existingRemote;
    UserProfile? existingLocal;
    AppFirestoreException? remoteError;
    LocalDbException? localError;

    try {
      existingRemote = await _firestoreUserDao.getUserByUid(authUser.uid);
    } on AppFirestoreException catch (err) {
      remoteError = err;
      if (kDebugMode) {
        debugPrint(
          '[UserProfileRepository] Remote pre-sync read warning: $err',
        );
      }
    }

    try {
      existingLocal = await _localUserDao.getUserByUid(authUser.uid);
    } on LocalDbException catch (err) {
      localError = err;
      if (kDebugMode) {
        debugPrint('[UserProfileRepository] Local pre-sync read warning: $err');
      }
    }

    final UserProfileDto mergedDto = _mergeProfileData(
      authUser: authUser,
      existingRemote: existingRemote,
      existingLocal: existingLocal,
    );

    // 1. Attempt Cloud Firestore write.
    try {
      await _firestoreUserDao.upsertUser(mergedDto);
      remoteError = null;
    } on AppFirestoreException catch (err) {
      remoteError = err;
      if (kDebugMode) {
        debugPrint('[UserProfileRepository] Remote upsert warning: $err');
      }
    }

    // 2. Always write-through to Local SQLite even when cloud write failed so
    // the user's on-device profile stays current offline/under rule errors.
    UserProfile? savedLocal;
    try {
      savedLocal = await _localUserDao.upsertUser(mergedDto, syncedAt: _now());
      localError = null;
    } on LocalDbException catch (err) {
      localError = err;
      if (kDebugMode) {
        debugPrint('[UserProfileRepository] Local upsert warning: $err');
      }
    }

    // Surface non-silent storage/permission errors to UserProfileCubit (which
    // warns/guides the user) while FirebaseAuthRepositoryImpl catches them so
    // auth navigation never hangs.
    if (remoteError != null) throw remoteError;
    if (localError != null) throw localError;

    return savedLocal ??
        mergedDto.toUserProfile(syncedAtOverride: _now().toUtc());
  }

  /// Non-destructively merges authoritative Firebase Auth state (`email`,
  /// `emailVerified`, linked `providers`) with stored profile metadata
  /// (`displayName`, `photoUrl`, `createdAt`) so custom fields are never lost.
  UserProfileDto _mergeProfileData({
    required AuthUser authUser,
    required UserProfileDto? existingRemote,
    required UserProfile? existingLocal,
  }) {
    final String resolvedEmail = authUser.email.trim().isNotEmpty
        ? authUser.email.trim()
        : ((existingRemote?.email ?? existingLocal?.email) ?? '');

    final String authName = authUser.displayName.trim();
    final String storedName =
        (existingRemote?.displayName ?? existingLocal?.displayName ?? '')
            .trim();
    final String resolvedName = authName.isNotEmpty ? authName : storedName;

    final String? authPhoto =
        (authUser.photoUrl != null && authUser.photoUrl!.trim().isNotEmpty)
            ? authUser.photoUrl!.trim()
            : null;
    final String? storedPhoto =
        existingRemote?.photoUrl ?? existingLocal?.photoUrl;
    final String? resolvedPhoto = authPhoto ?? storedPhoto;

    // Union providers while preserving insertion order and eliminating duplicates.
    final List<AuthProviderType> mergedProviders = <AuthProviderType>[];
    for (final AuthProviderType p in <AuthProviderType>[
      ...?existingLocal?.providers,
      ...?existingRemote?.providers,
      ...authUser.providers,
    ]) {
      if (!mergedProviders.contains(p)) {
        mergedProviders.add(p);
      }
    }

    return UserProfileDto(
      uid: authUser.uid,
      displayName: resolvedName,
      email: resolvedEmail,
      emailVerified: authUser.emailVerified,
      photoUrl: resolvedPhoto,
      providers: mergedProviders,
      createdAt: existingRemote?.createdAt ?? existingLocal?.createdAt,
      updatedAt: _now().toUtc(),
    );
  }

  @override
  Future<void> clearLocalProfile([String? uid]) async {
    try {
      if (uid != null && uid.trim().isNotEmpty) {
        await _localUserDao.deleteUser(uid);
      } else {
        await _localUserDao.clearAll();
      }
    } on LocalDbException catch (err) {
      if (kDebugMode) {
        debugPrint('[UserProfileRepository] Local clear warning: $err');
      }
    }
  }

  @override
  Future<void> deleteProfileData(String uid) async {
    final String normalizedUid = uid.trim();
    if (normalizedUid.isEmpty) return;

    // Delete Cloud Firestore record while FirebaseAuth session is still active,
    // and always wipe the local SQLite row in `finally`.
    try {
      await _firestoreUserDao.deleteUser(normalizedUid);
    } finally {
      await clearLocalProfile(normalizedUid);
    }
  }
}
