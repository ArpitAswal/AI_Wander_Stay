import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_navigator.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';
import 'package:wanderstay/core/services/location_service.dart';
import 'package:wanderstay/core/theme/app_theme.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_state.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_bloc.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_event.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_state.dart';
import 'package:wanderstay/features/explore/presentation/screens/explore_screen.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_guest_card.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_section_widgets.dart';
import 'package:wanderstay/features/explore/presentation/widgets/stay_listing_card.dart';
import 'package:wanderstay/features/saved/domain/repositories/saved_stays_repository.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';

class _MockExploreBloc extends MockBloc<ExploreEvent, ExploreState>
    implements ExploreBloc {}

class _MockSessionCubit extends MockCubit<SessionState>
    implements SessionCubit {}

class _MockAppNavigator extends Mock implements AppNavigator {}

class _MockSavedStaysRepository extends Mock implements SavedStaysRepository {}

void main() {
  late _MockExploreBloc mockExploreBloc;
  late _MockSessionCubit mockSessionCubit;
  late _MockAppNavigator mockNavigator;
  late _MockSavedStaysRepository mockSavedRepo;
  late StreamController<List<StayListing>> savedController;
  late SavedStaysCubit savedStaysCubit;

  final DateTime arrival = DateTime(2026, 12, 20);
  final DateTime departure = DateTime(2026, 12, 23);

  const DestinationItem mumbai = DestinationItem(
    destId: '-2092174',
    searchType: 'city',
    name: 'Mumbai',
    cityName: 'Mumbai',
    country: 'India',
    countryCode: 'in',
    label: 'Mumbai, India',
    hotelsCount: 840,
  );

  const DestinationItem dubai = DestinationItem(
    destId: '-782831',
    searchType: 'city',
    name: 'Dubai',
    cityName: 'Dubai',
    country: 'United Arab Emirates',
    countryCode: 'ae',
    label: 'Dubai, United Arab Emirates',
    hotelsCount: 1200,
  );

  const StayListing stayOne = StayListing(
    id: '101',
    name: 'Sea Breeze Suites',
    city: 'Mumbai',
    country: 'India',
    countryCode: 'in',
    coverPhotoUrl: '',
    photoUrls: <String>[],
    ratingOutOfFive: 4.5,
    rawReviewScore: 9.0,
    reviewScoreWord: 'Superb',
    reviewCount: 312,
    nightlyPrice: 125,
    totalPrice: 375,
    currencyCode: 'USD',
    nights: 3,
    propertyClass: 5,
    category: StayCategory.hotels,
  );

  const StayListing stayTwo = StayListing(
    id: '102',
    name: 'Palm Courtyard Villa',
    city: 'Mumbai',
    country: 'India',
    countryCode: 'in',
    coverPhotoUrl: '',
    photoUrls: <String>[],
    ratingOutOfFive: 4.3,
    rawReviewScore: 8.6,
    reviewScoreWord: 'Fabulous',
    reviewCount: 140,
    nightlyPrice: 210,
    totalPrice: 630,
    currencyCode: 'USD',
    nights: 3,
    propertyClass: 4,
    category: StayCategory.villas,
  );

  const StayListing stayThree = StayListing(
    id: '103',
    name: 'Colaba Heritage Loft',
    city: 'Mumbai',
    country: 'India',
    countryCode: 'in',
    coverPhotoUrl: '',
    photoUrls: <String>[],
    ratingOutOfFive: 4.1,
    rawReviewScore: 8.2,
    reviewScoreWord: 'Very Good',
    reviewCount: 95,
    nightlyPrice: 95,
    totalPrice: 285,
    currencyCode: 'USD',
    nights: 3,
    propertyClass: 3,
    category: StayCategory.apartments,
  );

  ExploreState buildLoadedState({
    bool isFromCache = true,
    ExploreSectionData<StayListing>? topRatedOverride,
    ResolvedLocation? locationOverride,
  }) {
    return ExploreState(
      arrivalDate: arrival,
      departureDate: departure,
      resolvedLocation: locationOverride ??
          const ResolvedLocation(
            city: 'Mumbai',
            country: 'India',
            isFromDevice: true,
            outcome: LocationPermissionOutcome.granted,
          ),
      activeDestination: mumbai,
      selectedCategory: StayCategory.all,
      categories: const <ExploreFilterCategory>[
        ExploreFilterCategory(category: StayCategory.all, apiCount: 0),
        ExploreFilterCategory(category: StayCategory.hotels, apiCount: 42),
        ExploreFilterCategory(category: StayCategory.villas, apiCount: 15),
        ExploreFilterCategory(category: StayCategory.apartments, apiCount: 28),
      ],
      destinations: ExploreSectionData<DestinationItem>(
        status: ExploreSectionStatus.loaded,
        items: const <DestinationItem>[mumbai, dubai],
        isFromCache: isFromCache,
      ),
      featured: ExploreSectionData<StayListing>(
        status: ExploreSectionStatus.loaded,
        items: const <StayListing>[stayOne, stayTwo, stayThree],
        isFromCache: isFromCache,
      ),
      topRated: topRatedOverride ??
          const ExploreSectionData<StayListing>(
            status: ExploreSectionStatus.loaded,
            items: <StayListing>[stayTwo],
            isFromCache: false,
          ),
      categoryStays: const ExploreSectionData<StayListing>(
        status: ExploreSectionStatus.loaded,
        items: <StayListing>[stayTwo],
        isFromCache: false,
      ),
    );
  }

  setUpAll(() {
    registerFallbackValue(const ExploreStarted());
    registerFallbackValue(stayOne);
    registerFallbackValue(const AppFadeTransition());
  });

  setUp(() async {
    await GetIt.instance.reset();
    mockNavigator = _MockAppNavigator();
    when(
      () => mockNavigator.push<void>(
        any(),
        pathParameters: any(named: 'pathParameters'),
        queryParameters: any(named: 'queryParameters'),
        payload: any(named: 'payload'),
        transition: any(named: 'transition'),
      ),
    ).thenAnswer((_) async {});
    GetIt.instance.registerSingleton<AppNavigator>(mockNavigator);

    mockExploreBloc = _MockExploreBloc();
    when(() => mockExploreBloc.state).thenReturn(buildLoadedState());

    mockSessionCubit = _MockSessionCubit();
    when(() => mockSessionCubit.state).thenReturn(
      const SessionState(tier: AuthTier.guest),
    );

    mockSavedRepo = _MockSavedStaysRepository();
    savedController = StreamController<List<StayListing>>.broadcast(sync: true);
    when(() => mockSavedRepo.watchSavedStays())
        .thenAnswer((_) => savedController.stream);
    when(() => mockSavedRepo.toggleSaved(any())).thenAnswer((_) async => true);
    when(() => mockSavedRepo.clearSavedStays()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await savedController.close();
    await GetIt.instance.reset();
  });

  Widget buildSubject(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
    double textScale = 1.0,
  }) {
    savedStaysCubit = SavedStaysCubit(mockSavedRepo);
    savedController.add(const <StayListing>[]);
    addTearDown(savedStaysCubit.close);

    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    return MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalization.supportedLocales,
      localizationsDelegates: AppLocalization.localizationsDelegates,
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        );
      },
      home: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<SessionCubit>.value(value: mockSessionCubit),
          BlocProvider<SavedStaysCubit>.value(value: savedStaysCubit),
        ],
        child: Scaffold(
          body: ExploreScreen(
            exploreBloc: mockExploreBloc,
            savedStaysCubit: savedStaysCubit,
            sessionCubit: mockSessionCubit,
          ),
        ),
      ),
    );
  }

  group('ExploreScreen', () {
    testWidgets(
      'renders guest header, cache indicator, carousel on Phone portrait, and guest CTA',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();

        expect(find.text('Find your stay'), findsOneWidget);
        expect(find.text('Current city: Mumbai'), findsOneWidget);
        expect(find.text('Use my location'), findsOneWidget);
        expect(find.text('3 nights'), findsOneWidget);
        expect(find.text('Where to? · Search stays'), findsOneWidget);
        expect(
          find.text('Showing saved results · Pull to refresh live prices'),
          findsNothing,
        );
        final Finder verticalScroll = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text('4.5'),
          200,
          scrollable: verticalScroll,
        );
        expect(find.text('4.5'), findsOneWidget);
        expect(find.text('From \$125 / night'), findsOneWidget);
        expect(find.byType(ExploreFeaturedGrid), findsNothing);
        await tester.scrollUntilVisible(
          find.text('All stays in Mumbai'),
          300,
          scrollable: verticalScroll,
        );
        expect(find.text('All stays in Mumbai'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.byType(ExploreGuestCard),
          300,
          scrollable: verticalScroll,
        );
        expect(find.byType(ExploreGuestCard), findsOneWidget);
      },
    );

    testWidgets(
      'adapts Featured Stays to 2-column grid on Medium tablet and 3-column grid on Expanded tablet',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildSubject(tester, size: const Size(700, 1000)),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byType(ExploreFeaturedGrid),
          200,
          scrollable: find.byType(Scrollable).first,
        );

        final ExploreFeaturedGrid mediumGrid = tester
            .widget<ExploreFeaturedGrid>(find.byType(ExploreFeaturedGrid));
        expect(mediumGrid.columns, 2);

        await tester.pumpWidget(
          buildSubject(tester, size: const Size(1100, 1000)),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byType(ExploreFeaturedGrid),
          200,
          scrollable: find.byType(Scrollable).first,
        );

        final ExploreFeaturedGrid expandedGrid = tester
            .widget<ExploreFeaturedGrid>(find.byType(ExploreFeaturedGrid));
        expect(expandedGrid.columns, 3);
      },
    );

    testWidgets(
      'renders Hindi localization cleanly at 1.3x text scale without layout overflow',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildSubject(
            tester,
            size: const Size(390, 844),
            locale: const Locale('hi'),
            textScale: 1.3,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('अपना स्टे खोजें'), findsOneWidget);
        expect(find.text('लोकप्रिय गंतव्य'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Sea Breeze Suites'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'StayListingCard pin tap does not open detail page and supports long 2-line Hindi titles without overflow',
      (WidgetTester tester) async {
        const StayListing stayWithCoords = StayListing(
          id: '201',
          name:
              'मोदी एस्टेट, मेरठ – एएम होटल एंड कन्वेंशन सेंटर लग्ज़री रिसॉर्ट',
          city: 'मेरठ',
          country: 'भारत',
          countryCode: 'in',
          coverPhotoUrl: '',
          photoUrls: <String>[],
          ratingOutOfFive: 4.4,
          rawReviewScore: 8.8,
          reviewScoreWord: 'Fabulous',
          reviewCount: 120,
          nightlyPrice: 45,
          totalPrice: 135,
          currencyCode: 'USD',
          nights: 3,
          propertyClass: 4,
          category: StayCategory.hotels,
          latitude: 28.9845,
          longitude: 77.7064,
        );
        when(() => mockExploreBloc.state).thenReturn(
          buildLoadedState().copyWith(
            featured: const ExploreSectionData<StayListing>(
              status: ExploreSectionStatus.loaded,
              items: <StayListing>[stayWithCoords],
            ),
          ),
        );

        await tester.pumpWidget(
          buildSubject(
            tester,
            size: const Size(390, 844),
            locale: const Locale('hi'),
            textScale: 1.8,
          ),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byIcon(Icons.location_on_outlined),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.byTooltip('मानचित्र पर दिखाएं').first);
        await tester.pump();
        verifyNever(
          () => mockNavigator.push<void>(
            AppRouteNames.listingDetail,
            pathParameters: any(named: 'pathParameters'),
            payload: any(named: 'payload'),
          ),
        );
      },
    );

    testWidgets(
      'authenticated user receives personalized greeting and hides ExploreGuestCard',
      (WidgetTester tester) async {
        when(() => mockSessionCubit.state).thenReturn(
          const SessionState(
            tier: AuthTier.verified,
            user: AuthUser(
              uid: 'u1',
              email: 'alex@example.com',
              displayName: 'Alex Traveler',
              emailVerified: true,
            ),
          ),
        );

        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();

        expect(find.text('Hi, Alex'), findsOneWidget);
        expect(find.byType(ExploreGuestCard), findsNothing);
      },
    );

    testWidgets(
      'category chip tap, calendar picker trigger, and heart toggle dispatch expected actions',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Hotels'));
        await tester.pump();
        verify(
          () => mockExploreBloc.add(
            const ExploreCategorySelected(StayCategory.hotels),
          ),
        ).called(1);

        await tester.tap(find.byIcon(Icons.calendar_month_outlined));
        await tester.pumpAndSettle();
        expect(find.byType(DateRangePickerDialog), findsOneWidget);
        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();

        final Finder heartFinder = find.byIcon(Icons.favorite_border_rounded);
        await tester.scrollUntilVisible(
          heartFinder.first,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(heartFinder.first);
        await tester.pumpAndSettle();
        await tester.tap(heartFinder.first);
        await tester.pump();
        verify(() => mockSavedRepo.toggleSaved(any())).called(1);

        savedController.add(const <StayListing>[stayOne, stayTwo]);
        await tester.pump();
        await tester.pumpAndSettle();
        expect(savedStaysCubit.state.savedIds, contains('101'));
        expect(find.byIcon(Icons.favorite_rounded), findsWidgets);
      },
    );

    testWidgets(
      'isolates section failure with inline Retry button dispatching ExploreSectionRetried',
      (WidgetTester tester) async {
        when(() => mockExploreBloc.state).thenReturn(
          buildLoadedState(
            topRatedOverride: const ExploreSectionData<StayListing>(
              status: ExploreSectionStatus.failure,
              errorKey: ExploreErrorKey.noConnection,
            ),
          ),
        );

        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();

        final Finder verticalScroll = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text('Sea Breeze Suites'),
          200,
          scrollable: verticalScroll,
        );
        expect(find.text('Sea Breeze Suites'), findsWidgets);
        await tester.scrollUntilVisible(
          find.text('Retry'),
          200,
          scrollable: verticalScroll,
        );
        await tester.tap(find.text('Retry'));
        await tester.pump();

        verify(
          () => mockExploreBloc.add(
            const ExploreSectionRetried(ExploreSectionKind.topRated),
          ),
        ).called(1);
      },
    );

    testWidgets(
      'navigates cleanly to listing detail, search pill, and guest auth gate',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.search_rounded));
        await tester.pump();
        verify(
          () => mockNavigator.push<void>(
            AppRouteNames.exploreSearch,
            queryParameters: any(named: 'queryParameters'),
            payload: any(named: 'payload'),
            transition: any(named: 'transition'),
          ),
        ).called(1);

        final Finder verticalScroll = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text('Sea Breeze Suites'),
          200,
          scrollable: verticalScroll,
        );
        await tester.ensureVisible(find.text('Sea Breeze Suites').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sea Breeze Suites').first);
        await tester.pump();
        verify(
          () => mockNavigator.push<void>(
            AppRouteNames.listingDetail,
            pathParameters: <String, String>{'id': '101'},
            payload: ListingDetailArgs(
              stayId: '101',
              listing: stayOne,
              arrivalDate: arrival,
              departureDate: departure,
              heroTag: 'stay_hero_featured_101',
            ),
          ),
        ).called(1);

        await tester.scrollUntilVisible(
          find.text('Log in or sign up'),
          300,
          scrollable: verticalScroll,
        );
        await tester.ensureVisible(find.text('Log in or sign up'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Log in or sign up'));
        await tester.pump();
        verify(
          () => mockNavigator.push<void>(
            AppRouteNames.auth,
            queryParameters: const <String, dynamic>{
              AppRoutes.fromQueryParam: AppRoutes.explore,
            },
          ),
        ).called(1);
      },
    );

    testWidgets(
      'taps Default city & Use my location, shows LoadingOverlay keeping UI intact, and surfaces disabled-location toast',
      (WidgetTester tester) async {
        final ExploreState fallbackState = buildLoadedState(
          locationOverride: ResolvedLocation.defaultFallback(
            LocationPermissionOutcome.serviceDisabled,
          ),
        );
        whenListen<ExploreState>(
          mockExploreBloc,
          Stream<ExploreState>.fromIterable(<ExploreState>[
            fallbackState.copyWith(isFetchingOverlay: true),
            fallbackState.copyWith(
              isFetchingOverlay: false,
              locationPromptOutcome: LocationPermissionOutcome.serviceDisabled,
              locationPromptSequence: 1,
            ),
          ]),
          initialState: fallbackState,
        );

        await tester.pumpWidget(buildSubject(tester));
        await tester.pump();

        // LoadingOverlay appears cleanly while existing Explore header/sections stay visible.
        expect(find.text('Fetching new stays...'), findsOneWidget);
        expect(find.text('Popular destinations'), findsOneWidget);

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('Fetching new stays...'), findsNothing);
        expect(
          find.text(
            "Location is turned off on your device. Please turn on your device's Location setting to find stays near you.",
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Current city: Mumbai'));
        await tester.pump();
        verify(
          () => mockExploreBloc.add(const ExploreDefaultCityTapped()),
        ).called(1);

        await tester.tap(find.text('Use my location'));
        await tester.pump();
        verify(
          () => mockExploreBloc.add(
            const ExploreLocationPermissionRequested(),
          ),
        ).called(1);

        // Tapping a Popular Destination switches Explore's active destination.
        await tester.tap(find.text('Dubai'));
        await tester.pump();
        verify(
          () => mockExploreBloc.add(const ExploreDestinationChanged(dubai)),
        ).called(1);
      },
    );

    testWidgets(
      'keeps Use my location visible without inline spinner while location permission is resolving',
      (WidgetTester tester) async {
        when(() => mockExploreBloc.state).thenReturn(
          buildLoadedState(
            locationOverride: ResolvedLocation.defaultFallback(
              LocationPermissionOutcome.denied,
            ),
          ).copyWith(isResolvingLocation: true),
        );

        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();

        expect(find.text('Use my location'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsNothing);
      },
    );

    testWidgets(
      'renders empty section text and Retry snackbar on HTTP 429 rate-limit failure',
      (WidgetTester tester) async {
        final ExploreState initialLoaded = buildLoadedState();
        final ExploreState rateLimitedState = buildLoadedState(
          topRatedOverride: const ExploreSectionData<StayListing>(
            status: ExploreSectionStatus.failure,
            errorKey: ExploreErrorKey.rateLimited,
          ),
        );
        whenListen<ExploreState>(
          mockExploreBloc,
          Stream<ExploreState>.fromIterable(<ExploreState>[rateLimitedState]),
          initialState: initialLoaded,
        );

        await tester.pumpWidget(buildSubject(tester));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(
          find.text('API request quota reached. Wait a moment and retry.'),
          findsOneWidget,
        );
        await tester.tap(find.text('Retry'));
        await tester.pump();
        verify(
          () => mockExploreBloc.add(const ExploreRefreshRequested()),
        ).called(1);

        await tester.scrollUntilVisible(
          find.text('No top rated stays available right now.'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.text('No top rated stays available right now.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'See all routes Popular destinations to destinations grid and stay sections to /explore/section/:key',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();

        final Finder verticalScroll = find.byType(Scrollable).first;
        Finder seeAllForHeader(String headerTitle) => find.descendant(
              of: find.ancestor(
                of: find.text(headerTitle),
                matching: find.byType(ExploreSectionHeader),
              ),
              matching: find.text('See all'),
            );

        // 1. Popular destinations -> ExploreDestinationsScreen
        await tester.tap(seeAllForHeader('Popular destinations'));
        await tester.pump();
        verify(
          () => mockNavigator.push<void>(
            AppRouteNames.exploreDestinations,
            payload: any(named: 'payload'),
          ),
        ).called(1);

        // 2. Featured stays -> /explore/section/featured
        await tester.scrollUntilVisible(
          find.text('Featured stays in Mumbai'),
          200,
          scrollable: verticalScroll,
        );
        await tester.pumpAndSettle();
        final Finder featuredSeeAll =
            seeAllForHeader('Featured stays in Mumbai');
        await tester.ensureVisible(featuredSeeAll);
        await tester.tap(featuredSeeAll);
        await tester.pump();
        verify(
          () => mockNavigator.push<void>(
            AppRouteNames.exploreSection,
            pathParameters: const <String, String>{'key': 'featured'},
            payload: any(named: 'payload'),
          ),
        ).called(1);

        // 3. Top rated -> /explore/section/topRated
        await tester.scrollUntilVisible(
          find.text('Top rated'),
          250,
          scrollable: verticalScroll,
        );
        await tester.pumpAndSettle();
        final Finder topRatedSeeAll = seeAllForHeader('Top rated');
        await tester.ensureVisible(topRatedSeeAll);
        await tester.tap(topRatedSeeAll);
        await tester.pump();
        verify(
          () => mockNavigator.push<void>(
            AppRouteNames.exploreSection,
            pathParameters: const <String, String>{'key': 'topRated'},
            payload: any(named: 'payload'),
          ),
        ).called(1);

        // 4. Category stays -> /explore/section/categoryStays
        await tester.scrollUntilVisible(
          find.text('All stays in Mumbai'),
          250,
          scrollable: verticalScroll,
        );
        await tester.pumpAndSettle();
        final Finder categorySeeAll = seeAllForHeader('All stays in Mumbai');
        await tester.ensureVisible(categorySeeAll);
        await tester.tap(categorySeeAll);
        await tester.pump();
        verify(
          () => mockNavigator.push<void>(
            AppRouteNames.exploreSection,
            pathParameters: const <String, String>{'key': 'categoryStays'},
            payload: any(named: 'payload'),
          ),
        ).called(1);
      },
    );

    testWidgets(
      'hides See all button when a section has zero items',
      (WidgetTester tester) async {
        when(() => mockExploreBloc.state).thenReturn(
          buildLoadedState().copyWith(
            destinations: const ExploreSectionData<DestinationItem>(
              status: ExploreSectionStatus.loaded,
              items: <DestinationItem>[],
            ),
            featured: const ExploreSectionData<StayListing>(
              status: ExploreSectionStatus.loaded,
              items: <StayListing>[],
            ),
            topRated: const ExploreSectionData<StayListing>(
              status: ExploreSectionStatus.loaded,
              items: <StayListing>[],
            ),
            categoryStays: const ExploreSectionData<StayListing>(
              status: ExploreSectionStatus.loaded,
              items: <StayListing>[],
            ),
          ),
        );

        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();

        expect(find.text('See all'), findsNothing);
      },
    );

    testWidgets(
      'caps stay section previews to 5 cards on ExploreScreen and renders 5 scrollable skeleton cards when loading',
      (WidgetTester tester) async {
        final List<StayListing> twelveStays = List<StayListing>.generate(
          12,
          (int i) => StayListing(
            id: 'cap_$i',
            name: 'Preview Stay $i',
            city: 'Mumbai',
            country: 'India',
            countryCode: 'in',
            coverPhotoUrl: '',
            photoUrls: const <String>[],
            ratingOutOfFive: 4.5,
            rawReviewScore: 9.0,
            reviewScoreWord: 'Superb',
            reviewCount: 200 - i,
            nightlyPrice: 100 + i * 5,
            totalPrice: 300 + i * 15,
            currencyCode: 'USD',
            nights: 3,
            propertyClass: 4,
            category: StayCategory.hotels,
          ),
        );
        when(() => mockExploreBloc.state).thenReturn(
          buildLoadedState().copyWith(
            featured: ExploreSectionData<StayListing>(
              status: ExploreSectionStatus.loaded,
              items: twelveStays,
              totalCount: 12,
            ),
          ),
        );

        await tester.pumpWidget(
          buildSubject(tester, size: const Size(700, 1000)),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byType(ExploreFeaturedGrid),
          200,
          scrollable: find.byType(Scrollable).first,
        );

        final ExploreFeaturedGrid grid = tester
            .widget<ExploreFeaturedGrid>(find.byType(ExploreFeaturedGrid));
        expect(grid.stays.length, AppConstants.exploreSectionPreviewLimit);
        expect(grid.stays.length, 5);
        expect(
          find.descendant(
            of: find.byType(ExploreFeaturedGrid),
            matching: find.byType(StayListingCard),
          ),
          findsNWidgets(5),
        );

        // Loading skeleton shows 5 scrollable items in horizontal carousels.
        when(() => mockExploreBloc.state).thenReturn(
          ExploreState(
            arrivalDate: arrival,
            departureDate: departure,
            destinations: const ExploreSectionData<DestinationItem>(
              status: ExploreSectionStatus.loading,
            ),
            featured: const ExploreSectionData<StayListing>(
              status: ExploreSectionStatus.loading,
            ),
          ),
        );
        await tester.pumpWidget(buildSubject(tester));
        await tester.pump();

        final ExploreSectionSkeleton destSkeleton =
            tester.widget<ExploreSectionSkeleton>(
          find.byType(ExploreSectionSkeleton).first,
        );
        final ListView skeletonList = tester.widget<ListView>(
          find.descendant(
            of: find.byWidget(destSkeleton),
            matching: find.byType(ListView),
          ),
        );
        expect(skeletonList.physics, isNull);
        expect(
          skeletonList.semanticChildCount,
          AppConstants.exploreSectionPreviewLimit,
        );
      },
    );

    testWidgets(
      'shows Checking your location overlay when isLocationOverlay is true and hides on completion',
      (WidgetTester tester) async {
        final ExploreState initial = buildLoadedState();
        final StreamController<ExploreState> controller =
            StreamController<ExploreState>.broadcast(sync: true);
        addTearDown(controller.close);
        whenListen<ExploreState>(
          mockExploreBloc,
          controller.stream,
          initialState: initial,
        );

        await tester.pumpWidget(buildSubject(tester));
        await tester.pump();

        controller.add(initial.copyWith(isLocationOverlay: true));
        await tester.pump();
        expect(find.text('Checking your location...'), findsOneWidget);

        controller.add(initial.copyWith(isLocationOverlay: false));
        await tester.pump();
        expect(find.text('Checking your location...'), findsNothing);
      },
    );
  });
}
