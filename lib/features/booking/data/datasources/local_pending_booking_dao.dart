import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:wanderstay/core/constants/local_db_constants.dart';
import 'package:wanderstay/core/storage/dao/base_dao.dart';
import 'package:wanderstay/core/storage/local_database_service.dart';
import 'package:wanderstay/features/booking/data/models/booking_firestore_dto.dart';
import 'package:wanderstay/features/booking/domain/entities/booking_record.dart';

/// Persisted pending booking record queued locally after a successful payment
/// whose Firestore batch commit failed, paired with the [cartDocId] to delete
/// upon reconciliation.
final class PendingBookingEntry {
  /// Creates a [PendingBookingEntry].
  const PendingBookingEntry({
    required this.record,
    required this.cartDocId,
  });

  /// Paid [BookingRecord] awaiting Firestore write confirmation.
  final BookingRecord record;

  /// Cart document ID to delete in the same `WriteBatch` during reconciliation.
  final String cartDocId;
}

/// Local SQLite DAO (with Flutter Web in-memory fallback) storing paid bookings
/// awaiting cloud batch reconciliation on retry / next launch.
class LocalPendingBookingDao implements BaseDao {
  /// Creates a [LocalPendingBookingDao].
  LocalPendingBookingDao(this._dbService);

  final LocalDatabaseService _dbService;
  final Map<String, PendingBookingEntry> _webFallbackStore =
      <String, PendingBookingEntry>{};

  bool get _useWebFallback => kIsWeb;

  /// Stores a batch of paid bookings + matching cart document IDs locally.
  Future<void> upsertPendingBatch(List<PendingBookingEntry> entries) async {
    if (entries.isEmpty) return;
    if (_useWebFallback) {
      for (final PendingBookingEntry entry in entries) {
        _webFallbackStore[entry.record.id] = entry;
      }
      return;
    }

    final Database db = await _dbService.database;
    await db.transaction((Transaction txn) async {
      for (final PendingBookingEntry entry in entries) {
        final BookingFirestoreDto dto =
            BookingFirestoreDto.fromDomain(entry.record);
        await txn.insert(
          LocalDbConstants.tablePendingBookings,
          <String, Object?>{
            LocalDbConstants.colBookingId: entry.record.id,
            LocalDbConstants.colUid: entry.record.uid,
            LocalDbConstants.colAttemptId: entry.record.attemptId,
            LocalDbConstants.colCartDocId: entry.cartDocId,
            LocalDbConstants.colPayloadJson: jsonEncode(dto.toJson()),
            LocalDbConstants.colCreatedAtMs: entry.record.createdAtMs,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  /// Returns all queued pending booking entries for [uid], newest first.
  Future<List<PendingBookingEntry>> getAllByUid(String uid) async {
    if (_useWebFallback) {
      final List<PendingBookingEntry> list = _webFallbackStore.values
          .where((PendingBookingEntry e) => e.record.uid == uid)
          .toList()
        ..sort(
          (PendingBookingEntry a, PendingBookingEntry b) =>
              b.record.createdAtMs.compareTo(a.record.createdAtMs),
        );
      return list;
    }

    final Database db = await _dbService.database;
    final List<Map<String, Object?>> rows = await db.query(
      LocalDbConstants.tablePendingBookings,
      where: '${LocalDbConstants.colUid} = ?',
      whereArgs: <Object?>[uid],
      orderBy: '${LocalDbConstants.colCreatedAtMs} DESC',
    );

    final List<PendingBookingEntry> parsed = <PendingBookingEntry>[];
    for (final Map<String, Object?> row in rows) {
      final String? payload = row[LocalDbConstants.colPayloadJson] as String?;
      final String cartDocId =
          (row[LocalDbConstants.colCartDocId] as String?) ?? '';
      if (payload == null || payload.isEmpty) continue;
      try {
        final Object? decoded = jsonDecode(payload);
        if (decoded is Map<String, dynamic>) {
          final BookingRecord? record = BookingFirestoreDto.fromJson(
            decoded,
            fallbackId: row[LocalDbConstants.colBookingId] as String?,
          ).toDomainOrNull(isPendingSync: true);
          if (record != null) {
            parsed
                .add(PendingBookingEntry(record: record, cartDocId: cartDocId));
          }
        }
      } catch (_) {
        // Skip corrupted local pending entries cleanly.
      }
    }
    return parsed;
  }

  /// Removes reconciled pending entries once Firestore commits them.
  Future<void> deleteByIds(List<String> bookingIds) async {
    if (bookingIds.isEmpty) return;
    if (_useWebFallback) {
      for (final String id in bookingIds) {
        _webFallbackStore.remove(id);
      }
      return;
    }

    final Database db = await _dbService.database;
    await db.transaction((Transaction txn) async {
      for (final String id in bookingIds) {
        await txn.delete(
          LocalDbConstants.tablePendingBookings,
          where: '${LocalDbConstants.colBookingId} = ?',
          whereArgs: <Object?>[id],
        );
      }
    });
  }

  /// Clears all locally queued pending bookings on sign-out.
  Future<void> clearAll() async {
    if (_useWebFallback) {
      _webFallbackStore.clear();
      return;
    }

    final Database db = await _dbService.database;
    await db.delete(LocalDbConstants.tablePendingBookings);
  }
}
