import 'dart:math' as math;

import 'package:wanderstay/core/constants/app_constants.dart';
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
import 'package:wanderstay/features/explore/domain/entities/explore_search_models.dart';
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
    int pageNumber = 1,
    bool useCache = true,
  }) {
    return _fetchHotelsSection(
      destination: destination,
      arrivalDate: arrivalDate,
      departureDate: departureDate,
      sortBy: ApiConfig.sortByPopularity,
      category: category,
      pageNumber: pageNumber,
      useCache: useCache,
    );
  }

  @override
  Future<ExploreFeedResult<StayListing>> getTopRatedStays({
    required DestinationItem destination,
    required DateTime arrivalDate,
    required DateTime departureDate,
    StayCategory category = StayCategory.all,
    int pageNumber = 1,
    bool useCache = true,
  }) {
    return _fetchHotelsSection(
      destination: destination,
      arrivalDate: arrivalDate,
      departureDate: departureDate,
      sortBy: ApiConfig.sortByBestReviewed,
      category: category,
      pageNumber: pageNumber,
      useCache: useCache,
    );
  }

  @override
  Future<ExploreFeedResult<StayListing>> getCategoryStays({
    required DestinationItem destination,
    required DateTime arrivalDate,
    required DateTime departureDate,
    required StayCategory category,
    int pageNumber = 1,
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
      pageNumber: pageNumber,
      useCache: useCache,
    );
  }

  Future<ExploreFeedResult<StayListing>> _fetchHotelsSection({
    required DestinationItem destination,
    required DateTime arrivalDate,
    required DateTime departureDate,
    required String? sortBy,
    required StayCategory category,
    int pageNumber = 1,
    required bool useCache,
  }) async {
    final int safePage = pageNumber < 1 ? 1 : pageNumber;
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
      pageNumber: safePage,
    );

    if (useCache) {
      final JsonCacheEntry? cached = await _cacheDataSource.read(cacheKey);
      if (cached?.payload is Map<String, dynamic>) {
        final Map<String, dynamic> cachedMap =
            cached!.payload as Map<String, dynamic>;
        final List<StayListing> items = _parseHotelsResponse(
          cachedMap,
          destination: destination,
          requestedNights: requestedNights,
          category: category,
        );
        final int? reportedTotal = _extractTotalResultsCount(cachedMap);
        final bool hasMore = !_enableBundledCacheFallback &&
            items.isNotEmpty &&
            reportedTotal != null &&
            reportedTotal > safePage * items.length;
        return ExploreFeedResult<StayListing>(
          items: items,
          isFromCache: true,
          cachedAt: cached.savedAt,
          totalCount: _enableBundledCacheFallback
              ? items.length
              : (reportedTotal ?? items.length),
          pageNumber: safePage,
          hasMore: hasMore,
        );
      }

      if (_enableBundledCacheFallback && safePage == 1) {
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
            totalCount: items.length,
            pageNumber: 1,
            hasMore: false,
          );
        }
      }

      if (safePage > 1) {
        return ExploreFeedResult<StayListing>(
          items: const <StayListing>[],
          isFromCache: true,
          pageNumber: safePage,
          hasMore: false,
        );
      }
    }

    final Map<String, dynamic> body = await _remoteDataSource.searchHotels(
      destId: destination.destId,
      searchType: destination.searchType,
      arrivalDate: arrivalDate,
      departureDate: departureDate,
      sortBy: sortBy,
      categoriesFilter: category.genericId,
      pageNumber: safePage,
    );

    final DateTime savedAt = await _cacheDataSource.write(cacheKey, body);
    final List<StayListing> items = _parseHotelsResponse(
      body,
      destination: destination,
      requestedNights: requestedNights,
      category: category,
    );
    final int reportedTotal = _extractTotalResultsCount(body) ?? items.length;
    final bool hasMore = items.isNotEmpty &&
        (reportedTotal > safePage * items.length || items.length >= 20);

    return ExploreFeedResult<StayListing>(
      items: items,
      isFromCache: false,
      cachedAt: savedAt,
      totalCount: reportedTotal,
      pageNumber: safePage,
      hasMore: hasMore,
    );
  }

  @override
  Future<ExploreFeedResult<DestinationItem>> searchDestinations({
    required String query,
    bool useCache = true,
  }) async {
    final String cleanQuery = query.trim();
    if (cleanQuery.isEmpty) {
      return const ExploreFeedResult<DestinationItem>(
        items: <DestinationItem>[],
        isFromCache: true,
      );
    }

    final String cacheKey =
        _cacheDataSource.destinationKey('autocomplete_$cleanQuery');
    if (useCache) {
      final JsonCacheEntry? cached = await _cacheDataSource.read(cacheKey);
      if (cached?.payload is List<dynamic>) {
        final List<DestinationItem> items = (cached!.payload as List<dynamic>)
            .whereType<Map<String, dynamic>>()
            .map((Map<String, dynamic> e) =>
                DestinationDto.fromJson(e).toDomainOrNull())
            .whereType<DestinationItem>()
            .toList(growable: false);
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
          final List<DestinationItem> matched = _extractDestinationDtos(bundled)
              .map((DestinationDto d) => d.toDomainOrNull())
              .whereType<DestinationItem>()
              .where(
                (DestinationItem d) => d.searchType.toLowerCase() != 'airport',
              )
              .toList(growable: false);
          final DateTime savedAt = await _cacheDataSource.write(
            cacheKey,
            matched.map(_destinationToJson).toList(growable: false),
          );
          return ExploreFeedResult<DestinationItem>(
            items: matched,
            isFromCache: true,
            cachedAt: savedAt,
          );
        }
      }
    }

    final Map<String, dynamic> body =
        await _remoteDataSource.searchDestination(query: cleanQuery);
    final List<DestinationItem> items = _extractDestinationDtos(body)
        .map((DestinationDto d) => d.toDomainOrNull())
        .whereType<DestinationItem>()
        .where((DestinationItem d) => d.searchType.toLowerCase() != 'airport')
        .toList(growable: false);
    final DateTime savedAt = await _cacheDataSource.write(
      cacheKey,
      items.map(_destinationToJson).toList(growable: false),
    );
    return ExploreFeedResult<DestinationItem>(
      items: items,
      isFromCache: false,
      cachedAt: savedAt,
    );
  }

  @override
  Future<List<ExploreSortOption>> getSortOptions({
    required DestinationItem destination,
    required DateTime arrivalDate,
    required DateTime departureDate,
    bool useCache = true,
  }) async {
    final String arrivalStr =
        BookingRemoteDataSource.formatApiDate(arrivalDate);
    final String departureStr =
        BookingRemoteDataSource.formatApiDate(departureDate);
    final String cacheKey = _cacheDataSource.sortByKey(
      destId: destination.destId,
      arrivalDate: arrivalStr,
      departureDate: departureStr,
    );

    if (useCache) {
      final JsonCacheEntry? cached = await _cacheDataSource.read(cacheKey);
      if (cached?.payload is Map<String, dynamic>) {
        return FilterCategoryMapper.parseSortOptions(
          cached!.payload as Map<String, dynamic>,
        );
      }

      if (_enableBundledCacheFallback) {
        final Map<String, dynamic>? bundled = await _cacheDataSource
            .readBundledFixture(ApiConfig.bundledGetSortByAsset);
        if (bundled != null) {
          await _cacheDataSource.write(cacheKey, bundled);
          return FilterCategoryMapper.parseSortOptions(bundled);
        }
      }
    }

    final Map<String, dynamic> body = await _remoteDataSource.getSortBy(
      destId: destination.destId,
      searchType: destination.searchType,
      arrivalDate: arrivalDate,
      departureDate: departureDate,
    );
    await _cacheDataSource.write(cacheKey, body);
    return FilterCategoryMapper.parseSortOptions(body);
  }

  @override
  Future<ExploreSearchFiltersMeta> getSearchFilters({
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

    Map<String, dynamic>? rawBody;
    if (useCache) {
      final JsonCacheEntry? cached = await _cacheDataSource.read(cacheKey);
      if (cached?.payload is Map<String, dynamic>) {
        rawBody = cached!.payload as Map<String, dynamic>;
      } else if (_enableBundledCacheFallback) {
        final Map<String, dynamic>? bundled = await _cacheDataSource
            .readBundledFixture(ApiConfig.bundledGetFilterAsset);
        if (bundled != null) {
          await _cacheDataSource.write(cacheKey, bundled);
          rawBody = bundled;
        }
      }
    }

    rawBody ??= await _remoteDataSource.getFilter(
      destId: destination.destId,
      searchType: destination.searchType,
      arrivalDate: arrivalDate,
      departureDate: departureDate,
    );
    await _cacheDataSource.write(cacheKey, rawBody);

    return FilterCategoryMapper.parseSearchFilters(rawBody);
  }

  @override
  Future<ExploreSearchResultPage> searchStays({
    required DestinationItem destination,
    required DateTime arrivalDate,
    required DateTime departureDate,
    StayCategory category = StayCategory.all,
    String? sortById,
    ExploreSearchFilters filters = const ExploreSearchFilters(),
    int pageNumber = 1,
    bool useCache = true,
  }) async {
    final int safePage = pageNumber < 1 ? 1 : pageNumber;
    if (useCache) {
      // Cache / offline mode: load the destination stay pool once, apply
      // filters & sorting locally, and slice 10 items per page.
      final ExploreFeedResult<StayListing> baseResult =
          await _fetchHotelsSection(
        destination: destination,
        arrivalDate: arrivalDate,
        departureDate: departureDate,
        sortBy: null,
        category: StayCategory.all,
        useCache: true,
      );

      final List<StayListing> filtered = _applyLocalSearchFilters(
        baseResult.items,
        category: category,
        filters: filters,
      );
      final List<StayListing> sorted = applyLocalSort(filtered, sortById);

      final int start = (safePage - 1) * AppConstants.searchPageSize;
      if (start >= sorted.length) {
        return ExploreSearchResultPage(
          items: const <StayListing>[],
          totalCount: sorted.length,
          pageNumber: safePage,
          hasMore: false,
          isFromCache: baseResult.isFromCache,
          cachedAt: baseResult.cachedAt,
        );
      }
      final int end = math.min(
        start + AppConstants.searchPageSize,
        sorted.length,
      );
      return ExploreSearchResultPage(
        items: List<StayListing>.unmodifiable(sorted.sublist(start, end)),
        totalCount: sorted.length,
        pageNumber: safePage,
        hasMore: end < sorted.length,
        isFromCache: baseResult.isFromCache,
        cachedAt: baseResult.cachedAt,
      );
    }

    final String? categoriesFilter = category.genericId;
    final String arrivalStr =
        BookingRemoteDataSource.formatApiDate(arrivalDate);
    final String departureStr =
        BookingRemoteDataSource.formatApiDate(departureDate);
    final int requestedNights =
        departureDate.difference(arrivalDate).inDays.clamp(1, 365);
    final String filtersKey = (filters.minPrice == null &&
            filters.maxPrice == null)
        ? 'none'
        : '${filters.minPrice?.round() ?? ''}_${filters.maxPrice?.round() ?? ''}';
    final String cacheKey = _cacheDataSource.hotelsKey(
      destId: destination.destId,
      sortBy: (sortById == null || sortById.isEmpty) ? 'default' : sortById,
      categoryKey: category.genericId ?? 'all',
      arrivalDate: arrivalStr,
      departureDate: departureStr,
      pageNumber: safePage,
      roomQty: filters.roomQty,
      adults: filters.adults,
      filtersKey: filtersKey,
    );

    // Return cached page for this exact sort/filter/page if already fetched,
    // so switching back to a previously used sort or scrolling cached pages
    // costs zero API calls.
    final JsonCacheEntry? existingSortCache =
        await _cacheDataSource.read(cacheKey);
    if (existingSortCache?.payload is Map<String, dynamic>) {
      final List<StayListing> rawCached = _parseHotelsResponse(
        existingSortCache!.payload as Map<String, dynamic>,
        destination: destination,
        requestedNights: requestedNights,
        category: category,
      );
      final List<StayListing> cachedItems = sortById == 'price_desc'
          ? applyLocalSort(rawCached, 'price_desc')
          : rawCached;
      final int reportedTotal = _extractTotalResultsCount(
            existingSortCache.payload as Map<String, dynamic>,
          ) ??
          cachedItems.length;
      final bool hasMore = cachedItems.isNotEmpty &&
          (reportedTotal > safePage * cachedItems.length ||
              cachedItems.length >= 20);
      return ExploreSearchResultPage(
        items: cachedItems,
        totalCount: reportedTotal,
        pageNumber: safePage,
        hasMore: hasMore,
        isFromCache: true,
        cachedAt: existingSortCache.savedAt,
      );
    }

    final String? apiSortBy = sortById == 'price_desc' ? null : sortById;
    final Map<String, dynamic> body = await _remoteDataSource.searchHotels(
      destId: destination.destId,
      searchType: destination.searchType,
      arrivalDate: arrivalDate,
      departureDate: departureDate,
      sortBy: apiSortBy,
      categoriesFilter: categoriesFilter,
      priceMin: filters.minPrice,
      priceMax: filters.maxPrice,
      pageNumber: safePage,
      adults: filters.adults,
      roomQty: filters.roomQty,
    );

    final DateTime savedAt = await _cacheDataSource.write(cacheKey, body);
    final List<StayListing> rawItems = _parseHotelsResponse(
      body,
      destination: destination,
      requestedNights: requestedNights,
      category: category,
    );
    final List<StayListing> items = sortById == 'price_desc'
        ? applyLocalSort(rawItems, 'price_desc')
        : rawItems;
    final int reportedTotal = _extractTotalResultsCount(body) ?? items.length;
    final bool hasMore = items.isNotEmpty &&
        (reportedTotal > safePage * items.length || items.length >= 20);

    return ExploreSearchResultPage(
      items: items,
      totalCount: reportedTotal,
      pageNumber: safePage,
      hasMore: hasMore,
      isFromCache: false,
      cachedAt: savedAt,
    );
  }

  static List<StayListing> _applyLocalSearchFilters(
    List<StayListing> items, {
    required StayCategory category,
    required ExploreSearchFilters filters,
  }) {
    return items.where((StayListing stay) {
      if (category != StayCategory.all &&
          !matchesCategoryLocally(stay, category)) {
        return false;
      }
      if (filters.minPrice != null && stay.totalPrice < filters.minPrice!) {
        return false;
      }
      if (filters.maxPrice != null && stay.totalPrice > filters.maxPrice!) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  /// Sorts [items] locally for Explore sections and single-page search results.
  static List<StayListing> applyLocalSort(
    List<StayListing> items,
    String? sortById,
  ) =>
      sortStaysLocally(items, sortById);

  static int? _extractTotalResultsCount(Map<String, dynamic> body) {
    final Object? data = body['data'];
    if (data is! Map<String, dynamic>) return null;
    final Object? meta = data['meta'];
    if (meta is List<dynamic>) {
      for (final Object? entry in meta) {
        if (entry is Map<String, dynamic>) {
          final Object? title = entry['title'];
          if (title is String) {
            final RegExpMatch? match = RegExp(r'(\d+)').firstMatch(title);
            if (match != null) {
              return int.tryParse(match.group(1)!);
            }
          }
        }
      }
    }
    return null;
  }

  @override
  Future<ExploreFeedResult<StayListing>> getDetailPreviewStays({
    required DestinationItem destination,
    required DateTime arrivalDate,
    required DateTime departureDate,
    bool useCache = true,
  }) async {
    // Only surfaced in cache mode from `data.detailPreviewHotels` so live
    // RapidAPI feeds never spend extra quota or display dev-only subsections.
    if (!useCache) {
      return const ExploreFeedResult<StayListing>(
        items: <StayListing>[],
        isFromCache: false,
      );
    }

    final int requestedNights =
        departureDate.difference(arrivalDate).inDays.clamp(1, 365);
    final String arrivalStr =
        BookingRemoteDataSource.formatApiDate(arrivalDate);
    final String departureStr =
        BookingRemoteDataSource.formatApiDate(departureDate);
    final String cacheKey = _cacheDataSource.hotelsKey(
      destId: destination.destId,
      sortBy: 'none',
      categoryKey: 'all',
      arrivalDate: arrivalStr,
      departureDate: departureStr,
      pageNumber: 1,
    );

    DateTime? cachedAt;
    List<StayListing> items = const <StayListing>[];

    final JsonCacheEntry? cached = await _cacheDataSource.read(cacheKey);
    if (cached?.payload is Map<String, dynamic>) {
      items = _parseDetailPreviewHotels(
        cached!.payload as Map<String, dynamic>,
        destination: destination,
        requestedNights: requestedNights,
      );
      cachedAt = cached.savedAt;
    }

    // Fall back to the bundled fixture if an older device cache predates the
    // `detailPreviewHotels` subsection.
    if (items.isEmpty && _enableBundledCacheFallback) {
      final Map<String, dynamic>? bundled = await _cacheDataSource
          .readBundledFixture(ApiConfig.bundledSearchHotelsAsset);
      if (bundled != null) {
        items = _parseDetailPreviewHotels(
          bundled,
          destination: destination,
          requestedNights: requestedNights,
        );
      }
    }

    return ExploreFeedResult<StayListing>(
      items: items,
      isFromCache: true,
      cachedAt: cachedAt,
      totalCount: items.length,
      pageNumber: 1,
      hasMore: false,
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

  static List<StayListing> _parseDetailPreviewHotels(
    Map<String, dynamic> body, {
    required DestinationItem destination,
    required int requestedNights,
  }) {
    final Object? data = body['data'];
    if (data is! Map<String, dynamic>) return const <StayListing>[];
    final Object? hotels = data['detailPreviewHotels'];
    if (hotels is! List<dynamic>) return const <StayListing>[];

    final List<StayListing> listings = <StayListing>[];
    for (final Object? entry in hotels) {
      if (entry is! Map<String, dynamic>) continue;
      final Object? rawProperty = entry['property'];
      final Map<String, dynamic>? property =
          rawProperty is Map<String, dynamic> ? rawProperty : null;
      final String entryCountry =
          (property?['country'] as String?)?.trim() ?? '';
      final StayListing? parsed = HotelListingDto.fromApiJson(
        entry,
        fallbackCity: destination.cityName.isNotEmpty
            ? destination.cityName
            : destination.name,
        fallbackCountry:
            entryCountry.isNotEmpty ? entryCountry : destination.country,
        requestedNights: requestedNights,
        category: StayCategory.hotels,
      ).toDomainOrNull();
      if (parsed != null) {
        listings.add(parsed);
      }
    }
    return List<StayListing>.unmodifiable(listings);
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
