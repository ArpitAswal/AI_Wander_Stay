import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/network/api_exception.dart';
import 'package:wanderstay/core/services/location_service.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_search_models.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/explore/domain/repositories/explore_repository.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_search_bloc.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_search_event.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_search_state.dart';

class _MockExploreRepository extends Mock implements ExploreRepository {}

class _MockLocationService extends Mock implements LocationService {}

void main() {
  late _MockExploreRepository mockRepository;
  late _MockLocationService mockLocationService;
  late PreferencesService prefsService;

  const DestinationItem mumbai = DestinationItem(
    destId: '-2092174',
    searchType: 'city',
    name: 'Mumbai',
    cityName: 'Mumbai',
    country: 'India',
    countryCode: 'in',
    label: 'Mumbai, Maharashtra, India',
    hotelsCount: 840,
  );

  const DestinationItem goa = DestinationItem(
    destId: '-2096387',
    searchType: 'city',
    name: 'Goa',
    cityName: 'Goa',
    country: 'India',
    countryCode: 'in',
    label: 'Goa, India',
    hotelsCount: 540,
  );

  const StayListing stay1 = StayListing(
    id: '101',
    name: 'Sea Breeze Hotel',
    city: 'Mumbai',
    country: 'India',
    countryCode: 'in',
    coverPhotoUrl: '',
    photoUrls: <String>[],
    ratingOutOfFive: 4.5,
    rawReviewScore: 9.0,
    reviewScoreWord: 'Superb',
    reviewCount: 240,
    nightlyPrice: 120,
    totalPrice: 360,
    currencyCode: 'USD',
    nights: 3,
    propertyClass: 5,
    category: StayCategory.hotels,
  );

  const StayListing stay2 = StayListing(
    id: '102',
    name: 'Colaba Villa',
    city: 'Mumbai',
    country: 'India',
    countryCode: 'in',
    coverPhotoUrl: '',
    photoUrls: <String>[],
    ratingOutOfFive: 4.2,
    rawReviewScore: 8.4,
    reviewScoreWord: 'Very good',
    reviewCount: 90,
    nightlyPrice: 180,
    totalPrice: 540,
    currencyCode: 'USD',
    nights: 3,
    propertyClass: 4,
    category: StayCategory.villas,
  );

  const List<ExploreSortOption> sortOptions = <ExploreSortOption>[
    ExploreSortOption(id: 'price', title: 'Price (lowest first)'),
    ExploreSortOption(
        id: 'bayesian_review_score', title: 'Best reviewed first'),
  ];

  setUpAll(() {
    registerFallbackValue(mumbai);
    registerFallbackValue(DateTime(2026, 6, 10));
    registerFallbackValue(StayCategory.all);
    registerFallbackValue(const ExploreSearchFilters());
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    prefsService = await PreferencesService.init();
    mockRepository = _MockExploreRepository();
    mockLocationService = _MockLocationService();

    when(
      () => mockLocationService.resolveCityAndCountry(
        requestPermissionIfNeeded: any(named: 'requestPermissionIfNeeded'),
      ),
    ).thenAnswer(
      (_) async => const ResolvedLocation(
        city: 'Mumbai',
        country: 'India',
        isFromDevice: true,
        outcome: LocationPermissionOutcome.granted,
      ),
    );
    when(
      () => mockRepository.resolvePrimaryDestination(
        city: any(named: 'city'),
        country: any(named: 'country'),
        useCache: any(named: 'useCache'),
      ),
    ).thenAnswer((_) async => mumbai);
    when(
      () => mockRepository.getAvailableCategories(
        destination: any(named: 'destination'),
        arrivalDate: any(named: 'arrivalDate'),
        departureDate: any(named: 'departureDate'),
        useCache: any(named: 'useCache'),
      ),
    ).thenAnswer(
      (_) async => const ExploreFeedResult<ExploreFilterCategory>(
        items: <ExploreFilterCategory>[
          ExploreFilterCategory(category: StayCategory.all, apiCount: 0),
          ExploreFilterCategory(category: StayCategory.hotels, apiCount: 12),
        ],
        isFromCache: true,
      ),
    );
    when(
      () => mockRepository.getSortOptions(
        destination: any(named: 'destination'),
        arrivalDate: any(named: 'arrivalDate'),
        departureDate: any(named: 'departureDate'),
        useCache: any(named: 'useCache'),
      ),
    ).thenAnswer((_) async => sortOptions);
    when(
      () => mockRepository.getSearchFilters(
        destination: any(named: 'destination'),
        arrivalDate: any(named: 'arrivalDate'),
        departureDate: any(named: 'departureDate'),
        useCache: any(named: 'useCache'),
      ),
    ).thenAnswer((_) async => ExploreSearchFiltersMeta.empty);
    when(
      () => mockRepository.searchStays(
        destination: any(named: 'destination'),
        arrivalDate: any(named: 'arrivalDate'),
        departureDate: any(named: 'departureDate'),
        category: any(named: 'category'),
        sortById: any(named: 'sortById'),
        filters: any(named: 'filters'),
        pageNumber: 1,
        useCache: any(named: 'useCache'),
      ),
    ).thenAnswer(
      (_) async => const ExploreSearchResultPage(
        items: <StayListing>[stay1],
        totalCount: 2,
        pageNumber: 1,
        hasMore: true,
        isFromCache: true,
      ),
    );
    when(
      () => mockRepository.searchStays(
        destination: any(named: 'destination'),
        arrivalDate: any(named: 'arrivalDate'),
        departureDate: any(named: 'departureDate'),
        category: any(named: 'category'),
        sortById: any(named: 'sortById'),
        filters: any(named: 'filters'),
        pageNumber: 2,
        useCache: any(named: 'useCache'),
      ),
    ).thenAnswer(
      (_) async => const ExploreSearchResultPage(
        items: <StayListing>[stay2],
        totalCount: 2,
        pageNumber: 2,
        hasMore: false,
        isFromCache: true,
      ),
    );
    when(
      () => mockRepository.searchDestinations(
        query: any(named: 'query'),
        useCache: any(named: 'useCache'),
      ),
    ).thenAnswer(
      (_) async => const ExploreFeedResult<DestinationItem>(
        items: <DestinationItem>[goa],
        isFromCache: true,
      ),
    );
  });

  ExploreSearchBloc buildBloc({
    Duration debounce = const Duration(milliseconds: 25),
  }) {
    return ExploreSearchBloc(
      exploreRepository: mockRepository,
      locationService: mockLocationService,
      preferencesService: prefsService,
      now: () => DateTime(2026, 6, 10),
      debounceDuration: debounce,
    );
  }

  group('ExploreSearchBloc', () {
    blocTest<ExploreSearchBloc, ExploreSearchState>(
      'loads metadata and page 1 stays on start, keeping recent overlay hidden when empty',
      build: buildBloc,
      act: (ExploreSearchBloc bloc) => bloc.add(
        ExploreSearchStarted(
          ExploreSearchArgs(
            destination: mumbai,
            arrivalDate: DateTime(2026, 6, 11),
            departureDate: DateTime(2026, 6, 14),
          ),
        ),
      ),
      verify: (ExploreSearchBloc bloc) {
        expect(bloc.state.activeDestination, mumbai);
        expect(bloc.state.results, <StayListing>[stay1]);
        expect(bloc.state.totalCount, 2);
        expect(bloc.state.hasMore, isTrue);
        expect(bloc.state.sortOptions, sortOptions);
        expect(bloc.state.isSearchFocused, isTrue);
        expect(bloc.state.showSuggestionsOverlay, isFalse);
      },
    );

    blocTest<ExploreSearchBloc, ExploreSearchState>(
      'debounces rapid query typing without mutating results or replacing recent searches',
      build: () => buildBloc(debounce: const Duration(milliseconds: 40)),
      act: (ExploreSearchBloc bloc) async {
        bloc.add(
            const ExploreSearchStarted(ExploreSearchArgs(destination: mumbai)));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ExploreSearchQueryChanged('G'));
        bloc.add(const ExploreSearchQueryChanged('Go'));
        bloc.add(const ExploreSearchQueryChanged('Goa'));
        await Future<void>.delayed(const Duration(milliseconds: 80));
      },
      verify: (ExploreSearchBloc bloc) {
        expect(bloc.state.query, 'Goa');
        expect(bloc.state.activeDestination, mumbai);
        expect(bloc.state.results, <StayListing>[stay1]);
        verifyNever(
          () => mockRepository.searchDestinations(
            query: any(named: 'query'),
            useCache: any(named: 'useCache'),
          ),
        );
      },
    );

    blocTest<ExploreSearchBloc, ExploreSearchState>(
      'caps recent searches at 5 distinct items (dropping oldest on 6th) and preserves typed city on submit',
      build: buildBloc,
      act: (ExploreSearchBloc bloc) async {
        bloc.add(
            const ExploreSearchStarted(ExploreSearchArgs(destination: mumbai)));
        await Future<void>.delayed(Duration.zero);
        for (final String city in <String>[
          'Delhi',
          'Pune',
          'Kochi',
          'Udaipur',
          'Shimla',
          'Jaipur',
        ]) {
          bloc.add(ExploreSearchSubmitted(city));
          await Future<void>.delayed(Duration.zero);
        }
        expect(bloc.state.activeDestination?.name, 'Jaipur');
        expect(bloc.state.query, 'Jaipur');

        // Focus alone does not open overlay; typing opens it; clear closes it.
        bloc.add(const ExploreSearchFocusChanged(true));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.showSuggestionsOverlay, isFalse);

        bloc.add(const ExploreSearchQueryChanged('M'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
        expect(bloc.state.showSuggestionsOverlay, isTrue);

        bloc.add(const ExploreSearchCleared());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.query, isEmpty);
        expect(bloc.state.showSuggestionsOverlay, isFalse);
      },
      verify: (ExploreSearchBloc bloc) {
        expect(bloc.state.activeDestination?.name, 'Jaipur');
        expect(
          bloc.state.recentSearches.map((DestinationItem d) => d.name).toList(),
          <String>['Jaipur', 'Shimla', 'Udaipur', 'Kochi', 'Pune'],
        );
      },
    );

    blocTest<ExploreSearchBloc, ExploreSearchState>(
      'saves selected destination to recent searches and paginates page 2 cleanly',
      build: buildBloc,
      act: (ExploreSearchBloc bloc) async {
        bloc.add(
            const ExploreSearchStarted(ExploreSearchArgs(destination: mumbai)));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ExploreSearchDestinationSelected(goa));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ExploreSearchLoadMoreRequested());
        await Future<void>.delayed(Duration.zero);
        // Second call when !hasMore is ignored.
        bloc.add(const ExploreSearchLoadMoreRequested());
      },
      verify: (ExploreSearchBloc bloc) {
        expect(bloc.state.activeDestination, goa);
        expect(bloc.state.recentSearches, <DestinationItem>[goa]);
        expect(bloc.state.results, <StayListing>[stay1, stay2]);
        expect(bloc.state.hasMore, isFalse);
        expect(prefsService.recentSearches, isNotEmpty);
      },
    );

    blocTest<ExploreSearchBloc, ExploreSearchState>(
      'maps 429 RateLimitApiException to ExploreErrorKey.rateLimited',
      setUp: () {
        when(
          () => mockRepository.searchStays(
            destination: any(named: 'destination'),
            arrivalDate: any(named: 'arrivalDate'),
            departureDate: any(named: 'departureDate'),
            category: any(named: 'category'),
            sortById: any(named: 'sortById'),
            filters: any(named: 'filters'),
            pageNumber: 1,
            useCache: any(named: 'useCache'),
          ),
        ).thenThrow(
          const RateLimitApiException(
            'Too many API requests right now.',
            Duration(seconds: 45),
          ),
        );
      },
      build: buildBloc,
      act: (ExploreSearchBloc bloc) => bloc.add(
        const ExploreSearchStarted(ExploreSearchArgs(destination: mumbai)),
      ),
      verify: (ExploreSearchBloc bloc) {
        expect(bloc.state.status, ExploreSectionStatus.failure);
        expect(bloc.state.errorKey, ExploreErrorKey.rateLimited);
        expect(bloc.state.rateLimitRetryAfterSeconds, 45);
      },
    );

    blocTest<ExploreSearchBloc, ExploreSearchState>(
      'blocks infinite scroll after page 2+ 429 error and preserves Retry-After',
      setUp: () {
        when(
          () => mockRepository.searchStays(
            destination: mumbai,
            arrivalDate: any(named: 'arrivalDate'),
            departureDate: any(named: 'departureDate'),
            category: any(named: 'category'),
            sortById: any(named: 'sortById'),
            filters: any(named: 'filters'),
            pageNumber: 1,
            useCache: any(named: 'useCache'),
          ),
        ).thenAnswer(
          (_) async => const ExploreSearchResultPage(
            items: <StayListing>[stay1],
            totalCount: 20,
            pageNumber: 1,
            hasMore: true,
            isFromCache: false,
          ),
        );
        when(
          () => mockRepository.searchStays(
            destination: mumbai,
            arrivalDate: any(named: 'arrivalDate'),
            departureDate: any(named: 'departureDate'),
            category: any(named: 'category'),
            sortById: any(named: 'sortById'),
            filters: any(named: 'filters'),
            pageNumber: 2,
            useCache: any(named: 'useCache'),
          ),
        ).thenThrow(
          const RateLimitApiException(
            'Rate limited',
            Duration(seconds: 45),
          ),
        );
      },
      build: buildBloc,
      act: (ExploreSearchBloc bloc) async {
        bloc.add(
          const ExploreSearchStarted(ExploreSearchArgs(destination: mumbai)),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ExploreSearchLoadMoreRequested());
        await Future<void>.delayed(Duration.zero);
        // Subsequent scroll trigger while loadMoreErrorKey != null is ignored.
        bloc.add(const ExploreSearchLoadMoreRequested());
      },
      verify: (ExploreSearchBloc bloc) {
        expect(bloc.state.loadMoreErrorKey, ExploreErrorKey.rateLimited);
        expect(bloc.state.rateLimitRetryAfterSeconds, 45);
        verify(
          () => mockRepository.searchStays(
            destination: mumbai,
            arrivalDate: any(named: 'arrivalDate'),
            departureDate: any(named: 'departureDate'),
            category: any(named: 'category'),
            sortById: any(named: 'sortById'),
            filters: any(named: 'filters'),
            pageNumber: 2,
            useCache: any(named: 'useCache'),
          ),
        ).called(1);
      },
    );

    blocTest<ExploreSearchBloc, ExploreSearchState>(
      'sorts single-page results locally without calling searchStays',
      setUp: () {
        when(
          () => mockRepository.searchStays(
            destination: mumbai,
            arrivalDate: any(named: 'arrivalDate'),
            departureDate: any(named: 'departureDate'),
            category: any(named: 'category'),
            sortById: any(named: 'sortById'),
            filters: any(named: 'filters'),
            pageNumber: 1,
            useCache: any(named: 'useCache'),
          ),
        ).thenAnswer(
          (_) async => const ExploreSearchResultPage(
            items: <StayListing>[stay1, stay2],
            totalCount: 2,
            pageNumber: 1,
            hasMore: false,
            isFromCache: false,
          ),
        );
      },
      build: buildBloc,
      act: (ExploreSearchBloc bloc) async {
        const ExploreSortOption priceDescSort = ExploreSortOption(
          id: 'price_desc',
          title: 'Price (High to Low)',
        );
        bloc.add(
          const ExploreSearchStarted(ExploreSearchArgs(destination: mumbai)),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ExploreSearchSortChanged(priceDescSort));
      },
      verify: (ExploreSearchBloc bloc) {
        expect(bloc.state.selectedSort?.id, 'price_desc');
        expect(bloc.state.results.first.id, stay2.id);
        verify(
          () => mockRepository.searchStays(
            destination: mumbai,
            arrivalDate: any(named: 'arrivalDate'),
            departureDate: any(named: 'departureDate'),
            category: any(named: 'category'),
            sortById: any(named: 'sortById'),
            filters: any(named: 'filters'),
            pageNumber: 1,
            useCache: any(named: 'useCache'),
          ),
        ).called(1);
      },
    );

    blocTest<ExploreSearchBloc, ExploreSearchState>(
      'ExploreSearchSubmitted emits ExploreSectionStatus.loading immediately before repository calls resolve',
      setUp: () {
        when(
          () => mockRepository.searchDestinations(
            query: 'Goa',
            useCache: any(named: 'useCache'),
          ),
        ).thenAnswer(
          (_) async => const ExploreFeedResult<DestinationItem>(
            items: <DestinationItem>[goa],
            isFromCache: true,
          ),
        );
      },
      build: buildBloc,
      act: (ExploreSearchBloc bloc) async {
        final List<ExploreSectionStatus> statuses = <ExploreSectionStatus>[];
        final sub = bloc.stream.listen((ExploreSearchState s) {
          statuses.add(s.status);
        });
        bloc.add(
          const ExploreSearchStarted(ExploreSearchArgs(destination: mumbai)),
        );
        await Future<void>.delayed(Duration.zero);
        statuses.clear();
        bloc.add(const ExploreSearchSubmitted('Goa'));
        await Future<void>.delayed(Duration.zero);
        expect(statuses.first, ExploreSectionStatus.loading);
        expect(statuses.last, ExploreSectionStatus.loaded);
        await sub.cancel();
      },
      verify: (ExploreSearchBloc bloc) {
        expect(bloc.state.activeDestination?.name, 'Goa');
        expect(bloc.state.status, ExploreSectionStatus.loaded);
      },
    );
  });
}
