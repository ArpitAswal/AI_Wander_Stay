import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_navigator.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';
import 'package:wanderstay/core/theme/app_theme.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_search_models.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_search_bloc.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_search_event.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_search_state.dart';
import 'package:wanderstay/features/explore/presentation/screens/explore_search_screen.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_search_filter_sheet.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_search_result_card.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_search_suggestions_overlay.dart';
import 'package:wanderstay/features/saved/domain/repositories/saved_stays_repository.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';

class _MockExploreSearchBloc
    extends MockBloc<ExploreSearchEvent, ExploreSearchState>
    implements ExploreSearchBloc {}

class _MockAppNavigator extends Mock implements AppNavigator {}

class _MockSavedStaysRepository extends Mock implements SavedStaysRepository {}

void main() {
  late _MockExploreSearchBloc mockSearchBloc;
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
    label: 'Mumbai, Maharashtra, India',
    hotelsCount: 840,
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
    latitude: 19.076,
    longitude: 72.8777,
  );

  const StayListing stayTwo = StayListing(
    id: '102',
    name: 'Colaba Heritage Loft',
    city: 'Mumbai',
    country: 'India',
    countryCode: 'in',
    coverPhotoUrl: '',
    photoUrls: <String>[],
    ratingOutOfFive: 4.2,
    rawReviewScore: 8.4,
    reviewScoreWord: 'Very good',
    reviewCount: 95,
    nightlyPrice: 95,
    totalPrice: 285,
    currencyCode: 'USD',
    nights: 3,
    propertyClass: 4,
    category: StayCategory.apartments,
  );

  ExploreSearchState buildLoadedState({
    List<StayListing> results = const <StayListing>[stayOne, stayTwo],
    bool hasMore = false,
    bool isLoadingMore = false,
    bool isSearchFocused = false,
    bool isOverlayVisible = false,
    List<DestinationItem> recentSearches = const <DestinationItem>[],
    ExploreSectionStatus status = ExploreSectionStatus.loaded,
    ExploreErrorKey? errorKey,
    StayCategory category = StayCategory.all,
    ExploreSearchFilters filters = const ExploreSearchFilters(),
  }) {
    return ExploreSearchState(
      activeDestination: mumbai,
      query: 'Mumbai',
      isSearchFocused: isSearchFocused,
      isOverlayVisible: isOverlayVisible,
      arrivalDate: arrival,
      departureDate: departure,
      selectedCategory: category,
      categories: const <ExploreFilterCategory>[
        ExploreFilterCategory(category: StayCategory.all, apiCount: 0),
        ExploreFilterCategory(category: StayCategory.hotels, apiCount: 20),
      ],
      sortOptions: const <ExploreSortOption>[
        ExploreSortOption(id: 'price', title: 'Price (lowest first)'),
      ],
      filtersMeta: const ExploreSearchFiltersMeta(
        minPrice: 50,
        maxPrice: 500,
        currencyCode: 'USD',
      ),
      filters: filters,
      recentSearches: recentSearches,
      results: results,
      totalCount: results.length,
      hasMore: hasMore,
      isLoadingMore: isLoadingMore,
      status: status,
      errorKey: errorKey,
    );
  }

  Widget buildSubject(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
    double textScale = 1.0,
  }) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;

    return MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
      ),
      child: MaterialApp(
        locale: locale,
        supportedLocales: AppLocalization.supportedLocales,
        localizationsDelegates: AppLocalization.localizationsDelegates,
        theme: AppTheme.light,
        home: BlocProvider<SavedStaysCubit>.value(
          value: savedStaysCubit,
          child: ExploreSearchScreen(
            args: ExploreSearchArgs(
              destination: mumbai,
              arrivalDate: arrival,
              departureDate: departure,
            ),
            searchBloc: mockSearchBloc,
            savedStaysCubit: savedStaysCubit,
          ),
        ),
      ),
    );
  }

  setUpAll(() {
    registerFallbackValue(const ExploreSearchStarted());
    registerFallbackValue(const AppFadeTransition());
    registerFallbackValue(stayOne);
  });

  setUp(() async {
    await GetIt.I.reset();
    mockSearchBloc = _MockExploreSearchBloc();
    mockNavigator = _MockAppNavigator();
    mockSavedRepo = _MockSavedStaysRepository();
    savedController = StreamController<List<StayListing>>.broadcast();

    when(() => mockSavedRepo.watchSavedStays())
        .thenAnswer((_) => savedController.stream);
    when(() => mockSavedRepo.getSavedStays())
        .thenAnswer((_) async => <StayListing>[]);
    when(() => mockSavedRepo.toggleSaved(any())).thenAnswer((_) async => true);

    savedStaysCubit = SavedStaysCubit(mockSavedRepo);

    GetIt.I.registerSingleton<AppNavigator>(mockNavigator);
    when(
      () => mockNavigator.push<void>(
        any(),
        pathParameters: any(named: 'pathParameters'),
        queryParameters: any(named: 'queryParameters'),
        payload: any(named: 'payload'),
        transition: any(named: 'transition'),
      ),
    ).thenAnswer((_) async {});
  });

  tearDown(() async {
    await savedStaysCubit.close();
    await savedController.close();
    await GetIt.I.reset();
  });

  group('ExploreSearchScreen', () {
    testWidgets(
      'renders horizontal result cards on phone, end-of-results footer, and isolates map pin tap',
      (WidgetTester tester) async {
        when(() => mockSearchBloc.state).thenReturn(buildLoadedState());

        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();

        expect(find.byType(ExploreSearchResultCard), findsNWidgets(2));
        expect(find.byType(SliverGrid), findsNothing);
        expect(find.text('2 stays available'), findsOneWidget);
        expect(
          find.text('You have reached the end of the results'),
          findsOneWidget,
        );

        // Pin tap does not push detail route.
        await tester.tap(find.byTooltip('Show on map').first);
        await tester.pump();
        verifyNever(
          () => mockNavigator.push<void>(
            AppRouteNames.listingDetail,
            pathParameters: any(named: 'pathParameters'),
            payload: any(named: 'payload'),
          ),
        );

        // Card tap opens detail route.
        await tester.tap(find.text('Sea Breeze Suites'));
        await tester.pump();
        verify(
          () => mockNavigator.push<void>(
            AppRouteNames.listingDetail,
            pathParameters: <String, String>{'id': '101'},
            payload: any(named: 'payload'),
          ),
        ).called(1);
      },
    );

    testWidgets(
      'keeps recent searches overlay hidden when focused without typing',
      (WidgetTester tester) async {
        when(() => mockSearchBloc.state).thenReturn(
          buildLoadedState(
            isSearchFocused: true,
            isOverlayVisible: false,
            recentSearches: const <DestinationItem>[mumbai],
          ),
        );
        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();
        expect(find.byType(ExploreSearchSuggestionsOverlay), findsNothing);
      },
    );

    testWidgets(
      'shows recent searches overlay when overlay is visible and non-empty',
      (WidgetTester tester) async {
        when(() => mockSearchBloc.state).thenReturn(
          buildLoadedState(
            isSearchFocused: true,
            isOverlayVisible: true,
            recentSearches: const <DestinationItem>[mumbai],
          ),
        );
        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();
        expect(find.byType(ExploreSearchSuggestionsOverlay), findsOneWidget);
        expect(find.text('Recent searches'), findsOneWidget);
      },
    );

    testWidgets(
      'uses 2-column grid on tablet and centered maxWidth filter bottom sheet',
      (WidgetTester tester) async {
        when(() => mockSearchBloc.state).thenReturn(buildLoadedState());

        await tester.pumpWidget(
          buildSubject(tester, size: const Size(900, 900)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SliverGrid), findsOneWidget);

        await tester.tap(find.byTooltip('Filters'));
        await tester.pumpAndSettle();

        expect(find.byType(ExploreSearchFilterSheet), findsOneWidget);
        expect(find.text('Filter stays'), findsOneWidget);
        expect(find.text('Dates'), findsOneWidget);
        expect(find.text('1 room'), findsOneWidget);
        expect(find.text('1 adult'), findsOneWidget);
        final ConstrainedBox box = tester.widget<ConstrainedBox>(
          find
              .descendant(
                of: find.byType(ExploreSearchFilterSheet),
                matching: find.byType(ConstrainedBox),
              )
              .first,
        );
        expect(box.constraints.maxWidth, AppConstants.filterSheetMaxWidth);
      },
    );

    testWidgets(
      'handles short landscape viewport and Hindi 1.3x scale without overflow',
      (WidgetTester tester) async {
        when(() => mockSearchBloc.state).thenReturn(buildLoadedState());

        await tester.pumpWidget(
          buildSubject(
            tester,
            size: const Size(640, 360),
            locale: const Locale('hi'),
            textScale: 1.3,
          ),
        );
        await tester.pumpAndSettle();

        // Short height (<= 550) falls back to single-column Compact list.
        expect(find.byType(SliverGrid), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'shows cause-specific empty category CTA ("Show all categories") and destination CTA',
      (WidgetTester tester) async {
        when(() => mockSearchBloc.state).thenReturn(
          buildLoadedState(
            results: const <StayListing>[],
            category: StayCategory.villas,
          ),
        );

        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();

        expect(find.text('No Villas in Mumbai'), findsOneWidget);
        expect(find.text('Show all categories'), findsOneWidget);
        await tester.tap(find.text('Show all categories'));
        verify(
          () => mockSearchBloc.add(
            const ExploreSearchCategoryChanged(StayCategory.all),
          ),
        ).called(1);
      },
    );

    testWidgets(
      'shows destination empty CTA ("Choose another destination") without Reset',
      (WidgetTester tester) async {
        when(() => mockSearchBloc.state).thenReturn(
          buildLoadedState(results: const <StayListing>[]),
        );
        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();

        expect(find.text('No stays in Mumbai yet'), findsOneWidget);
        expect(find.text('Choose another destination'), findsOneWidget);
        expect(find.text('Reset filters'), findsNothing);
      },
    );

    testWidgets(
      'renders 5-item shimmer skeleton immediately in loading state across phone and tablet',
      (WidgetTester tester) async {
        when(() => mockSearchBloc.state).thenReturn(
          buildLoadedState(status: ExploreSectionStatus.loading),
        );

        await tester
            .pumpWidget(buildSubject(tester, size: const Size(390, 844)));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Searching stays...'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (Widget w) => w is ListView && w.scrollDirection == Axis.vertical,
          ),
          findsOneWidget,
        );
        expect(find.byType(ExploreSearchResultCard), findsNothing);

        await tester
            .pumpWidget(buildSubject(tester, size: const Size(900, 900)));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(GridView), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'renders full-screen M3 error view without stale stays count and wires Retry + Choose another destination',
      (WidgetTester tester) async {
        when(() => mockSearchBloc.state).thenReturn(
          buildLoadedState(
            status: ExploreSectionStatus.failure,
            errorKey: ExploreErrorKey.rateLimited,
          ),
        );

        await tester
            .pumpWidget(buildSubject(tester, size: const Size(390, 844)));
        await tester.pumpAndSettle();

        expect(find.text('Too many requests'), findsOneWidget);
        expect(find.text('Results unavailable'), findsOneWidget);
        expect(
          find.text('Please wait a moment before searching again.'),
          findsOneWidget,
        );
        expect(find.text('2 stays available'), findsNothing);

        await tester.tap(find.text('Retry'));
        await tester.pump();
        verify(() => mockSearchBloc.add(const ExploreSearchRetried()))
            .called(1);

        await tester.tap(find.text('Choose another destination'));
        await tester.pump();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
