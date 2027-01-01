import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:wanderstay/core/constants/local_db_constants.dart';
import 'package:wanderstay/core/error/local_db_exception.dart';
import 'package:wanderstay/core/storage/dao/base_dao.dart';
import 'package:wanderstay/core/storage/local_database_service.dart';
import 'package:wanderstay/features/checkin_profile/data/models/checkin_profile_dto.dart';
import 'package:wanderstay/features/checkin_profile/domain/entities/checkin_profile.dart';

/// SQLite DAO persisting masked/hashed Check-in Profiles per authenticated `uid`
/// in `checkin_profiles` (`BaseDao`).
class LocalCheckinProfileDao implements BaseDao {
  /// Creates a [LocalCheckinProfileDao] backed by [_dbService].
  LocalCheckinProfileDao(this._dbService);

  final LocalDatabaseService _dbService;
  final Map<String, List<CheckinProfile>> _memoryFallbackByUid =
      <String, List<CheckinProfile>>{};
  final StreamController<String> _changeSignals =
      StreamController<String>.broadcast();

  /// Reactive stream of cached Check-in Profiles for [uid] ordered oldest-first.
  Stream<List<CheckinProfile>> watchByUid(String uid) {
    late final StreamController<List<CheckinProfile>> controller;
    StreamSubscription<String>? signalSub;
    var closed = false;

    Future<void> emitCurrent() async {
      try {
        final List<CheckinProfile> items = await getAllByUid(uid);
        if (!closed && !controller.isClosed) {
          controller.add(items);
        }
      } catch (error, stackTrace) {
        if (!closed && !controller.isClosed) {
          controller.addError(error, stackTrace);
        }
      }
    }

    controller = StreamController<List<CheckinProfile>>(
      onListen: () {
        unawaited(emitCurrent());
        signalSub = _changeSignals.stream.listen((String changedUid) {
          if (changedUid == uid || changedUid == '*') {
            unawaited(emitCurrent());
          }
        });
      },
      onCancel: () {
        closed = true;
        return signalSub?.cancel();
      },
    );
    return controller.stream;
  }

  /// Queries all cached Check-in Profiles for [uid] ordered oldest-first.
  Future<List<CheckinProfile>> getAllByUid(String uid) async {
    if (kIsWeb) {
      return List<CheckinProfile>.unmodifiable(
        _memoryFallbackByUid[uid] ?? const <CheckinProfile>[],
      );
    }
    try {
      final Database db = await _dbService.database;
      final List<Map<String, Object?>> rows = await db.query(
        LocalDbConstants.tableCheckinProfiles,
        where: '${LocalDbConstants.colUid} = ?',
        whereArgs: <Object?>[uid],
        orderBy: '${LocalDbConstants.colCreatedAtMs} ASC',
      );
      return rows
          .map(CheckinProfileDto.fromSqliteMap)
          .map((CheckinProfileDto dto) => dto.toDomainOrNull())
          .whereType<CheckinProfile>()
          .toList(growable: false);
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbReadException('Failed to read check-in profiles: $error');
    }
  }

  /// Inserts or updates [dto] in SQLite (`ConflictAlgorithm.replace`).
  Future<void> upsert(CheckinProfileDto dto) async {
    if (kIsWeb) {
      final CheckinProfile? parsed = dto.toDomainOrNull();
      if (parsed != null) {
        final List<CheckinProfile> current = List<CheckinProfile>.from(
          _memoryFallbackByUid[dto.uid] ?? const <CheckinProfile>[],
        )..removeWhere((CheckinProfile p) => p.id == parsed.id);
        current.add(parsed);
        current.sort((CheckinProfile a, CheckinProfile b) =>
            a.createdAtMs.compareTo(b.createdAtMs));
        _memoryFallbackByUid[dto.uid] = current;
        _notify(dto.uid);
      }
      return;
    }
    try {
      final Database db = await _dbService.database;
      await db.insert(
        LocalDbConstants.tableCheckinProfiles,
        dto.toSqliteMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      _notify(dto.uid);
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbWriteException('Failed to write check-in profile: $error');
    }
  }

  /// Replaces all local rows for [uid] with [dtos] atomically after cloud sync.
  Future<void> replaceAllForUid(
      String uid, List<CheckinProfileDto> dtos) async {
    if (kIsWeb) {
      final List<CheckinProfile> next = dtos
          .map((CheckinProfileDto d) => d.toDomainOrNull())
          .whereType<CheckinProfile>()
          .toList()
        ..sort((CheckinProfile a, CheckinProfile b) =>
            a.createdAtMs.compareTo(b.createdAtMs));
      _memoryFallbackByUid[uid] = next;
      _notify(uid);
      return;
    }
    try {
      final Database db = await _dbService.database;
      await db.transaction((Transaction txn) async {
        await txn.delete(
          LocalDbConstants.tableCheckinProfiles,
          where: '${LocalDbConstants.colUid} = ?',
          whereArgs: <Object?>[uid],
        );
        for (final CheckinProfileDto dto in dtos) {
          await txn.insert(
            LocalDbConstants.tableCheckinProfiles,
            dto.toSqliteMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      });
      _notify(uid);
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbWriteException(
        'Failed to replace check-in profiles: $error',
      );
    }
  }

  /// Deletes a single Check-in Profile for [uid] and [profileId].
  Future<void> delete(String uid, String profileId) async {
    if (kIsWeb) {
      final List<CheckinProfile> current = List<CheckinProfile>.from(
        _memoryFallbackByUid[uid] ?? const <CheckinProfile>[],
      )..removeWhere((CheckinProfile p) => p.id == profileId);
      _memoryFallbackByUid[uid] = current;
      _notify(uid);
      return;
    }
    try {
      final Database db = await _dbService.database;
      await db.delete(
        LocalDbConstants.tableCheckinProfiles,
        where:
            '${LocalDbConstants.colUid} = ? AND ${LocalDbConstants.colProfileId} = ?',
        whereArgs: <Object?>[uid, profileId],
      );
      _notify(uid);
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbWriteException(
        'Failed to delete check-in profile: $error',
      );
    }
  }

  /// Clears all cached Check-in Profiles on sign-out.
  Future<void> clearAll() async {
    if (kIsWeb) {
      _memoryFallbackByUid.clear();
      _notify('*');
      return;
    }
    try {
      final Database db = await _dbService.database;
      await db.delete(LocalDbConstants.tableCheckinProfiles);
      _notify('*');
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbWriteException('Failed to clear check-in profiles: $error');
    }
  }

  void _notify(String uid) {
    if (!_changeSignals.isClosed) {
      _changeSignals.add(uid);
    }
  }
}
