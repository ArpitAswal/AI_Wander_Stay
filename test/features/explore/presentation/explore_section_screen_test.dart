import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_navigator.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';
import 'package:wanderstay/core/theme/app_theme.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_bloc.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_event.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_state.dart';
import 'package:wanderstay/features/explore/presentation/screens/explore_section_screen.dart';
import 'package:wanderstay/features/explore/presentation/widgets/stay_listing_card.dart';
import 'package:wanderstay/features/saved/domain/repositories/saved_stays_repository.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';

class _MockExploreBloc extends MockBloc<ExploreEvent, ExploreState>
    implements ExploreBloc {}

class _MockAppNavigator extends Mock implements AppNavigator {}

class _MockSavedStaysRepository extends Mock implements SavedStaysRepository {}

void main() {
  late _MockExploreBloc mockExploreBloc;
  late _MockAppNavigator mockNavigator;
  late _MockSavedStaysRepository mockSavedRepo;
  late StreamController<List<StayListing>> savedController;
  late SavedStaysCubit savedStaysCubit;

  final DateTime arrival = DateTime(2026, 12, 20);
  final DateTime departure = DateTime(2026, 12, 23);

  const DestinationItem indianapolis = DestinationItem(
    destId: '20038354',
    searchType: 'city',
    name: 'Indianapolis',
    cityName: 'Indianapolis',
    country: 'United States',
    countryCode: 'us',
    label: 'Indianapolis, Indiana, United States',
  );

  const StayListing stayOne = StayListing(
    id: '101',
    name: 'Canal Walk Suites',
    city: 'Indianapolis',
    country: 'United States',
    countryCode: 'us',
    coverPhotoUrl: '',
    photoUrls: <String>[],
    ratingOutOfFive: 4.8,
    rawReviewScore: 9.6,
    reviewScoreWord: 'Exceptional',
    reviewCount: 410,
    nightlyPrice: 120,
    totalPrice: 360,
    currencyCode: 'USD',
    nights: 3,
    propertyClass: 4,
    category: StayCategory.hotels,
  );

  const StayListing stayTwo = StayListing(
    id: '102',
    name: 'Fountain Square Loft',
    city: 'Indianapolis',
    country: 'United States',
    countryCode: 'us',
    coverPhotoUrl: '',
    photoUrls: <String>[],
    ratingOutOfFive: 4.5,
    rawReviewScore: 9.0,
    reviewScoreWord: 'Superb',
    reviewCount: 210,
    nightlyPrice: 95,
    totalPrice: 285,
    currencyCode: 'USD',
    nights: 3,
    propertyClass: 3,
    category: StayCategory.apartments,
  );

  ExploreState buildLoadedState({
    ExploreSectionData<StayListing>? featuredOverride,
    ExploreSectionData<StayListing>? topRatedOverride,
    int? rateLimitRetryAfterSeconds,
  }) {
    return ExploreState(
      arrivalDate: arrival,
      departureDate: departure,
      activeDestination: indianapolis,
      featured: featuredOverride ??
          const ExploreSectionData<StayListing>(
            status: ExploreSectionStatus.loaded,
            items: <StayListing>[stayOne, stayTwo],
            totalCount: 24,
            pageNumber: 1,
            hasMore: true,
          ),
      topRated: topRatedOverride ??
          const ExploreSectionData<StayListing>(
            status: ExploreSectionStatus.loaded,
            items: <StayListing>[stayTwo, stayOne],
            totalCount: 2,
            pageNumber: 1,
            hasMore: false,
          ),
      rateLimitRetryAfterSeconds: rateLimitRetryAfterSeconds,
    );
  }

  setUpAll(() {
    registerFallbackValue(
      const ExploreSectionEnsureLoaded(ExploreSectionKind.featured),
    );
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

    mockSavedRepo = _MockSavedStaysRepository();
    savedController = StreamController<List<StayListing>>.broadcast(sync: true);
    when(() => mockSavedRepo.watchSavedStays())
        .thenAnswer((_) => savedController.stream);
    when(() => mockSavedRepo.toggleSaved(any())).thenAnswer((_) async => true);
  });

  tearDown(() async {
    await savedController.close();
    await GetIt.instance.reset();
  });

  Widget buildSubject(
    WidgetTester tester, {
    String sectionKey = 'featured',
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
      home: BlocProvider<SavedStaysCubit>.value(
        value: savedStaysCubit,
        child: ExploreSectionScreen(
          sectionKey: sectionKey,
          exploreBloc: mockExploreBloc,
          savedStaysCubit: savedStaysCubit,
        ),
      ),
    );
  }

  group('ExploreSectionScreen', () {
    testWidgets(
      'renders header title + count, single-column StayListingCards in order without calling API, heart toggle, and listing detail tap',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildSubject(tester, sectionKey: 'featured'));
        await tester.pumpAndSettle();

        expect(find.text('Featured stays in Indianapolis'), findsOneWidget);
        expect(find.text('24 stays'), findsOneWidget);
        expect(find.byType(GridView), findsNothing);
        expect(find.byType(StayListingCard), findsNWidgets(2));

        // Opening an already-loaded section makes zero fetch calls.
        verifyNever(
          () => mockExploreBloc.add(any()),
        );

        // Heart bookmark works as usual.
        await tester.tap(find.byIcon(Icons.favorite_border_rounded).first);
        await tester.pump();
        verify(() => mockSavedRepo.toggleSaved(stayOne)).called(1);

        // Tap stay card -> opens listing detail stub.
        await tester.tap(find.text('Canal Walk Suites'));
        await tester.pump();
        verify(
          () => mockNavigator.push<void>(
            AppRouteNames.listingDetail,
            pathParameters: const <String, String>{'id': '101'},
            payload: ListingDetailArgs(
              stayId: '101',
              listing: stayOne,
              arrivalDate: arrival,
              departureDate: departure,
              heroTag: 'stay_hero_section_featured_101',
            ),
          ),
        ).called(1);
      },
    );

    testWidgets(
      'loads section once on cold start when ExploreState section is initial',
      (WidgetTester tester) async {
        when(() => mockExploreBloc.state).thenReturn(
          ExploreState(
            arrivalDate: arrival,
            departureDate: departure,
          ),
        );

        await tester.pumpWidget(buildSubject(tester, sectionKey: 'topRated'));
        await tester.pump();

        verify(
          () => mockExploreBloc.add(
            const ExploreSectionEnsureLoaded(ExploreSectionKind.topRated),
          ),
        ).called(1);
      },
    );

    testWidgets(
      'dispatches load-more near bottom when hasMore is true and shows rate-limit retry UI on HTTP 429',
      (WidgetTester tester) async {
        final List<StayListing> longList = List<StayListing>.generate(
          6,
          (int i) => StayListing(
            id: 's_$i',
            name: 'Stay #$i',
            city: 'Indianapolis',
            country: 'United States',
            countryCode: 'us',
            coverPhotoUrl: '',
            photoUrls: const <String>[],
            ratingOutOfFive: 4.5,
            rawReviewScore: 9.0,
            reviewScoreWord: 'Superb',
            reviewCount: 100 - i,
            nightlyPrice: 110,
            totalPrice: 330,
            currencyCode: 'USD',
            nights: 3,
            propertyClass: 4,
            category: StayCategory.hotels,
          ),
        );
        final ExploreState initial = buildLoadedState(
          featuredOverride: ExploreSectionData<StayListing>(
            status: ExploreSectionStatus.loaded,
            items: longList,
            totalCount: 24,
            pageNumber: 1,
            hasMore: true,
          ),
        );
        final ExploreState rateLimited = initial.copyWith(
          rateLimitRetryAfterSeconds: 20,
          featured: initial.featured.copyWith(
            loadMoreErrorKey: ExploreErrorKey.rateLimited,
          ),
        );
        final StreamController<ExploreState> stateController =
            StreamController<ExploreState>.broadcast(sync: true);
        addTearDown(stateController.close);
        whenListen<ExploreState>(
          mockExploreBloc,
          stateController.stream,
          initialState: initial,
        );

        await tester.pumpWidget(buildSubject(tester, sectionKey: 'featured'));
        await tester.pumpAndSettle();

        // Scroll to bottom while hasMore is true and no error -> dispatches load-more.
        await tester.drag(find.byType(ListView), const Offset(0, -2000));
        await tester.pump();
        verify(
          () => mockExploreBloc.add(
            const ExploreSectionLoadMoreRequested(ExploreSectionKind.featured),
          ),
        ).called(greaterThanOrEqualTo(1));

        // Emit HTTP 429 rate-limit error -> shows warning snackbar and inline Retry.
        stateController.add(rateLimited);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(
          find.text(
            'API request quota reached. Try again in 20 seconds.',
          ),
          findsOneWidget,
        );

        await tester.drag(find.byType(ListView), const Offset(0, -500));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Retry').last);
        await tester.pump();
        verify(
          () => mockExploreBloc.add(
            const ExploreSectionLoadMoreRetried(ExploreSectionKind.featured),
          ),
        ).called(1);
      },
    );

    testWidgets(
      'renders Hindi localization at 1.3x text scale on tablet without overflow',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildSubject(
            tester,
            sectionKey: 'featured',
            size: const Size(840, 1024),
            locale: const Locale('hi'),
            textScale: 1.3,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Indianapolis में विशेष आवास'), findsOneWidget);
        expect(find.text('24 स्टे'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'displays all 20 cached stays and shows end-of-results footer without requesting page 2',
      (WidgetTester tester) async {
        final List<StayListing> twentyCached = List<StayListing>.generate(
          20,
          (int i) => StayListing(
            id: 'cached_$i',
            name: 'Cached Stay $i',
            city: 'Indianapolis',
            country: 'United States',
            countryCode: 'us',
            coverPhotoUrl: '',
            photoUrls: const <String>[],
            ratingOutOfFive: 4.4,
            rawReviewScore: 8.8,
            reviewScoreWord: 'Fabulous',
            reviewCount: 200 - i,
            nightlyPrice: 90 + i * 5,
            totalPrice: 270 + i * 15,
            currencyCode: 'USD',
            nights: 3,
            propertyClass: 3,
            category: StayCategory.hotels,
          ),
        );
        when(() => mockExploreBloc.state).thenReturn(
          buildLoadedState(
            featuredOverride: ExploreSectionData<StayListing>(
              status: ExploreSectionStatus.loaded,
              items: twentyCached,
              isFromCache: true,
              totalCount: 20,
              pageNumber: 1,
              hasMore: false,
            ),
          ),
        );

        await tester.pumpWidget(buildSubject(tester, sectionKey: 'featured'));
        await tester.pumpAndSettle();

        expect(find.text('20 stays'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('You have reached the end of the results'),
          400,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.text('You have reached the end of the results'),
          findsOneWidget,
        );
        verifyNever(() => mockExploreBloc.add(any()));
      },
    );

    testWidgets(
      'scales StayListingCard photoHeight adaptively across phone, short landscape, and tablet',
      (WidgetTester tester) async {
        // Phone portrait (390x844): cardWidth = 358 -> ~200dp photoHeight.
        await tester.pumpWidget(
          buildSubject(tester,
              sectionKey: 'featured', size: const Size(390, 844)),
        );
        await tester.pumpAndSettle();
        final StayListingCard phoneCard =
            tester.widget<StayListingCard>(find.byType(StayListingCard).first);
        expect(phoneCard.photoHeight, greaterThan(180));
        expect(phoneCard.photoHeight, lessThanOrEqualTo(220));

        // Short landscape (844x390): protected <= 160dp to prevent vertical crush.
        await tester.pumpWidget(
          buildSubject(tester,
              sectionKey: 'featured', size: const Size(844, 390)),
        );
        await tester.pumpAndSettle();
        final StayListingCard landscapeCard =
            tester.widget<StayListingCard>(find.byType(StayListingCard).first);
        expect(landscapeCard.photoHeight, inInclusiveRange(140.0, 160.0));
        expect(tester.takeException(), isNull);

        // Tablet portrait (840x1024): capped at 260dp for balanced proportions.
        await tester.pumpWidget(
          buildSubject(tester,
              sectionKey: 'featured', size: const Size(840, 1024)),
        );
        await tester.pumpAndSettle();
        final StayListingCard tabletCard =
            tester.widget<StayListingCard>(find.byType(StayListingCard).first);
        expect(tabletCard.photoHeight, 260.0);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
