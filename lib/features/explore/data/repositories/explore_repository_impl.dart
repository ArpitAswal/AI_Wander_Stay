import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/network/api_config.dart';
import 'package:wanderstay/core/network/api_exception.dart';
import 'package:wanderstay/core/storage/json_cache_service.dart';
import 'package:wanderstay/features/explore/data/datasources/booking_remote_datasource.dart';
import 'package:wanderstay/features/explore/data/datasources/explore_cache_datasource.dart';
import 'package:wanderstay/features/explore/data/models/destination_dto.dart';
import 'package:wanderstay/features/explore/data/models/filter_category_mapper.dart';
import 'package:wanderstay/features/explore/data/models/hotel_listing_dto.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/explore/domain/repositories/explore_repository.dart';

/// Repository coordinating Booking.com RapidAPI (`booking-com15`) fetches and
/// private JSON file caching (`ExploreCacheDataSource`) controlled by `useCache`.
final class ExploreRepositoryImpl implements ExploreRepository {
  /// Creates an [ExploreRepositoryImpl].
  ///
  /// When [enableBundledCacheFallback] is `true` (default), `useCache: true`
  /// falls back to the bundled `rapidAPIJson/` responses if the device cache is
  /// still empty, preventing unnecessary RapidAPI calls during development.
  const ExploreRepositoryImpl({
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
  Future<DestinationItem> resolvePrimaryDestination({
    required String city,
    required String country,
    bool useCache = true,
  }) async {
    final String cleanCity =
        city.trim().isNotEmpty ? city.trim() : ApiConfig.defaultCity;
    final String cleanCountry =
        country.trim().isNotEmpty ? country.trim() : ApiConfig.defaultCountry;
    final String cacheKey =
        _cacheDataSource.destinationKey('${cleanCity}_$cleanCountry');

    if (useCache) {
      final JsonCacheEntry? cached = await _cacheDataSource.read(cacheKey);
      if (cached?.payload is Map<String, dynamic>) {
        final DestinationItem? parsed =
            DestinationDto.fromJson(cached!.payload as Map<String, dynamic>)
                .toDomainOrNull();
        if (parsed != null) return parsed;
      }

      if (_enableBundledCacheFallback) {
        final Map<String, dynamic>? bundled = await _cacheDataSource
            .readBundledFixture(ApiConfig.bundledSearchDestinationAsset);
        if (bundled != null) {
          final List<DestinationDto> dtos = _extractDestinationDtos(bundled);
          final DestinationItem? bundledMatch = DestinationDto.pickBestMatch(
            dtos,
            city: cleanCity,
            country: cleanCountry,
          );
          final DestinationItem fallbackMatch = (bundledMatch != null &&
                  bundledMatch.country.trim().toLowerCase() ==
                      cleanCountry.toLowerCase())
              ? bundledMatch
              : DestinationItem(
                  destId: '-2092174',
                  searchType: 'city',
                  name: cleanCity,
                  cityName: cleanCity,
                  country: cleanCountry,
                  countryCode: 'in',
                  label: '$cleanCity, $cleanCountry',
                );
          await _cacheDataSource.write(
            cacheKey,
            _destinationToJson(fallbackMatch),
          );
          return fallbackMatch;
        }
      }
    }

    // Query city directly (avoid searching country name alone, which collides
    // with substrings like "India" -> "Indianapolis"), then rank by city+country.
    final Map<String, dynamic> body =
        await _remoteDataSource.searchDestination(query: cleanCity);
    final List<DestinationDto> dtos = _extractDestinationDtos(body);
    final DestinationItem? matched = DestinationDto.pickBestMatch(
      dtos,
      city: cleanCity,
      country: cleanCountry,
    );

    if (matched == null) {
      throw const BadResponseApiException(
        'No matching destination returned by Booking API.',
      );
    }

    await _cacheDataSource.write(
      cacheKey,
      DestinationDto(
        destId: matched.destId,
        searchType: matched.searchType,
        name: matched.name,
        cityName: matched.cityName,
        country: matched.country,
        countryCode: matched.countryCode,
        label: matched.label,
        imageUrl: matched.imageUrl,
        hotelsCount: matched.hotelsCount,
        latitude: matched.latitude,
        longitude: matched.longitude,
      ).toJson(),
    );
    return matched;
  }

  @override
  Future<ExploreFeedResult<DestinationItem>> getPopularDestinations({
    String country = ApiConfig.defaultCountry,
    String? countryCode,
    bool useCache = true,
  }) async {
    final String targetCountry =
        country.trim().isNotEmpty ? country.trim() : ApiConfig.defaultCountry;
    final String cacheCountryKey =
        (countryCode != null && countryCode.trim().isNotEmpty)
            ? countryCode.trim()
            : targetCountry;
    final String cacheKey = _cacheDataSource.popularDestinationsKey(
      countryKey: cacheCountryKey,
    );
    if (useCache) {
      final JsonCacheEntry? cached = await _cacheDataSource.read(cacheKey);
      if (cached?.payload is List<dynamic>) {
        final List<dynamic> rawList = cached!.payload as List<dynamic>;
        final List<DestinationItem> items = rawList
            .whereType<Map<String, dynamic>>()
            .map((Map<String, dynamic> e) =>
                DestinationDto.fromJson(e).toDomainOrNull())
            .whereType<DestinationItem>()
            .where(
              (DestinationItem d) =>
                  d.searchType.toLowerCase() != 'airport' &&
                  d.country.trim().toLowerCase() == targetCountry.toLowerCase(),
            )
            .toList(growable: false);
        if (items.length != rawList.length) {
          await _cacheDataSource.write(
            cacheKey,
            items.map(_destinationToJson).toList(growable: false),
          );
        }
        return ExploreFeedResult<DestinationItem>(
          items: items,
          isFromCache: true,
          cachedAt: cached.savedAt,
        );
      }

      if (_enableBundledCacheFallback) {
        final Map<String, dynamic>? bundled = await _cacheDataSource
            .readBundledFixture(ApiConfig.bundledSearchDestinationAsset);
        if (bundled != null) {
          final List<DestinationItem> bundledItems =
              _extractDestinationDtos(bundled)
                  .map((DestinationDto d) => d.toDomainOrNull())
                  .whereType<DestinationItem>()
                  .where(
                    (DestinationItem d) =>
                        d.searchType.toLowerCase() != 'airport' &&
                        d.country.trim().toLowerCase() ==
                            targetCountry.toLowerCase(),
                  )
                  .toList(growable: false);
          final DateTime savedAt = await _cacheDataSource.write(
            cacheKey,
            bundledItems.map(_destinationToJson).toList(growable: false),
          );
          return ExploreFeedResult<DestinationItem>(
            items: bundledItems,
            isFromCache: true,
            cachedAt: savedAt,
          );
        }
      }
    }

    final List<DestinationItem> resolved = <DestinationItem>[];
    ApiException? lastError;
    bool abortedByRateLimit = false;

    // 1) Try dynamic country query first (`searchDestination?query=<country>`)
    // and keep strictly in-country non-airport hits.
    try {
      final Map<String, dynamic> countryBody =
          await _remoteDataSource.searchDestination(query: targetCountry);
      final List<DestinationDto> countryDtos =
          _extractDestinationDtos(countryBody);
      for (final DestinationDto dto in countryDtos) {
        final DestinationItem? item = dto.toDomainOrNull();
        if (item == null) continue;
        if (item.country.trim().toLowerCase() != targetCountry.toLowerCase()) {
          continue;
        }
        if (item.searchType.toLowerCase() == 'airport') continue;
        if (!resolved.any((DestinationItem d) => d.destId == item.destId)) {
          resolved.add(item);
        }
      }
    } on ApiException catch (err) {
      lastError = err;
      if (err is MissingApiKeyException ||
          err is UnauthorizedApiException ||
          err is RateLimitApiException) {
        rethrow;
      }
    }

    // 2) If dynamic country search returned < 2 in-country hits (e.g. "India"
    // returns US/Colombia substring matches), resolve curated cities scoped
    // strictly to targetCountry with gentle pacing to avoid burst 429 limits.
    if (resolved.length < 2) {
      final List<String> cityQueries = ApiConfig.popularCitiesForCountry(
        country: targetCountry,
        countryCode: countryCode,
      );
      for (int i = 0; i < cityQueries.length; i++) {
        if (i > 0) {
          await Future<void>.delayed(const Duration(milliseconds: 350));
        }
        final String cityQuery = cityQueries[i];
        try {
          final Map<String, dynamic> body =
              await _remoteDataSource.searchDestination(query: cityQuery);
          final List<DestinationDto> dtos = _extractDestinationDtos(body);
          final DestinationItem? best = DestinationDto.pickBestMatch(
            dtos,
            city: cityQuery,
            country: targetCountry,
          );
          if (best != null &&
              best.country.trim().toLowerCase() ==
                  targetCountry.toLowerCase() &&
              !resolved.any((DestinationItem d) => d.destId == best.destId)) {
            resolved.add(best);
          }
        } on ApiException catch (err) {
          lastError = err;
          if (err is RateLimitApiException) {
            abortedByRateLimit = true;
          }
          // Stop immediately on hard quota/key errors instead of burning extra calls.
          if (err is MissingApiKeyException ||
              err is UnauthorizedApiException ||
              err is RateLimitApiException) {
            if (resolved.isEmpty) rethrow;
            break;
          }
        }
      }
    }

    if (resolved.isEmpty && lastError != null) {
      throw lastError;
    }

    DateTime? savedAt;
    // Never overwrite device cache with an incomplete list when 429 aborted the loop.
    if (!abortedByRateLimit && resolved.isNotEmpty) {
      savedAt = await _cacheDataSource.write(
        cacheKey,
        resolved.map(_destinationToJson).toList(growable: false),
      );
    }

    return ExploreFeedResult<DestinationItem>(
      items: List<DestinationItem>.unmodifiable(resolved),
      isFromCache: false,
      cachedAt: savedAt,
    );
  }

  @override
  Future<ExploreFeedResult<ExploreFilterCategory>> getAvailableCategories({
    required DestinationItem destination,
    required DateTime arrivalDate,
    required DateTime departureDate,
    bool useCache = true,
  }) async {
    final String arrivalStr =
        BookingRemoteDataSource.formatApiDate(arrivalDate);
    final String departureStr =
        BookingRemoteDataSource.formatApiDate(departureDate);
    final String cacheKey = _cacheDataSource.filterKey(
      destId: destination.destId,
      arrivalDate: arrivalStr,
      departureDate: departureStr,
    );

    if (useCache) {
      final JsonCacheEntry? cached = await _cacheDataSource.read(cacheKey);
      if (cached?.payload is Map<String, dynamic>) {
        final List<ExploreFilterCategory> parsed =
            FilterCategoryMapper.parsePropertyCategories(
          cached!.payload as Map<String, dynamic>,
        );
        return ExploreFeedResult<ExploreFilterCategory>(
          items: parsed,
          isFromCache: true,
          cachedAt: cached.savedAt,
        );
      }

      if (_enableBundledCacheFallback) {
        final Map<String, dynamic>? bundled = await _cacheDataSource
            .readBundledFixture(ApiConfig.bundledGetFilterAsset);
        if (bundled != null) {
          final DateTime savedAt =
              await _cacheDataSource.write(cacheKey, bundled);
          return ExploreFeedResult<ExploreFilterCategory>(
            items: FilterCategoryMapper.parsePropertyCategories(bundled),
            isFromCache: true,
            cachedAt: savedAt,
          );
        }
      }
    }

    final Map<String, dynamic> body = await _remoteDataSource.getFilter(
      destId: destination.destId,
      searchType: destination.searchType,
      arrivalDate: arrivalDate,
      departureDate: departureDate,
    );

    final DateTime savedAt = await _cacheDataSource.write(cacheKey, body);
    return ExploreFeedResult<ExploreFilterCategory>(
      items: FilterCategoryMapper.parsePropertyCategories(body),
      isFromCache: false,
      cachedAt: savedAt,
    );
  }

  @override
  Future<ExploreFeedResult<StayListing>> getFeaturedStays({
    required DestinationItem destination,
    required DateTime arrivalDate,
    required DateTime departureDate,
    StayCategory category = StayCategory.all,
    bool useCache = true,
  }) {
    return _fetchHotelsSection(
      destination: destination,
      arrivalDate: arrivalDate,
      departureDate: departureDate,
      sortBy: ApiConfig.sortByPopularity,
      category: category,
      useCache: useCache,
    );
  }

  @override
  Future<ExploreFeedResult<StayListing>> getTopRatedStays({
    required DestinationItem destination,
    required DateTime arrivalDate,
    required DateTime departureDate,
    StayCategory category = StayCategory.all,
    bool useCache = true,
  }) {
    return _fetchHotelsSection(
      destination: destination,
      arrivalDate: arrivalDate,
      departureDate: departureDate,
      sortBy: ApiConfig.sortByBestReviewed,
      category: category,
      useCache: useCache,
    );
  }

  @override
  Future<ExploreFeedResult<StayListing>> getCategoryStays({
    required DestinationItem destination,
    required DateTime arrivalDate,
    required DateTime departureDate,
    required StayCategory category,
    bool useCache = true,
  }) {
    // Pass sortBy = null so the 3rd chip-filtered section uses Booking.com's
    // default relevance order without duplicating popularity/review sort sections.
    return _fetchHotelsSection(
      destination: destination,
      arrivalDate: arrivalDate,
      departureDate: departureDate,
      sortBy: null,
      category: category,
      useCache: useCache,
    );
  }

  Future<ExploreFeedResult<StayListing>> _fetchHotelsSection({
    required DestinationItem destination,
    required DateTime arrivalDate,
    required DateTime departureDate,
    required String? sortBy,
    required StayCategory category,
    required bool useCache,
  }) async {
    final String arrivalStr =
        BookingRemoteDataSource.formatApiDate(arrivalDate);
    final String departureStr =
        BookingRemoteDataSource.formatApiDate(departureDate);
    final int requestedNights =
        departureDate.difference(arrivalDate).inDays.clamp(1, 365);
    final String categoryKey = category.genericId ?? 'all';
    final String sortKey =
        (sortBy == null || sortBy.isEmpty) ? 'default' : sortBy;
    final String cacheKey = _cacheDataSource.hotelsKey(
      destId: destination.destId,
      sortBy: sortKey,
      categoryKey: categoryKey,
      arrivalDate: arrivalStr,
      departureDate: departureStr,
    );

    if (useCache) {
      final JsonCacheEntry? cached = await _cacheDataSource.read(cacheKey);
      if (cached?.payload is Map<String, dynamic>) {
        final List<StayListing> items = _parseHotelsResponse(
          cached!.payload as Map<String, dynamic>,
          destination: destination,
          requestedNights: requestedNights,
          category: category,
        );
        return ExploreFeedResult<StayListing>(
          items: items,
          isFromCache: true,
          cachedAt: cached.savedAt,
        );
      }

      if (_enableBundledCacheFallback) {
        final Map<String, dynamic>? bundled = await _cacheDataSource
            .readBundledFixture(ApiConfig.bundledSearchHotelsAsset);
        if (bundled != null) {
          final DateTime savedAt =
              await _cacheDataSource.write(cacheKey, bundled);
          final List<StayListing> items = _parseHotelsResponse(
            bundled,
            destination: destination,
            requestedNights: requestedNights,
            category: category,
          );
          return ExploreFeedResult<StayListing>(
            items: items,
            isFromCache: true,
            cachedAt: savedAt,
          );
        }
      }
    }

    final Map<String, dynamic> body = await _remoteDataSource.searchHotels(
      destId: destination.destId,
      searchType: destination.searchType,
      arrivalDate: arrivalDate,
      departureDate: departureDate,
      sortBy: sortBy,
      categoriesFilter: category.genericId,
    );

    final DateTime savedAt = await _cacheDataSource.write(cacheKey, body);
    final List<StayListing> items = _parseHotelsResponse(
      body,
      destination: destination,
      requestedNights: requestedNights,
      category: category,
    );

    return ExploreFeedResult<StayListing>(
      items: items,
      isFromCache: false,
      cachedAt: savedAt,
    );
  }

  @override
  Future<void> clearCache() => _cacheDataSource.clearAll();

  static Map<String, dynamic> _destinationToJson(DestinationItem d) {
    return DestinationDto(
      destId: d.destId,
      searchType: d.searchType,
      name: d.name,
      cityName: d.cityName,
      country: d.country,
      countryCode: d.countryCode,
      label: d.label,
      imageUrl: d.imageUrl,
      hotelsCount: d.hotelsCount,
      latitude: d.latitude,
      longitude: d.longitude,
    ).toJson();
  }

  static List<DestinationDto> _extractDestinationDtos(
    Map<String, dynamic> body,
  ) {
    final Object? rawData = body['data'];
    if (rawData is! List<dynamic>) return const <DestinationDto>[];
    return rawData
        .whereType<Map<String, dynamic>>()
        .map(DestinationDto.fromJson)
        .toList(growable: false);
  }

  static List<StayListing> _parseHotelsResponse(
    Map<String, dynamic> body, {
    required DestinationItem destination,
    required int requestedNights,
    required StayCategory category,
  }) {
    final Object? data = body['data'];
    if (data is! Map<String, dynamic>) return const <StayListing>[];
    final Object? hotels = data['hotels'];
    if (hotels is! List<dynamic>) return const <StayListing>[];

    final List<StayListing> listings = <StayListing>[];
    for (final Object? entry in hotels) {
      if (entry is! Map<String, dynamic>) continue;
      final StayListing? parsed = HotelListingDto.fromApiJson(
        entry,
        fallbackCity: destination.cityName.isNotEmpty
            ? destination.cityName
            : destination.name,
        fallbackCountry: destination.country,
        requestedNights: requestedNights,
        category: category,
      ).toDomainOrNull();
      if (parsed != null) {
        listings.add(parsed);
      }
    }
    return List<StayListing>.unmodifiable(listings);
  }
}
