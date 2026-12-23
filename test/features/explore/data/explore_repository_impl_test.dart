import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/storage/json_cache_service.dart';
import 'package:wanderstay/features/explore/data/datasources/booking_remote_datasource.dart';
import 'package:wanderstay/features/explore/data/datasources/explore_cache_datasource.dart';
import 'package:wanderstay/features/explore/data/models/destination_dto.dart';
import 'package:wanderstay/features/explore/data/models/filter_category_mapper.dart';
import 'package:wanderstay/features/explore/data/models/hotel_listing_dto.dart';
import 'package:wanderstay/features/explore/data/repositories/explore_repository_impl.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_search_models.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';

class _MockBookingRemoteDataSource extends Mock
    implements BookingRemoteDataSource {}

void main() {
  late Directory tempDir;
  late JsonCacheService jsonCache;
  late ExploreCacheDataSource cacheDataSource;
  late _MockBookingRemoteDataSource mockRemote;
  late ExploreRepositoryImpl repository;

  late Map<String, dynamic> realSearchDestJson;
  late Map<String, dynamic> realGetFilterJson;
  late Map<String, dynamic> realGetSortByJson;
  late Map<String, dynamic> realSearchHotelsJson;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    realSearchDestJson = jsonDecode(
      File('rapidAPIJson/searchDestination.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    realGetFilterJson = jsonDecode(
      File('rapidAPIJson/getFilter.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    realGetSortByJson = jsonDecode(
      File('rapidAPIJson/getSortBy.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    realSearchHotelsJson = jsonDecode(
      File('rapidAPIJson/searchHotels.json').readAsStringSync(),
    ) as Map<String, dynamic>;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('explore_repo_test_');
    jsonCache = JsonCacheService(directoryProvider: () async => tempDir);
    cacheDataSource = ExploreCacheDataSource(jsonCache);
    mockRemote = _MockBookingRemoteDataSource();
    repository = ExploreRepositoryImpl(
      remoteDataSource: mockRemote,
      cacheDataSource: cacheDataSource,
      enableBundledCacheFallback: false,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('Real RapidAPI DTO & Filter Parsing', () {
    test(
        'DestinationDto parses searchDestination.json and prioritizes city + country match',
        () {
      final List<dynamic> rawList = realSearchDestJson['data'] as List<dynamic>;
      final List<DestinationDto> dtos = rawList
          .whereType<Map<String, dynamic>>()
          .map(DestinationDto.fromJson)
          .toList(growable: false);

      expect(dtos.length, 5);
      expect(dtos.first.cityName, 'Indianapolis');

      // Ensure substring matches in US don't win when Mumbai, India is present.
      final List<DestinationDto> withMumbai = <DestinationDto>[
        ...dtos,
        DestinationDto.fromJson(const <String, dynamic>{
          'dest_id': '-2092174',
          'search_type': 'city',
          'name': 'Mumbai',
          'city_name': 'Mumbai',
          'country': 'India',
          'cc1': 'in',
          'label': 'Mumbai, Maharashtra, India',
          'hotels': 923,
        }),
      ];
      final DestinationItem? picked = DestinationDto.pickBestMatch(
        withMumbai,
        city: 'Mumbai',
        country: 'India',
      );
      expect(picked?.destId, '-2092174');
      expect(picked?.country, 'India');
    });

    test(
        'FilterCategoryMapper extracts exact ht_id property types from getFilter.json',
        () {
      final List<ExploreFilterCategory> categories =
          FilterCategoryMapper.parsePropertyCategories(realGetFilterJson);

      expect(
        categories.map((ExploreFilterCategory c) => c.category),
        const <StayCategory>[
          StayCategory.all,
          StayCategory.hotels,
          StayCategory.villas,
          StayCategory.apartments,
          StayCategory.resorts,
          StayCategory.holidayHomes,
        ],
      );
      expect(
        categories
            .firstWhere(
                (ExploreFilterCategory c) => c.category == StayCategory.villas)
            .apiCount,
        greaterThan(0),
      );
    });

    test(
        'HotelListingDto parses searchHotels.json, normalizes 0-10 to 0-5 stars, derives nightly AED price, and skips incomplete rows',
        () {
      final List<dynamic> hotels = (realSearchHotelsJson['data']
          as Map<String, dynamic>)['hotels'] as List<dynamic>;
      final List<StayListing> parsed = hotels
          .whereType<Map<String, dynamic>>()
          .map(
            (Map<String, dynamic> item) => HotelListingDto.fromApiJson(
              item,
              fallbackCity: 'Indianapolis',
              fallbackCountry: 'United States',
              requestedNights: 3,
              category: StayCategory.hotels,
            ).toDomainOrNull(),
          )
          .whereType<StayListing>()
          .toList(growable: false);

      expect(parsed.length, hotels.length);
      // Hyatt Place Indianapolis Downtown has rawReviewScore 8.6 -> 4.3 out of 5.
      final StayListing hyatt = parsed[1];
      expect(hyatt.name, 'Hyatt Place Indianapolis Downtown');
      expect(hyatt.rawReviewScore, 8.6);
      expect(hyatt.ratingOutOfFive, 4.3);
      expect(hyatt.currencyCode, 'AED');
      expect(hyatt.nights, 3);
      expect(hyatt.nightlyPrice, closeTo(1943.017 / 3, 0.01));

      // Missing photoUrls -> skipped cleanly rather than crashing.
      final StayListing? invalid = HotelListingDto.fromApiJson(
        const <String, dynamic>{
          'hotel_id': 999,
          'property': <String, dynamic>{'name': 'No Photo Stay'},
        },
        fallbackCity: 'Mumbai',
        fallbackCountry: 'India',
        requestedNights: 2,
      ).toDomainOrNull();
      expect(invalid, isNull);
    });
  });

  group('ExploreRepositoryImpl JSON caching & useCache flag', () {
    const DestinationItem mumbai = DestinationItem(
      destId: '-2092174',
      searchType: 'city',
      name: 'Mumbai',
      cityName: 'Mumbai',
      country: 'India',
      countryCode: 'in',
      label: 'Mumbai, Maharashtra, India',
    );
    final DateTime arrival = DateTime(2026, 12, 12);
    final DateTime departure = DateTime(2026, 12, 15);

    test(
        'fetches from API on first call, serves JSON cache when useCache=true, and bypasses cache when useCache=false',
        () async {
      when(
        () => mockRemote.searchHotels(
          destId: '-2092174',
          searchType: 'city',
          arrivalDate: arrival,
          departureDate: departure,
          sortBy: any(named: 'sortBy'),
          categoriesFilter: any(named: 'categoriesFilter'),
        ),
      ).thenAnswer((_) async => realSearchHotelsJson);

      // 1. Cold cache -> calls remote API once and caches JSON file.
      final ExploreFeedResult<StayListing> first =
          await repository.getFeaturedStays(
        destination: mumbai,
        arrivalDate: arrival,
        departureDate: departure,
        useCache: true,
      );
      expect(first.isFromCache, isFalse);
      expect(first.items, isNotEmpty);

      // 2. Subsequent load with useCache=true -> hits local JSON cache (0 API calls).
      final ExploreFeedResult<StayListing> second =
          await repository.getFeaturedStays(
        destination: mumbai,
        arrivalDate: arrival,
        departureDate: departure,
        useCache: true,
      );
      expect(second.isFromCache, isTrue);
      expect(second.items.length, first.items.length);

      verify(
        () => mockRemote.searchHotels(
          destId: '-2092174',
          searchType: 'city',
          arrivalDate: arrival,
          departureDate: departure,
          sortBy: any(named: 'sortBy'),
          categoriesFilter: any(named: 'categoriesFilter'),
        ),
      ).called(1);

      // 3. Explicit pull-to-refresh (useCache=false) -> forces fresh remote call.
      final ExploreFeedResult<StayListing> refreshed =
          await repository.getFeaturedStays(
        destination: mumbai,
        arrivalDate: arrival,
        departureDate: departure,
        useCache: false,
      );
      expect(refreshed.isFromCache, isFalse);
      verify(
        () => mockRemote.searchHotels(
          destId: '-2092174',
          searchType: 'city',
          arrivalDate: arrival,
          departureDate: departure,
          sortBy: any(named: 'sortBy'),
          categoriesFilter: any(named: 'categoriesFilter'),
        ),
      ).called(1);
    });

    test('parses getSortBy.json and getFilter.json search metadata cleanly',
        () {
      final List<ExploreSortOption> sortOptions =
          FilterCategoryMapper.parseSortOptions(realGetSortByJson);
      expect(sortOptions.length, 5);
      expect(sortOptions.first.id, 'popularity');
      expect(sortOptions[1].title, 'Rating (High to Low)');
      expect(sortOptions.last.id, 'price_desc');

      final ExploreSearchFiltersMeta meta =
          FilterCategoryMapper.parseSearchFilters(realGetFilterJson);
      expect(meta.minPrice, 1000);
      expect(meta.maxPrice, 100000);
      expect(meta.currencyCode, 'INR');
    });

    test(
        'searchStays paginates 10 items per page and sorts/filters locally when useCache=true',
        () async {
      // Seed cache for Mumbai first via live call.
      when(
        () => mockRemote.searchHotels(
          destId: '-2092174',
          searchType: 'city',
          arrivalDate: arrival,
          departureDate: departure,
          sortBy: any(named: 'sortBy'),
          categoriesFilter: any(named: 'categoriesFilter'),
        ),
      ).thenAnswer((_) async => realSearchHotelsJson);
      await repository.getCategoryStays(
        destination: mumbai,
        arrivalDate: arrival,
        departureDate: departure,
        category: StayCategory.all,
        useCache: true,
      );

      final ExploreSearchResultPage page1 = await repository.searchStays(
        destination: mumbai,
        arrivalDate: arrival,
        departureDate: departure,
        sortById: 'price',
        pageNumber: 1,
        useCache: true,
      );
      expect(page1.items.length, 10);
      expect(page1.hasMore, isTrue);
      expect(
        page1.items.first.nightlyPrice <= page1.items.last.nightlyPrice,
        isTrue,
      );

      final ExploreSearchResultPage page2 = await repository.searchStays(
        destination: mumbai,
        arrivalDate: arrival,
        departureDate: departure,
        sortById: 'price',
        pageNumber: 2,
        useCache: true,
      );
      expect(page2.items, isNotEmpty);
      expect(page1.items.length + page2.items.length, page1.totalCount);
    });

    test('searchDestinations filters out airport entries on live API response',
        () async {
      when(
        () => mockRemote.searchDestination(query: 'India'),
      ).thenAnswer((_) async => realSearchDestJson);

      final ExploreFeedResult<DestinationItem> result =
          await repository.searchDestinations(query: 'India', useCache: false);
      expect(result.items, isNotEmpty);
      expect(
        result.items.every((DestinationItem d) => d.searchType != 'airport'),
        isTrue,
      );
    });

    test(
        'searchStays caches by sortBy so returning to a prior sort costs zero API calls',
        () async {
      when(
        () => mockRemote.searchHotels(
          destId: '-2092174',
          searchType: 'city',
          arrivalDate: arrival,
          departureDate: departure,
          sortBy: any(named: 'sortBy'),
          categoriesFilter: any(named: 'categoriesFilter'),
          priceMin: any(named: 'priceMin'),
          priceMax: any(named: 'priceMax'),
          pageNumber: any(named: 'pageNumber'),
          adults: any(named: 'adults'),
          roomQty: any(named: 'roomQty'),
        ),
      ).thenAnswer((_) async => realSearchHotelsJson);

      await repository.searchStays(
        destination: mumbai,
        arrivalDate: arrival,
        departureDate: departure,
        sortById: 'popularity',
        pageNumber: 1,
        useCache: false,
      );
      await repository.searchStays(
        destination: mumbai,
        arrivalDate: arrival,
        departureDate: departure,
        sortById: 'price',
        pageNumber: 1,
        useCache: false,
      );
      // Returning to 'popularity' hits the sort-keyed cache without calling remote.
      final ExploreSearchResultPage cachedReturn = await repository.searchStays(
        destination: mumbai,
        arrivalDate: arrival,
        departureDate: departure,
        sortById: 'popularity',
        pageNumber: 1,
        useCache: false,
      );
      expect(cachedReturn.isFromCache, isTrue);

      verify(
        () => mockRemote.searchHotels(
          destId: '-2092174',
          searchType: 'city',
          arrivalDate: arrival,
          departureDate: departure,
          sortBy: 'popularity',
          categoriesFilter: any(named: 'categoriesFilter'),
          priceMin: any(named: 'priceMin'),
          priceMax: any(named: 'priceMax'),
          pageNumber: 1,
          adults: 1,
          roomQty: 1,
        ),
      ).called(1);
    });

    test(
        'getFeaturedStays exposes totalCount/hasMore on live response and skips missing cached page 2',
        () async {
      when(
        () => mockRemote.searchHotels(
          destId: '-2092174',
          searchType: 'city',
          arrivalDate: arrival,
          departureDate: departure,
          sortBy: 'popularity',
          categoriesFilter: any(named: 'categoriesFilter'),
          pageNumber: any(named: 'pageNumber'),
        ),
      ).thenAnswer((_) async => realSearchHotelsJson);

      final ExploreFeedResult<StayListing> page1 =
          await repository.getFeaturedStays(
        destination: mumbai,
        arrivalDate: arrival,
        departureDate: departure,
        pageNumber: 1,
        useCache: false,
      );
      expect(page1.totalCount, 149);
      expect(page1.pageNumber, 1);
      expect(page1.hasMore, isTrue);

      final ExploreFeedResult<StayListing> emptyCachedPage2 =
          await repository.getFeaturedStays(
        destination: mumbai,
        arrivalDate: arrival,
        departureDate: departure,
        pageNumber: 2,
        useCache: true,
      );
      expect(emptyCachedPage2.items, isEmpty);
      expect(emptyCachedPage2.hasMore, isFalse);
      verify(
        () => mockRemote.searchHotels(
          destId: '-2092174',
          searchType: 'city',
          arrivalDate: arrival,
          departureDate: departure,
          sortBy: 'popularity',
          categoriesFilter: any(named: 'categoriesFilter'),
          pageNumber: any(named: 'pageNumber'),
        ),
      ).called(1);
    });
  });

  group('ExploreRepositoryImpl.getDetailPreviewStays', () {
    final DateTime arrival = DateTime(2026, 12, 20);
    final DateTime departure = DateTime(2026, 12, 23);

    test(
        'getDetailPreviewStays reads data.detailPreviewHotels in cache mode and returns empty when useCache is false',
        () async {
      const DestinationItem indianapolis = DestinationItem(
        destId: '20038354',
        searchType: 'city',
        name: 'Indianapolis',
        cityName: 'Indianapolis',
        country: 'United States',
        countryCode: 'us',
        label: 'Indianapolis, United States',
      );
      final ExploreRepositoryImpl bundledRepo = ExploreRepositoryImpl(
        remoteDataSource: mockRemote,
        cacheDataSource: cacheDataSource,
        enableBundledCacheFallback: true,
      );

      final ExploreFeedResult<StayListing> preview =
          await bundledRepo.getDetailPreviewStays(
        destination: indianapolis,
        arrivalDate: arrival,
        departureDate: departure,
        useCache: true,
      );
      expect(preview.isFromCache, isTrue);
      expect(preview.items.length, 1);
      expect(preview.items.single.id, '191605');
      expect(preview.items.single.name, 'Novotel Mumbai Juhu Beach');
      expect(preview.items.single.city, 'Mumbai');
      expect(preview.items.single.country, 'India');
      expect(preview.items.single.currencyCode, 'INR');

      // Live mode hides dev-only subsection with zero remote calls.
      final ExploreFeedResult<StayListing> livePreview =
          await bundledRepo.getDetailPreviewStays(
        destination: indianapolis,
        arrivalDate: arrival,
        departureDate: departure,
        useCache: false,
      );
      expect(livePreview.items, isEmpty);
      expect(livePreview.isFromCache, isFalse);
    });
  });
}
