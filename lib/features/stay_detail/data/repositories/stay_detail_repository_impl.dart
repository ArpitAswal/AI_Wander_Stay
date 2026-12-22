import 'package:wanderstay/core/network/api_config.dart';
import 'package:wanderstay/core/network/api_exception.dart';
import 'package:wanderstay/core/storage/json_cache_service.dart';
import 'package:wanderstay/features/explore/data/datasources/booking_remote_datasource.dart';
import 'package:wanderstay/features/explore/data/datasources/explore_cache_datasource.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/stay_detail/data/models/hotel_details_dto.dart';
import 'package:wanderstay/features/stay_detail/domain/entities/stay_details.dart';
import 'package:wanderstay/features/stay_detail/domain/repositories/stay_detail_repository.dart';

/// [StayDetailRepository] backed by [BookingRemoteDataSource] and
/// [ExploreCacheDataSource] (`JsonCacheService` + bundled fixture fallback).
class StayDetailRepositoryImpl implements StayDetailRepository {
  /// Creates a [StayDetailRepositoryImpl].
  const StayDetailRepositoryImpl({
    required BookingRemoteDataSource remoteDataSource,
    required ExploreCacheDataSource cacheDataSource,
    bool enableBundledCacheFallback = true,
  })  : _remoteDataSource = remoteDataSource,
        _cacheDataSource = cacheDataSource,
        _enableBundledCacheFallback = enableBundledCacheFallback;

  final BookingRemoteDataSource _remoteDataSource;
  final ExploreCacheDataSource _cacheDataSource;
  final bool _enableBundledCacheFallback;

  @override
  Future<ExploreFeedResult<StayDetails>> getHotelDetails({
    required String hotelId,
    required DateTime arrivalDate,
    required DateTime departureDate,
    int adults = 1,
    int roomQty = 1,
    StayListing? previewListing,
    bool useCache = true,
  }) async {
    final String cleanHotelId = hotelId.trim();
    if (cleanHotelId.isEmpty) {
      throw const StayDetailsUnavailableException();
    }

    final String arrivalStr =
        BookingRemoteDataSource.formatApiDate(arrivalDate);
    final String departureStr =
        BookingRemoteDataSource.formatApiDate(departureDate);
    final int requestedNights =
        departureDate.difference(arrivalDate).inDays.clamp(1, 365);
    final String cacheKey = _cacheDataSource.hotelDetailsKey(
      hotelId: cleanHotelId,
      arrivalDate: arrivalStr,
      departureDate: departureStr,
      adults: adults,
      roomQty: roomQty,
    );

    if (useCache) {
      final ExploreFeedResult<StayDetails>? cachedHit = await _readFromCache(
        cacheKey: cacheKey,
        hotelId: cleanHotelId,
        requestedNights: requestedNights,
        previewListing: previewListing,
      );
      if (cachedHit != null) return cachedHit;

      if (_enableBundledCacheFallback) {
        final ExploreFeedResult<StayDetails>? bundledHit =
            await _readFromBundledFixture(
          cacheKey: cacheKey,
          hotelId: cleanHotelId,
          requestedNights: requestedNights,
          previewListing: previewListing,
        );
        if (bundledHit != null) return bundledHit;
      }

      throw const StayDetailsUnavailableException();
    }

    final Map<String, dynamic> body = await _remoteDataSource.getHotelDetails(
      hotelId: cleanHotelId,
      arrivalDate: arrivalDate,
      departureDate: departureDate,
      adults: adults,
      roomQty: roomQty,
    );
    final StayDetails? parsed = _parseHotelDetailsResponse(
      body,
      requestedNights: requestedNights,
      previewListing: previewListing,
    );
    if (parsed == null) {
      throw const StayDetailsUnavailableException();
    }

    final DateTime savedAt = await _cacheDataSource.write(cacheKey, body);
    return ExploreFeedResult<StayDetails>(
      items: <StayDetails>[parsed],
      isFromCache: false,
      cachedAt: savedAt,
    );
  }

  Future<ExploreFeedResult<StayDetails>?> _readFromCache({
    required String cacheKey,
    required String hotelId,
    required int requestedNights,
    StayListing? previewListing,
  }) async {
    final JsonCacheEntry? cached = await _cacheDataSource.read(cacheKey);
    if (cached?.payload is! Map<String, dynamic>) return null;
    final Map<String, dynamic>? matched = HotelDetailsDto.findMatchingPayload(
      cached!.payload,
      hotelId: hotelId,
    );
    if (matched == null) return null;
    final StayDetails? parsed = _parseHotelDetailsResponse(
      matched,
      requestedNights: requestedNights,
      previewListing: previewListing,
    );
    if (parsed == null) return null;
    return ExploreFeedResult<StayDetails>(
      items: <StayDetails>[parsed],
      isFromCache: true,
      cachedAt: cached.savedAt,
    );
  }

  Future<ExploreFeedResult<StayDetails>?> _readFromBundledFixture({
    required String cacheKey,
    required String hotelId,
    required int requestedNights,
    StayListing? previewListing,
  }) async {
    final Object? bundled = await _cacheDataSource
        .readBundledJson(ApiConfig.bundledGetHotelDetailsAsset);
    final Map<String, dynamic>? matched = HotelDetailsDto.findMatchingPayload(
      bundled,
      hotelId: hotelId,
    );
    if (matched == null) return null;
    final StayDetails? parsed = _parseHotelDetailsResponse(
      matched,
      requestedNights: requestedNights,
      previewListing: previewListing,
    );
    if (parsed == null) return null;
    final DateTime savedAt = await _cacheDataSource.write(cacheKey, matched);
    return ExploreFeedResult<StayDetails>(
      items: <StayDetails>[parsed],
      isFromCache: true,
      cachedAt: savedAt,
    );
  }

  static StayDetails? _parseHotelDetailsResponse(
    Map<String, dynamic> body, {
    required int requestedNights,
    StayListing? previewListing,
  }) {
    final Object? rawData = body['data'];
    if (rawData is! Map<String, dynamic>) return null;
    return HotelDetailsDto(rawData).toDomainOrNull(
      requestedNights: requestedNights,
      previewListing: previewListing,
    );
  }
}
