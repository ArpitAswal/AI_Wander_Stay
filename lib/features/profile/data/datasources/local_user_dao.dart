import 'dart:async';

import 'package:sqflite/sqflite.dart';
import 'package:wanderstay/core/constants/local_db_constants.dart';
import 'package:wanderstay/core/error/local_db_exception.dart';
import 'package:wanderstay/core/storage/dao/base_dao.dart';
import 'package:wanderstay/core/storage/local_database_service.dart';
import 'package:wanderstay/features/auth/data/models/user_profile_dto.dart';
import 'package:wanderstay/features/profile/domain/entities/user_profile.dart';

/// Local SQLite Data Access Object managing cached `users` rows behind [BaseDao].
///
/// Broadcasts reactive per-`uid` change events whenever rows are inserted,
/// updated, or deleted so `UserProfileRepository.watchProfile` stays live across
/// screens (`ProfileScreen`, `ExploreScreen`, checkout prefill).
class LocalUserDao implements BaseDao {
  /// Creates a [LocalUserDao] backed by [_databaseService].
  LocalUserDao(this._databaseService);

  final LocalDatabaseService _databaseService;
  final StreamController<({String? uid, UserProfile? profile})>
      _changesController =
      StreamController<({String? uid, UserProfile? profile})>.broadcast();

  /// Inserts or replaces the cached [dto] row in SQLite and notifies active
  /// listeners watching `dto.uid`.
  Future<UserProfile> upsertUser(
    UserProfileDto dto, {
    DateTime? syncedAt,
  }) async {
    try {
      final DateTime effectiveSyncedAt = (syncedAt ?? DateTime.now()).toUtc();
      final Database db = await _databaseService.database;
      await db.insert(
        LocalDbConstants.tableUsers,
        dto.toLocalMap(syncedAt: effectiveSyncedAt),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      final UserProfile saved =
          dto.toUserProfile(syncedAtOverride: effectiveSyncedAt);
      _notifyChange(uid: dto.uid, profile: saved);
      return saved;
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbWriteException('Failed to write local user profile: $error');
    }
  }

  /// Fetches the cached user profile for [uid], returning `null` if absent.
  Future<UserProfile?> getUserByUid(String uid) async {
    final String normalizedUid = uid.trim();
    if (normalizedUid.isEmpty) return null;

    try {
      final Database db = await _databaseService.database;
      final List<Map<String, Object?>> rows = await db.query(
        LocalDbConstants.tableUsers,
        where: '${LocalDbConstants.colUid} = ?',
        whereArgs: <Object?>[normalizedUid],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return UserProfileDto.fromLocalMap(rows.first).toUserProfile();
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbReadException('Failed to read local user profile: $error');
    }
  }

  /// Emits the cached [UserProfile] for [uid] immediately upon subscription and
  /// re-emits whenever that row changes or all user rows are cleared.
  Stream<UserProfile?> watchUserByUid(String uid) async* {
    final String normalizedUid = uid.trim();
    if (normalizedUid.isEmpty) {
      yield null;
      return;
    }

    // Emit initial cached snapshot (or null) before subscribing to live deltas.
    yield await getUserByUid(normalizedUid);

    yield* _changesController.stream
        .where(
          (({String? uid, UserProfile? profile}) event) =>
              event.uid == null || event.uid == normalizedUid,
        )
        .map((({String? uid, UserProfile? profile}) event) => event.profile);
  }

  /// Deletes the cached user row for [uid] from SQLite.
  Future<void> deleteUser(String uid) async {
    final String normalizedUid = uid.trim();
    if (normalizedUid.isEmpty) return;

    try {
      final Database db = await _databaseService.database;
      await db.delete(
        LocalDbConstants.tableUsers,
        where: '${LocalDbConstants.colUid} = ?',
        whereArgs: <Object?>[normalizedUid],
      );
      _notifyChange(uid: normalizedUid, profile: null);
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbWriteException(
          'Failed to delete local user profile: $error');
    }
  }

  /// Deletes all user rows from SQLite (typically invoked on sign-out).
  Future<void> clearAll() async {
    await _databaseService.clearAllUserData();
    // Broadcast `uid: null` so all active `watchUserByUid` listeners reset to null.
    _notifyChange(uid: null, profile: null);
  }

  void _notifyChange({required String? uid, required UserProfile? profile}) {
    if (!_changesController.isClosed) {
      _changesController.add((uid: uid, profile: profile));
    }
  }

  /// Releases the internal broadcast stream controller on shutdown/test teardown.
  Future<void> dispose() async {
    if (!_changesController.isClosed) {
      await _changesController.close();
    }
  }
}
