import 'dart:async';
import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:wanderstay/core/constants/local_db_constants.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/error/local_db_exception.dart';
import 'package:wanderstay/core/network/api_config.dart';
import 'package:wanderstay/core/storage/dao/base_dao.dart';
import 'package:wanderstay/core/storage/local_database_service.dart';
import 'package:wanderstay/features/explore/data/models/hotel_listing_dto.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/saved/domain/entities/saved_stay.dart';

/// Local SQLite Data Access Object persisting bookmarked stays (`saved_stays`)
/// with timestamps across sessions for both guests and signed-in users (`BaseDao`).
class LocalSavedStaysDao implements BaseDao {
  /// Creates a [LocalSavedStaysDao] backed by [_databaseService].
  LocalSavedStaysDao(this._databaseService, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final LocalDatabaseService _databaseService;
  final DateTime Function() _now;
  final StreamController<List<SavedStay>> _changesController =
      StreamController<List<SavedStay>>.broadcast();

  /// Queries all saved stays ordered from newest bookmark to oldest.
  Future<List<SavedStay>> getAll() async {
    try {
      final Database db = await _databaseService.database;
      final List<Map<String, Object?>> rows = await db.query(
        LocalDbConstants.tableSavedStays,
        orderBy: '${LocalDbConstants.colSavedAtMs} DESC',
      );
      final List<SavedStay> items = <SavedStay>[];
      for (final Map<String, Object?> row in rows) {
        final SavedStay? parsed = _parseRow(row);
        if (parsed != null) items.add(parsed);
      }
      return List<SavedStay>.unmodifiable(items);
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbReadException('Failed to read saved stays: $error');
    }
  }

  /// Emits all currently saved stays on subscribe and re-emits after every write.
  Stream<List<SavedStay>> watchAll() async* {
    yield await getAll();
    yield* _changesController.stream;
  }

  /// Inserts or replaces [entry] in `saved_stays`, then broadcasts updates.
  Future<void> upsert(SavedStay entry) async {
    try {
      final Database db = await _databaseService.database;
      await db.insert(
        LocalDbConstants.tableSavedStays,
        _toRow(entry),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _broadcastUpdated();
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbWriteException('Failed to save stay: $error');
    }
  }

  /// Removes [stayId] from `saved_stays`, then broadcasts updates.
  Future<void> remove(String stayId) async {
    try {
      final Database db = await _databaseService.database;
      await db.delete(
        LocalDbConstants.tableSavedStays,
        where: '${LocalDbConstants.colStayId} = ?',
        whereArgs: <Object?>[stayId],
      );
      await _broadcastUpdated();
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbWriteException('Failed to remove saved stay: $error');
    }
  }

  /// Atomically replaces every row in `saved_stays` with [entries].
  Future<void> replaceAll(List<SavedStay> entries) async {
    try {
      final Database db = await _databaseService.database;
      await db.transaction((Transaction txn) async {
        await txn.delete(LocalDbConstants.tableSavedStays);
        for (final SavedStay entry in entries) {
          await txn.insert(
            LocalDbConstants.tableSavedStays,
            _toRow(entry),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      });
      await _broadcastUpdated();
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbWriteException('Failed to replace saved stays: $error');
    }
  }

  /// Removes every row from `saved_stays`.
  Future<void> clearAll() async {
    try {
      final Database db = await _databaseService.database;
      await db.delete(LocalDbConstants.tableSavedStays);
      if (!_changesController.isClosed) {
        _changesController.add(const <SavedStay>[]);
      }
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbWriteException('Failed to clear saved stays: $error');
    }
  }

  Map<String, Object?> _toRow(SavedStay entry) {
    final StayListing listing = entry.listing;
    final int fallbackNow = _now().toUtc().millisecondsSinceEpoch;
    final int savedAtMs = entry.savedAtMs > 0 ? entry.savedAtMs : fallbackNow;
    final int updatedAtMs =
        entry.updatedAtMs >= savedAtMs ? entry.updatedAtMs : savedAtMs;
    final HotelListingDto dto = HotelListingDto.fromDomain(listing);
    final Map<String, dynamic> payload = dto.toJson()
      ..['updatedAtMs'] = updatedAtMs;

    return <String, Object?>{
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
      LocalDbConstants.colPayloadJson: jsonEncode(payload),
      LocalDbConstants.colSavedAtMs: savedAtMs,
    };
  }

  Future<void> _broadcastUpdated() async {
    final List<SavedStay> updated = await getAll();
    if (!_changesController.isClosed) {
      _changesController.add(updated);
    }
  }

  SavedStay? _parseRow(Map<String, Object?> row) {
    final int savedAtMs = (row[LocalDbConstants.colSavedAtMs] as int?) ?? 0;
    int updatedAtMs = savedAtMs;
    StayListing? listing;

    final String? rawPayload = row[LocalDbConstants.colPayloadJson] as String?;
    if (rawPayload != null && rawPayload.trim().isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(rawPayload);
        if (decoded is Map<String, dynamic>) {
          final Object? rawUpdated = decoded['updatedAtMs'];
          if (rawUpdated is int && rawUpdated > 0) {
            updatedAtMs = rawUpdated;
          }
          // Build StayListing directly so stays without coverPhotoUrl (e.g.
          // deep-link saves) are preserved instead of silently dropped.
          final HotelListingDto dto = HotelListingDto.fromSavedJson(decoded);
          if (dto.id.isNotEmpty && dto.name.isNotEmpty) {
            listing = StayListing(
              id: dto.id,
              name: dto.name,
              city: dto.city,
              country: dto.country,
              countryCode: dto.countryCode,
              coverPhotoUrl: dto.coverPhotoUrl,
              photoUrls: List<String>.unmodifiable(dto.photoUrls),
              ratingOutOfFive:
                  StayListing.normalizeTenPointToFiveStar(dto.rawReviewScore),
              rawReviewScore: dto.rawReviewScore,
              reviewScoreWord: dto.reviewScoreWord,
              reviewCount: dto.reviewCount,
              nightlyPrice: dto.nightlyPrice,
              totalPrice: dto.totalPrice,
              currencyCode: dto.currencyCode,
              nights: dto.nights,
              propertyClass: dto.propertyClass,
              category: dto.category,
              checkinDate: dto.checkinDate,
              checkoutDate: dto.checkoutDate,
              latitude: dto.latitude,
              longitude: dto.longitude,
              accessibilityLabel: dto.accessibilityLabel,
            );
          }
        }
      } catch (_) {}
    }

    if (listing == null) {
      final String id = (row[LocalDbConstants.colStayId] as String?) ?? '';
      final String name = (row[LocalDbConstants.colStayName] as String?) ?? '';
      if (id.isEmpty || name.isEmpty) return null;

      final String cover =
          (row[LocalDbConstants.colCoverPhotoUrl] as String?) ?? '';
      final double ratingFive =
          ((row[LocalDbConstants.colRatingOutOfFive] as num?) ?? 0.0)
              .toDouble();
      final double nightly =
          ((row[LocalDbConstants.colNightlyPrice] as num?) ?? 0.0).toDouble();
      final String categoryId =
          (row[LocalDbConstants.colCategoryId] as String?) ?? 'all';
      listing = StayListing(
        id: id,
        name: name,
        city: (row[LocalDbConstants.colStayCity] as String?) ?? '',
        country: (row[LocalDbConstants.colStayCountry] as String?) ?? '',
        countryCode: '',
        coverPhotoUrl: cover,
        photoUrls: cover.isEmpty ? const <String>[] : <String>[cover],
        ratingOutOfFive: ratingFive,
        rawReviewScore: ratingFive * 2.0,
        reviewScoreWord:
            (row[LocalDbConstants.colReviewScoreWord] as String?) ?? '',
        reviewCount: (row[LocalDbConstants.colReviewCount] as int?) ?? 0,
        nightlyPrice: nightly,
        totalPrice: nightly,
        currencyCode: (row[LocalDbConstants.colCurrencyCode] as String?) ??
            ApiConfig.defaultCurrencyCode,
        nights: 1,
        propertyClass: 0,
        category: StayCategory.fromGenericId(categoryId) ?? StayCategory.all,
      );
    }

    return SavedStay(
      listing: listing,
      savedAtMs: savedAtMs,
      updatedAtMs: updatedAtMs,
    );
  }

  /// Closes the internal stream controller on test/app teardown.
  Future<void> dispose() async {
    if (!_changesController.isClosed) {
      await _changesController.close();
    }
  }
}
