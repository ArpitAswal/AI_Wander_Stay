import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/network/api_exception.dart';
import 'package:wanderstay/core/services/location_service.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/explore/domain/repositories/explore_repository.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_bloc.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_event.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_state.dart';

class _MockExploreRepository extends Mock implements ExploreRepository {}

class _MockLocationService extends Mock implements LocationService {}

void main() {
  late _MockExploreRepository mockRepository;
  late _MockLocationService mockLocationService;

  final DateTime fixedNow = DateTime(2026, 6, 10, 9, 30);

  const DestinationItem mumbai = DestinationItem(
    destId: '-2092174',
    searchType: 'city',
    name: 'Mumbai',
    cityName: 'Mumbai',
    country: 'India',
    countryCode: 'in',
    label: 'Mumbai, India',
  );

  const DestinationItem dubai = DestinationItem(
    destId: '-782831',
    searchType: 'city',
    name: 'Dubai',
    cityName: 'Dubai',
    country: 'United Arab Emirates',
    countryCode: 'ae',
    label: 'Dubai, United Arab Emirates',
  );

  const StayListing sampleStay = StayListing(
    id: '101',
    name: 'Seaside Retreat',
    city: 'Mumbai',
    country: 'India',
    countryCode: 'in',
    coverPhotoUrl: 'https://example.com/photo.jpg',
    photoUrls: <String>['https://example.com/photo.jpg'],
    ratingOutOfFive: 4.4,
    rawReviewScore: 8.8,
    reviewScoreWord: 'Fabulous',
    reviewCount: 240,
    nightlyPrice: 120,
    totalPrice: 360,
    currencyCode: 'USD',
    nights: 3,
    propertyClass: 4,
    category: StayCategory.hotels,
  );

  const List<ExploreFilterCategory> apiCategories = <ExploreFilterCategory>[
    ExploreFilterCategory(category: StayCategory.all, apiCount: 0),
    ExploreFilterCategory(category: StayCategory.hotels, apiCount: 15),
    ExploreFilterCategory(category: StayCategory.villas, apiCount: 8),
    ExploreFilterCategory(category: StayCategory.apartments, apiCount: 12),
  ];

  setUpAll(() {
    registerFallbackValue(mumbai);
    registerFallbackValue(StayCategory.all);
    registerFallbackValue(DateTime(2026));
  });

  setUp(() {
    mockRepository = _MockExploreRepository();
    mockLocationService = _MockLocationService();

    when(
      () => mockLocationService.ensureLocationAccess(
        requestPermissionIfNeeded: any(named: 'requestPermissionIfNeeded'),
      ),
    ).thenAnswer((_) async => LocationPermissionOutcome.granted);
    when(() => mockLocationService.fetchDeviceCityAndCountry()).thenAnswer(
      (_) async => const ResolvedLocation(
        city: 'Mumbai',
        country: 'India',
        isFromDevice: true,
        outcome: LocationPermissionOutcome.granted,
      ),
    );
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
    when(() => mockLocationService.openLocationSettings())
        .thenAnswer((_) async => true);
    when(() => mockLocationService.openAppPermissionSettings())
        .thenAnswer((_) async => true);

    when(
      () => mockRepository.resolvePrimaryDestination(
        city: any(named: 'city'),
        country: any(named: 'country'),
        useCache: any(named: 'useCache'),
      ),
    ).thenAnswer((_) async => mumbai);

    when(
      () => mockRepository.getPopularDestinations(
        country: any(named: 'country'),
        countryCode: any(named: 'countryCode'),
        useCache: any(named: 'useCache'),
      ),
    ).thenAnswer(
      (_) async => const ExploreFeedResult<DestinationItem>(
        items: <DestinationItem>[mumbai, dubai],
        isFromCache: true,
      ),
    );

    when(
      () => mockRepository.getAvailableCategories(
        destination: any(named: 'destination'),
        arrivalDate: any(named: 'arrivalDate'),
        departureDate: any(named: 'departureDate'),
        useCache: any(named: 'useCache'),
      ),
    ).thenAnswer(
      (_) async => const ExploreFeedResult<ExploreFilterCategory>(
        items: apiCategories,
        isFromCache: true,
      ),
    );

    when(
      () => mockRepository.getFeaturedStays(
        destination: any(named: 'destination'),
        arrivalDate: any(named: 'arrivalDate'),
        departureDate: any(named: 'departureDate'),
        category: any(named: 'category'),
        useCache: any(named: 'useCache'),
      ),
    ).thenAnswer(
      (_) async => const ExploreFeedResult<StayListing>(
        items: <StayListing>[sampleStay],
        isFromCache: true,
      ),
    );

    when(
      () => mockRepository.getTopRatedStays(
        destination: any(named: 'destination'),
        arrivalDate: any(named: 'arrivalDate'),
        departureDate: any(named: 'departureDate'),
        category: any(named: 'category'),
        useCache: any(named: 'useCache'),
      ),
    ).thenAnswer(
      (_) async => const ExploreFeedResult<StayListing>(
        items: <StayListing>[sampleStay],
        isFromCache: false,
      ),
    );

    when(
      () => mockRepository.getCategoryStays(
        destination: any(named: 'destination'),
        arrivalDate: any(named: 'arrivalDate'),
        departureDate: any(named: 'departureDate'),
        category: any(named: 'category'),
        useCache: any(named: 'useCache'),
      ),
    ).thenAnswer(
      (_) async => const ExploreFeedResult<StayListing>(
        items: <StayListing>[sampleStay],
        isFromCache: false,
      ),
    );

    when(
      () => mockRepository.getDetailPreviewStays(
        destination: any(named: 'destination'),
        arrivalDate: any(named: 'arrivalDate'),
        departureDate: any(named: 'departureDate'),
        useCache: any(named: 'useCache'),
      ),
    ).thenAnswer(
      (_) async => const ExploreFeedResult<StayListing>(
        items: <StayListing>[],
        isFromCache: true,
      ),
    );
  });

  ExploreBloc buildBloc() {
    return ExploreBloc(
      exploreRepository: mockRepository,
      locationService: mockLocationService,
      now: () => fixedNow,
    );
  }

  group('ExploreBloc', () {
    test('initial state computes default 3-night window from injected clock',
        () {
      final ExploreBloc bloc = buildBloc();
      expect(bloc.state.arrivalDate, DateTime(2026, 6, 11));
      expect(bloc.state.departureDate, DateTime(2026, 6, 14));
      expect(bloc.state.nights, 3);
      expect(bloc.state.selectedCategory, StayCategory.all);
      return bloc.close();
    });

    blocTest<ExploreBloc, ExploreState>(
      'ExploreStarted resolves location, loads all sections with useCache=true, and exposes cache flag',
      build: buildBloc,
      act: (ExploreBloc bloc) => bloc.add(const ExploreStarted()),
      verify: (ExploreBloc bloc) {
        expect(bloc.state.resolvedLocation?.city, 'Mumbai');
        expect(bloc.state.activeDestination, mumbai);
        expect(bloc.state.destinations.status, ExploreSectionStatus.loaded);
        expect(bloc.state.featured.status, ExploreSectionStatus.loaded);
        expect(bloc.state.topRated.status, ExploreSectionStatus.loaded);
        expect(bloc.state.categoryStays.status, ExploreSectionStatus.loaded);
        expect(bloc.state.categories, apiCategories);
        expect(bloc.state.isAnyFromCache, isTrue);

        verify(
          () => mockRepository.getCategoryStays(
            destination: mumbai,
            arrivalDate: DateTime(2026, 6, 11),
            departureDate: DateTime(2026, 6, 14),
            category: StayCategory.all,
            useCache: true,
          ),
        ).called(1);
        verifyNever(
          () => mockRepository.getFeaturedStays(
            destination: any(named: 'destination'),
            arrivalDate: any(named: 'arrivalDate'),
            departureDate: any(named: 'departureDate'),
            category: any(named: 'category'),
            useCache: any(named: 'useCache'),
          ),
        );
        verifyNever(
          () => mockRepository.getTopRatedStays(
            destination: any(named: 'destination'),
            arrivalDate: any(named: 'arrivalDate'),
            departureDate: any(named: 'departureDate'),
            category: any(named: 'category'),
            useCache: any(named: 'useCache'),
          ),
        );
      },
    );

    blocTest<ExploreBloc, ExploreState>(
      'gracefully falls back to India/Mumbai when OS location permission is denied',
      setUp: () {
        when(
          () => mockLocationService.resolveCityAndCountry(
            requestPermissionIfNeeded: any(named: 'requestPermissionIfNeeded'),
          ),
        ).thenAnswer(
          (_) async => ResolvedLocation.defaultFallback(
              LocationPermissionOutcome.denied),
        );
      },
      build: buildBloc,
      act: (ExploreBloc bloc) => bloc.add(const ExploreStarted()),
      verify: (ExploreBloc bloc) {
        expect(
          bloc.state.resolvedLocation?.outcome,
          LocationPermissionOutcome.denied,
        );
        expect(bloc.state.resolvedLocation?.isFromDevice, isFalse);
        expect(bloc.state.featured.status, ExploreSectionStatus.loaded);
      },
    );

    blocTest<ExploreBloc, ExploreState>(
      'isolates stay section failure and retries with useCache=false',
      setUp: () {
        int staysAttempt = 0;
        when(
          () => mockRepository.getCategoryStays(
            destination: any(named: 'destination'),
            arrivalDate: any(named: 'arrivalDate'),
            departureDate: any(named: 'departureDate'),
            category: any(named: 'category'),
            useCache: any(named: 'useCache'),
          ),
        ).thenAnswer((_) async {
          staysAttempt++;
          if (staysAttempt == 1) {
            throw const RateLimitApiException();
          }
          return const ExploreFeedResult<StayListing>(
            items: <StayListing>[sampleStay],
            isFromCache: false,
          );
        });
      },
      build: buildBloc,
      act: (ExploreBloc bloc) async {
        bloc.add(const ExploreStarted());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.destinations.status, ExploreSectionStatus.loaded);
        expect(bloc.state.featured.status, ExploreSectionStatus.failure);
        expect(bloc.state.topRated.status, ExploreSectionStatus.failure);
        expect(bloc.state.categoryStays.status, ExploreSectionStatus.failure);
        expect(bloc.state.topRated.errorKey, ExploreErrorKey.rateLimited);

        bloc.add(const ExploreSectionRetried(ExploreSectionKind.topRated));
      },
      verify: (ExploreBloc bloc) {
        expect(bloc.state.featured.status, ExploreSectionStatus.loaded);
        expect(bloc.state.topRated.status, ExploreSectionStatus.loaded);
        expect(bloc.state.categoryStays.status, ExploreSectionStatus.loaded);
        expect(bloc.state.topRated.errorKey, isNull);
        verify(
          () => mockRepository.getCategoryStays(
            destination: mumbai,
            arrivalDate: DateTime(2026, 6, 11),
            departureDate: DateTime(2026, 6, 14),
            category: StayCategory.all,
            useCache: AppConstants.useExploreCache,
          ),
        ).called(2);
      },
    );

    blocTest<ExploreBloc, ExploreState>(
      'ExploreRefreshRequested bypasses JSON cache across all sections',
      build: buildBloc,
      act: (ExploreBloc bloc) async {
        bloc.add(const ExploreStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ExploreRefreshRequested());
      },
      verify: (ExploreBloc bloc) {
        expect(bloc.state.isRefreshing, isFalse);
        verify(
          () => mockRepository.getPopularDestinations(
            country: any(named: 'country'),
            countryCode: any(named: 'countryCode'),
            useCache: AppConstants.useExploreCache,
          ),
        ).called(2);
        verify(
          () => mockRepository.getCategoryStays(
            destination: mumbai,
            arrivalDate: DateTime(2026, 6, 11),
            departureDate: DateTime(2026, 6, 14),
            category: StayCategory.all,
            useCache: AppConstants.useExploreCache,
          ),
        ).called(2);
      },
    );

    blocTest<ExploreBloc, ExploreState>(
      'ExploreCategorySelected filters all 3 stay sections locally from baseStayPool with zero extra API calls',
      setUp: () {
        const StayListing hotelLowScore = StayListing(
          id: '201',
          name: 'Budget Motor Inn',
          city: 'Mumbai',
          country: 'India',
          countryCode: 'in',
          coverPhotoUrl: 'https://example.com/1.jpg',
          photoUrls: <String>['https://example.com/1.jpg'],
          ratingOutOfFive: 3.0,
          rawReviewScore: 6.0,
          reviewScoreWord: 'Fair',
          reviewCount: 1500,
          nightlyPrice: 40,
          totalPrice: 120,
          currencyCode: 'USD',
          nights: 3,
          propertyClass: 2,
          category: StayCategory.hotels,
        );
        const StayListing suiteHighScore = StayListing(
          id: '202',
          name: 'Marine Drive Suites',
          city: 'Mumbai',
          country: 'India',
          countryCode: 'in',
          coverPhotoUrl: 'https://example.com/2.jpg',
          photoUrls: <String>['https://example.com/2.jpg'],
          ratingOutOfFive: 4.6,
          rawReviewScore: 9.2,
          reviewScoreWord: 'Superb',
          reviewCount: 300,
          nightlyPrice: 180,
          totalPrice: 540,
          currencyCode: 'USD',
          nights: 3,
          propertyClass: 4,
          category: StayCategory.apartments,
        );
        when(
          () => mockRepository.getCategoryStays(
            destination: any(named: 'destination'),
            arrivalDate: any(named: 'arrivalDate'),
            departureDate: any(named: 'departureDate'),
            category: StayCategory.all,
            useCache: any(named: 'useCache'),
          ),
        ).thenAnswer(
          (_) async => const ExploreFeedResult<StayListing>(
            items: <StayListing>[hotelLowScore, sampleStay, suiteHighScore],
            isFromCache: true,
          ),
        );
      },
      build: buildBloc,
      act: (ExploreBloc bloc) async {
        bloc.add(const ExploreStarted());
        await Future<void>.delayed(Duration.zero);
        // On All: Featured filters >=7.5 (excludes 6.0 motel), TopRated filters
        // >=8.0, and CategoryStays sorts cheapest first ($40 first).
        expect(bloc.state.featured.items.map((StayListing s) => s.id),
            <String>['202', '101']);
        expect(bloc.state.topRated.items.map((StayListing s) => s.id),
            <String>['202', '101']);
        expect(bloc.state.categoryStays.items.map((StayListing s) => s.id),
            <String>['201', '101', '202']);

        // Selecting Apartments filters all 3 sections locally with 0 API calls.
        bloc.add(const ExploreCategorySelected(StayCategory.apartments));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ExploreCategorySelected(StayCategory.apartments));
      },
      verify: (ExploreBloc bloc) {
        expect(bloc.state.selectedCategory, StayCategory.apartments);
        expect(bloc.state.featured.items.map((StayListing s) => s.id),
            <String>['202']);
        expect(bloc.state.topRated.items.map((StayListing s) => s.id),
            <String>['202']);
        expect(bloc.state.categoryStays.items.map((StayListing s) => s.id),
            <String>['202']);
        verify(
          () => mockRepository.getCategoryStays(
            destination: mumbai,
            arrivalDate: DateTime(2026, 6, 11),
            departureDate: DateTime(2026, 6, 14),
            category: StayCategory.all,
            useCache: true,
          ),
        ).called(1);
        verifyNever(
          () => mockRepository.getCategoryStays(
            destination: any(named: 'destination'),
            arrivalDate: any(named: 'arrivalDate'),
            departureDate: any(named: 'departureDate'),
            category: StayCategory.apartments,
            useCache: any(named: 'useCache'),
          ),
        );
      },
    );

    blocTest<ExploreBloc, ExploreState>(
      'ExploreStarted never opens OS settings on serviceDisabled/deniedForever and loads default city Mumbai',
      setUp: () {
        when(
          () => mockLocationService.resolveCityAndCountry(
            requestPermissionIfNeeded: any(named: 'requestPermissionIfNeeded'),
          ),
        ).thenAnswer(
          (_) async => ResolvedLocation.defaultFallback(
            LocationPermissionOutcome.serviceDisabled,
          ),
        );
      },
      build: buildBloc,
      act: (ExploreBloc bloc) => bloc.add(const ExploreStarted()),
      verify: (ExploreBloc bloc) {
        verifyNever(() => mockLocationService.openLocationSettings());
        verifyNever(() => mockLocationService.openAppPermissionSettings());
        expect(bloc.state.activeDestination?.name, 'Mumbai');
        expect(bloc.state.featured.status, ExploreSectionStatus.loaded);
        expect(bloc.state.isLocationOverlay, isFalse);
      },
    );

    blocTest<ExploreBloc, ExploreState>(
      'ExploreLocationPermissionRequested shows isLocationOverlay ONLY when access is granted and fetches GPS',
      setUp: () {
        when(
          () => mockLocationService.resolveCityAndCountry(
            requestPermissionIfNeeded: any(named: 'requestPermissionIfNeeded'),
          ),
        ).thenAnswer(
          (_) async => ResolvedLocation.defaultFallback(
            LocationPermissionOutcome.denied,
          ),
        );
        when(
          () => mockLocationService.ensureLocationAccess(
            requestPermissionIfNeeded: any(named: 'requestPermissionIfNeeded'),
          ),
        ).thenAnswer((_) async => LocationPermissionOutcome.granted);
        when(() => mockLocationService.fetchDeviceCityAndCountry()).thenAnswer(
          (_) async => const ResolvedLocation(
            city: 'Mumbai',
            country: 'India',
            isFromDevice: true,
            outcome: LocationPermissionOutcome.granted,
          ),
        );
      },
      build: buildBloc,
      act: (ExploreBloc bloc) async {
        final List<bool> overlayHistory = <bool>[];
        final sub = bloc.stream.listen((ExploreState s) {
          overlayHistory.add(s.isLocationOverlay);
        });
        bloc.add(const ExploreStarted());
        await Future<void>.delayed(Duration.zero);
        overlayHistory.clear();
        bloc.add(const ExploreLocationPermissionRequested());
        await Future<void>.delayed(Duration.zero);
        expect(overlayHistory, contains(true));
        expect(overlayHistory.last, isFalse);
        await sub.cancel();
      },
      verify: (ExploreBloc bloc) {
        expect(bloc.state.isLocationOverlay, isFalse);
        expect(bloc.state.isResolvingLocation, isFalse);
        expect(bloc.state.resolvedLocation?.isFromDevice, isTrue);
      },
    );

    blocTest<ExploreBloc, ExploreState>(
      'ExploreLocationPermissionRequested never shows isLocationOverlay when permission is denied or GPS is off',
      setUp: () {
        when(
          () => mockLocationService.resolveCityAndCountry(
            requestPermissionIfNeeded: any(named: 'requestPermissionIfNeeded'),
          ),
        ).thenAnswer(
          (_) async => ResolvedLocation.defaultFallback(
            LocationPermissionOutcome.denied,
          ),
        );
        when(
          () => mockLocationService.ensureLocationAccess(
            requestPermissionIfNeeded: any(named: 'requestPermissionIfNeeded'),
          ),
        ).thenAnswer((_) async => LocationPermissionOutcome.denied);
      },
      build: buildBloc,
      act: (ExploreBloc bloc) async {
        final List<bool> overlayHistory = <bool>[];
        final sub = bloc.stream.listen((ExploreState s) {
          overlayHistory.add(s.isLocationOverlay);
        });
        bloc.add(const ExploreStarted());
        await Future<void>.delayed(Duration.zero);
        overlayHistory.clear();
        bloc.add(const ExploreLocationPermissionRequested());
        await Future<void>.delayed(Duration.zero);
        expect(overlayHistory, everyElement(isFalse));
        await sub.cancel();
      },
      verify: (ExploreBloc bloc) {
        verifyNever(() => mockLocationService.fetchDeviceCityAndCountry());
        expect(
            bloc.state.locationPromptOutcome, LocationPermissionOutcome.denied);
        expect(bloc.state.activeDestination?.name, 'Mumbai');
      },
    );

    blocTest<ExploreBloc, ExploreState>(
      'ExploreDatesChanged updates date window (clamping same-day checkout) and reloads stays',
      build: buildBloc,
      act: (ExploreBloc bloc) async {
        bloc.add(const ExploreStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          ExploreDatesChanged(
            arrivalDate: DateTime(2026, 7, 1, 14),
            departureDate: DateTime(2026, 7, 1, 10),
          ),
        );
      },
      verify: (ExploreBloc bloc) {
        expect(bloc.state.arrivalDate, DateTime(2026, 7, 1));
        expect(bloc.state.departureDate, DateTime(2026, 7, 2));
        expect(bloc.state.nights, 1);
        verify(
          () => mockRepository.getCategoryStays(
            destination: mumbai,
            arrivalDate: DateTime(2026, 7, 1),
            departureDate: DateTime(2026, 7, 2),
            category: StayCategory.all,
            useCache: true,
          ),
        ).called(1);
      },
    );

    blocTest<ExploreBloc, ExploreState>(
      'ExploreDestinationChanged updates activeDestination and reloads stays cleanly',
      build: buildBloc,
      act: (ExploreBloc bloc) async {
        bloc.add(const ExploreStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ExploreDestinationChanged(dubai));
      },
      verify: (ExploreBloc bloc) {
        expect(bloc.state.activeDestination, dubai);
        verify(
          () => mockRepository.getCategoryStays(
            destination: dubai,
            arrivalDate: DateTime(2026, 6, 11),
            departureDate: DateTime(2026, 6, 14),
            category: StayCategory.all,
            useCache: true,
          ),
        ).called(1);
      },
    );

    blocTest<ExploreBloc, ExploreState>(
      'ExploreLocationPermissionRequested skips API when device city matches active Mumbai',
      setUp: () {
        when(
          () => mockLocationService.resolveCityAndCountry(
            requestPermissionIfNeeded: any(named: 'requestPermissionIfNeeded'),
          ),
        ).thenAnswer(
          (_) async => ResolvedLocation.defaultFallback(
            LocationPermissionOutcome.denied,
          ),
        );
        when(
          () => mockLocationService.ensureLocationAccess(
            requestPermissionIfNeeded: any(named: 'requestPermissionIfNeeded'),
          ),
        ).thenAnswer((_) async => LocationPermissionOutcome.granted);
        when(() => mockLocationService.fetchDeviceCityAndCountry()).thenAnswer(
          (_) async => const ResolvedLocation(
            city: 'Mumbai',
            country: 'India',
            isFromDevice: true,
            outcome: LocationPermissionOutcome.granted,
          ),
        );
      },
      build: buildBloc,
      act: (ExploreBloc bloc) async {
        bloc.add(const ExploreStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ExploreLocationPermissionRequested());
      },
      verify: (ExploreBloc bloc) {
        expect(bloc.state.resolvedLocation?.isFromDevice, isTrue);
        // resolvePrimaryDestination was only called once during initial ExploreStarted.
        verify(
          () => mockRepository.resolvePrimaryDestination(
            city: 'Mumbai',
            country: 'India',
            useCache: any(named: 'useCache'),
          ),
        ).called(1);
      },
    );

    blocTest<ExploreBloc, ExploreState>(
      'ExploreLocationPermissionRequested shows overlay (without clearing stays) and fetches live data when device city differs',
      setUp: () {
        const DestinationItem goa = DestinationItem(
          destId: '-2096959',
          searchType: 'region',
          name: 'Goa',
          cityName: 'Goa',
          country: 'India',
          countryCode: 'in',
          label: 'Goa, India',
        );
        when(
          () => mockLocationService.resolveCityAndCountry(
            requestPermissionIfNeeded: any(named: 'requestPermissionIfNeeded'),
          ),
        ).thenAnswer(
          (_) async => ResolvedLocation.defaultFallback(
            LocationPermissionOutcome.denied,
          ),
        );
        when(
          () => mockLocationService.ensureLocationAccess(
            requestPermissionIfNeeded: any(named: 'requestPermissionIfNeeded'),
          ),
        ).thenAnswer((_) async => LocationPermissionOutcome.granted);
        when(() => mockLocationService.fetchDeviceCityAndCountry()).thenAnswer(
          (_) async => const ResolvedLocation(
            city: 'Goa',
            country: 'India',
            isFromDevice: true,
            outcome: LocationPermissionOutcome.granted,
          ),
        );
        when(
          () => mockRepository.resolvePrimaryDestination(
            city: 'Goa',
            country: 'India',
            useCache: AppConstants.useExploreCache,
          ),
        ).thenAnswer((_) async => goa);
      },
      build: buildBloc,
      act: (ExploreBloc bloc) async {
        bloc.add(const ExploreStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ExploreLocationPermissionRequested());
      },
      verify: (ExploreBloc bloc) {
        expect(bloc.state.activeDestination?.name, 'Goa');
        expect(bloc.state.isFetchingOverlay, isFalse);
        expect(bloc.state.featured.status, ExploreSectionStatus.loaded);
        verify(
          () => mockRepository.resolvePrimaryDestination(
            city: 'Goa',
            country: 'India',
            useCache: AppConstants.useExploreCache,
          ),
        ).called(1);
      },
    );

    blocTest<ExploreBloc, ExploreState>(
      'opens OS location settings on serviceDisabled tap (never on startup) and emits reminder if opening fails',
      setUp: () {
        when(
          () => mockLocationService.resolveCityAndCountry(
            requestPermissionIfNeeded: any(named: 'requestPermissionIfNeeded'),
          ),
        ).thenAnswer(
          (_) async => ResolvedLocation.defaultFallback(
            LocationPermissionOutcome.serviceDisabled,
          ),
        );
        when(
          () => mockLocationService.ensureLocationAccess(
            requestPermissionIfNeeded: any(named: 'requestPermissionIfNeeded'),
          ),
        ).thenAnswer((_) async => LocationPermissionOutcome.serviceDisabled);
        when(() => mockLocationService.openLocationSettings())
            .thenAnswer((_) async => false);
      },
      build: buildBloc,
      act: (ExploreBloc bloc) async {
        bloc.add(const ExploreStarted());
        await Future<void>.delayed(Duration.zero);
        verifyNever(() => mockLocationService.openLocationSettings());
        bloc.add(const ExploreLocationPermissionRequested());
      },
      verify: (ExploreBloc bloc) {
        verify(() => mockLocationService.openLocationSettings()).called(1);
        expect(bloc.state.isLocationOverlay, isFalse);
        expect(
          bloc.state.locationPromptOutcome,
          LocationPermissionOutcome.serviceDisabled,
        );
        expect(bloc.state.locationPromptSequence, 1);
      },
    );

    blocTest<ExploreBloc, ExploreState>(
      're-checks on resume after settings and emits reminder if user returns with GPS still off',
      setUp: () {
        when(
          () => mockLocationService.resolveCityAndCountry(
            requestPermissionIfNeeded: any(named: 'requestPermissionIfNeeded'),
          ),
        ).thenAnswer(
          (_) async => ResolvedLocation.defaultFallback(
            LocationPermissionOutcome.serviceDisabled,
          ),
        );
        when(
          () => mockLocationService.ensureLocationAccess(
            requestPermissionIfNeeded: any(named: 'requestPermissionIfNeeded'),
          ),
        ).thenAnswer((_) async => LocationPermissionOutcome.serviceDisabled);
        when(() => mockLocationService.openLocationSettings())
            .thenAnswer((_) async => true);
      },
      build: buildBloc,
      act: (ExploreBloc bloc) async {
        bloc.add(const ExploreStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ExploreLocationPermissionRequested());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.locationPromptSequence, 0);
        bloc.add(const ExploreLocationResumeRechecked());
      },
      verify: (ExploreBloc bloc) {
        verify(() => mockLocationService.openLocationSettings()).called(1);
        expect(bloc.state.locationPromptSequence, 1);
        expect(
          bloc.state.locationPromptOutcome,
          LocationPermissionOutcome.serviceDisabled,
        );
      },
    );

    blocTest<ExploreBloc, ExploreState>(
      'ExploreDefaultCityTapped refreshes default city live without wiping existing UI',
      build: buildBloc,
      act: (ExploreBloc bloc) async {
        bloc.add(const ExploreStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ExploreDefaultCityTapped());
      },
      verify: (ExploreBloc bloc) {
        expect(bloc.state.isFetchingOverlay, isFalse);
        expect(bloc.state.featured.status, ExploreSectionStatus.loaded);
        verify(
          () => mockRepository.resolvePrimaryDestination(
            city: 'Mumbai',
            country: 'India',
            useCache: AppConstants.useExploreCache,
          ),
        ).called(2);
      },
    );

    blocTest<ExploreBloc, ExploreState>(
      'reverts from device GPS city back to Mumbai cleanly when GPS is turned off on resume',
      setUp: () {
        const DestinationItem meerut = DestinationItem(
          destId: '-2104352',
          searchType: 'city',
          name: 'Meerut',
          cityName: 'Meerut',
          country: 'India',
          countryCode: 'in',
          label: 'Meerut, India',
        );
        when(
          () => mockLocationService.resolveCityAndCountry(
            requestPermissionIfNeeded: any(named: 'requestPermissionIfNeeded'),
          ),
        ).thenAnswer(
          (_) async => const ResolvedLocation(
            city: 'Meerut',
            country: 'India',
            isFromDevice: true,
            outcome: LocationPermissionOutcome.granted,
          ),
        );
        when(
          () => mockLocationService.ensureLocationAccess(
            requestPermissionIfNeeded: false,
          ),
        ).thenAnswer((_) async => LocationPermissionOutcome.serviceDisabled);
        when(
          () => mockRepository.resolvePrimaryDestination(
            city: 'Meerut',
            country: 'India',
            useCache: any(named: 'useCache'),
          ),
        ).thenAnswer((_) async => meerut);
      },
      build: buildBloc,
      act: (ExploreBloc bloc) async {
        bloc.add(const ExploreStarted());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.activeDestination?.name, 'Meerut');
        bloc.add(const ExploreLocationResumeRechecked());
      },
      verify: (ExploreBloc bloc) {
        expect(bloc.state.resolvedLocation?.isFromDevice, isFalse);
        expect(bloc.state.activeDestination?.name, 'Mumbai');
        expect(bloc.state.locationPromptSequence, 0);
      },
    );

    blocTest<ExploreBloc, ExploreState>(
      'ExploreSectionEnsureLoaded skips fetch when already loaded and loads once on cold start',
      build: buildBloc,
      act: (ExploreBloc bloc) async {
        // Cold start: loads featured (via single getCategoryStays call) once.
        bloc.add(const ExploreSectionEnsureLoaded(ExploreSectionKind.featured));
        await Future<void>.delayed(Duration.zero);
        // Already loaded: calling again for topRated does 0 extra fetches.
        bloc.add(const ExploreSectionEnsureLoaded(ExploreSectionKind.topRated));
        await Future<void>.delayed(Duration.zero);
        // Destinations cold start: loads destinations once.
        bloc.add(
          const ExploreSectionEnsureLoaded(ExploreSectionKind.destinations),
        );
      },
      verify: (ExploreBloc bloc) {
        expect(bloc.state.featured.status, ExploreSectionStatus.loaded);
        expect(bloc.state.topRated.status, ExploreSectionStatus.loaded);
        expect(bloc.state.destinations.status, ExploreSectionStatus.loaded);
        verify(
          () => mockRepository.getCategoryStays(
            destination: mumbai,
            arrivalDate: DateTime(2026, 6, 11),
            departureDate: DateTime(2026, 6, 14),
            category: StayCategory.all,
            useCache: AppConstants.useExploreCache,
          ),
        ).called(1);
        verify(
          () => mockRepository.getPopularDestinations(
            country: 'India',
            countryCode: 'in',
            useCache: AppConstants.useExploreCache,
          ),
        ).called(1);
      },
    );

    blocTest<ExploreBloc, ExploreState>(
      'ExploreSectionLoadMoreRequested paginates only when hasMore is true and recovers from HTTP 429',
      setUp: () {
        const StayListing stayTwo = StayListing(
          id: '102',
          name: 'Hilltop Retreat',
          city: 'Mumbai',
          country: 'India',
          countryCode: 'in',
          coverPhotoUrl: 'https://example.com/2.jpg',
          photoUrls: <String>['https://example.com/2.jpg'],
          ratingOutOfFive: 4.7,
          rawReviewScore: 9.4,
          reviewScoreWord: 'Superb',
          reviewCount: 410,
          nightlyPrice: 150,
          totalPrice: 450,
          currencyCode: 'USD',
          nights: 3,
          propertyClass: 5,
          category: StayCategory.hotels,
        );
        when(
          () => mockRepository.getCategoryStays(
            destination: any(named: 'destination'),
            arrivalDate: any(named: 'arrivalDate'),
            departureDate: any(named: 'departureDate'),
            category: any(named: 'category'),
            pageNumber: 1,
            useCache: any(named: 'useCache'),
          ),
        ).thenAnswer(
          (_) async => const ExploreFeedResult<StayListing>(
            items: <StayListing>[sampleStay],
            isFromCache: false,
            totalCount: 24,
            pageNumber: 1,
            hasMore: true,
          ),
        );
        int page2Calls = 0;
        when(
          () => mockRepository.getFeaturedStays(
            destination: any(named: 'destination'),
            arrivalDate: any(named: 'arrivalDate'),
            departureDate: any(named: 'departureDate'),
            category: any(named: 'category'),
            pageNumber: 2,
            useCache: any(named: 'useCache'),
          ),
        ).thenAnswer((_) async {
          page2Calls++;
          if (page2Calls == 1) {
            throw const RateLimitApiException(
              'Rate limit exceeded.',
              Duration(seconds: 15),
            );
          }
          return const ExploreFeedResult<StayListing>(
            items: <StayListing>[sampleStay, stayTwo],
            isFromCache: false,
            totalCount: 24,
            pageNumber: 2,
            hasMore: false,
          );
        });
      },
      build: buildBloc,
      act: (ExploreBloc bloc) async {
        bloc.add(const ExploreStarted());
        await Future<void>.delayed(Duration.zero);
        // Hits 429 on first attempt -> preserves page 1 and sets loadMoreErrorKey.
        bloc.add(
          const ExploreSectionLoadMoreRequested(ExploreSectionKind.featured),
        );
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.featured.items.length, 1);
        expect(
            bloc.state.featured.loadMoreErrorKey, ExploreErrorKey.rateLimited);
        expect(bloc.state.rateLimitRetryAfterSeconds, 15);
        // Blocked by loadMoreErrorKey until explicit manual retry:
        bloc.add(
          const ExploreSectionLoadMoreRequested(ExploreSectionKind.featured),
        );
        await Future<void>.delayed(Duration.zero);
        // Manual retry succeeds and deduplicates sampleStay:
        bloc.add(
          const ExploreSectionLoadMoreRetried(ExploreSectionKind.featured),
        );
      },
      verify: (ExploreBloc bloc) {
        expect(bloc.state.featured.items.length, 2);
        expect(bloc.state.featured.items.last.id, '102');
        expect(bloc.state.featured.pageNumber, 2);
        expect(bloc.state.featured.hasMore, isFalse);
        expect(bloc.state.featured.loadMoreErrorKey, isNull);
        verify(
          () => mockRepository.getFeaturedStays(
            destination: mumbai,
            arrivalDate: DateTime(2026, 6, 11),
            departureDate: DateTime(2026, 6, 14),
            category: StayCategory.all,
            pageNumber: 2,
            useCache: AppConstants.useExploreCache,
          ),
        ).called(2);
      },
    );
  });
}
