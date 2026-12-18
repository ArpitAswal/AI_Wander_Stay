import 'dart:async';
import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:wanderstay/core/constants/local_db_constants.dart';
import 'package:wanderstay/core/error/local_db_exception.dart';
import 'package:wanderstay/core/storage/dao/base_dao.dart';
import 'package:wanderstay/core/storage/local_database_service.dart';
import 'package:wanderstay/features/explore/data/models/hotel_listing_dto.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';

/// Local SQLite Data Access Object persisting bookmarked stays (`saved_stays`)
/// across sessions for both guests and signed-in users (`BaseDao`).
class LocalSavedStaysDao implements BaseDao {
  /// Creates a [LocalSavedStaysDao] backed by [_databaseService].
  LocalSavedStaysDao(this._databaseService, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final LocalDatabaseService _databaseService;
  final DateTime Function() _now;
  final StreamController<List<StayListing>> _changesController =
      StreamController<List<StayListing>>.broadcast();

  /// Queries all saved stays ordered from newest bookmark to oldest.
  Future<List<StayListing>> getAll() async {
    try {
      final Database db = await _databaseService.database;
      final List<Map<String, Object?>> rows = await db.query(
        LocalDbConstants.tableSavedStays,
        orderBy: '${LocalDbConstants.colSavedAtMs} DESC',
      );
      final List<StayListing> items = <StayListing>[];
      for (final Map<String, Object?> row in rows) {
        final StayListing? parsed = _parseRow(row);
        if (parsed != null) items.add(parsed);
      }
      return List<StayListing>.unmodifiable(items);
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbReadException('Failed to read saved stays: $error');
    }
  }

  /// Emits all currently saved stays on subscribe and re-emits after every toggle.
  Stream<List<StayListing>> watchAll() async* {
    yield await getAll();
    yield* _changesController.stream;
  }

  /// Toggles [listing] inside `saved_stays`: deletes if already present or
  /// inserts if missing, then broadcasts the updated list. Returns `true` when
  /// saved, `false` when removed.
  Future<bool> toggle(StayListing listing) async {
    try {
      final Database db = await _databaseService.database;
      final List<Map<String, Object?>> existing = await db.query(
        LocalDbConstants.tableSavedStays,
        columns: <String>[LocalDbConstants.colStayId],
        where: '${LocalDbConstants.colStayId} = ?',
        whereArgs: <Object?>[listing.id],
        limit: 1,
      );

      final bool savedAfter;
      if (existing.isNotEmpty) {
        await db.delete(
          LocalDbConstants.tableSavedStays,
          where: '${LocalDbConstants.colStayId} = ?',
          whereArgs: <Object?>[listing.id],
        );
        savedAfter = false;
      } else {
        final HotelListingDto dto = HotelListingDto.fromDomain(listing);
        await db.insert(
          LocalDbConstants.tableSavedStays,
          <String, Object?>{
            LocalDbConstants.colStayId: listing.id,
            LocalDbConstants.colStayName: listing.name,
            LocalDbConstants.colStayCity: listing.city,
            LocalDbConstants.colStayCountry: listing.country,
            LocalDbConstants.colCoverPhotoUrl: listing.coverPhotoUrl,
            LocalDbConstants.colRatingOutOfFive: listing.ratingOutOfFive,
            LocalDbConstants.colReviewScoreWord: listing.reviewScoreWord,
            LocalDbConstants.colReviewCount: listing.reviewCount,
            LocalDbConstants.colNightlyPrice: listing.nightlyPrice,
            LocalDbConstants.colCurrencyCode: listing.currencyCode,
            LocalDbConstants.colCategoryId: listing.category.genericId ?? 'all',
            LocalDbConstants.colPayloadJson: jsonEncode(dto.toJson()),
            LocalDbConstants.colSavedAtMs:
                _now().toUtc().millisecondsSinceEpoch,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        savedAfter = true;
      }

      final List<StayListing> updated = await getAll();
      if (!_changesController.isClosed) {
        _changesController.add(updated);
      }
      return savedAfter;
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbWriteException('Failed to toggle saved stay: $error');
    }
  }

  /// Removes every row from `saved_stays`.
  Future<void> clearAll() async {
    try {
      final Database db = await _databaseService.database;
      await db.delete(LocalDbConstants.tableSavedStays);
      if (!_changesController.isClosed) {
        _changesController.add(const <StayListing>[]);
      }
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbWriteException('Failed to clear saved stays: $error');
    }
  }

  StayListing? _parseRow(Map<String, Object?> row) {
    final String? rawPayload = row[LocalDbConstants.colPayloadJson] as String?;
    if (rawPayload != null && rawPayload.trim().isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(rawPayload);
        if (decoded is Map<String, dynamic>) {
          final StayListing? fromJson =
              HotelListingDto.fromSavedJson(decoded).toDomainOrNull();
          if (fromJson != null) return fromJson;
        }
      } catch (_) {}
    }

    // Fallback to flat SQLite columns if JSON payload was damaged/truncated.
    final String id = (row[LocalDbConstants.colStayId] as String?) ?? '';
    final String name = (row[LocalDbConstants.colStayName] as String?) ?? '';
    final String cover =
        (row[LocalDbConstants.colCoverPhotoUrl] as String?) ?? '';
    if (id.isEmpty || name.isEmpty || cover.isEmpty) return null;

    return HotelListingDto.fromSavedJson(<String, dynamic>{
      'id': id,
      'name': name,
      'city': row[LocalDbConstants.colStayCity] ?? '',
      'country': row[LocalDbConstants.colStayCountry] ?? '',
      'coverPhotoUrl': cover,
      'rawReviewScore':
          ((row[LocalDbConstants.colRatingOutOfFive] as num?) ?? 0.0) * 2.0,
      'reviewScoreWord': row[LocalDbConstants.colReviewScoreWord] ?? '',
      'reviewCount': row[LocalDbConstants.colReviewCount] ?? 0,
      'nightlyPrice': row[LocalDbConstants.colNightlyPrice] ?? 0.0,
      'totalPrice': row[LocalDbConstants.colNightlyPrice] ?? 0.0,
      'currencyCode': row[LocalDbConstants.colCurrencyCode] ?? 'USD',
      'nights': 1,
      'categoryId': row[LocalDbConstants.colCategoryId] ?? 'all',
    }).toDomainOrNull();
  }

  /// Closes the internal stream controller on test/app teardown.
  Future<void> dispose() async {
    if (!_changesController.isClosed) {
      await _changesController.close();
    }
  }
}
