import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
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
import 'package:wanderstay/features/explore/presentation/bloc/explore_bloc.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_event.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_state.dart';
import 'package:wanderstay/features/explore/presentation/screens/explore_destinations_screen.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_destinations_carousel.dart';

class _MockExploreBloc extends MockBloc<ExploreEvent, ExploreState>
    implements ExploreBloc {}

class _MockAppNavigator extends Mock implements AppNavigator {}

void main() {
  late _MockExploreBloc mockExploreBloc;
  late _MockAppNavigator mockNavigator;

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

  const DestinationItem goa = DestinationItem(
    destId: '-2096441',
    searchType: 'city',
    name: 'Goa',
    cityName: 'Goa',
    country: 'India',
    countryCode: 'in',
    label: 'Goa, India',
    hotelsCount: 1120,
  );

  const DestinationItem jaipur = DestinationItem(
    destId: '-2098033',
    searchType: 'city',
    name: 'Jaipur',
    cityName: 'Jaipur',
    country: 'India',
    countryCode: 'in',
    label: 'Jaipur, India',
    hotelsCount: 640,
  );

  ExploreState buildLoadedState() {
    return ExploreState(
      arrivalDate: arrival,
      departureDate: departure,
      activeDestination: mumbai,
      selectedCategory: StayCategory.villas,
      destinations: const ExploreSectionData<DestinationItem>(
        status: ExploreSectionStatus.loaded,
        items: <DestinationItem>[mumbai, goa, jaipur],
      ),
    );
  }

  setUpAll(() {
    registerFallbackValue(
      const ExploreSectionEnsureLoaded(ExploreSectionKind.destinations),
    );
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
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  Widget buildSubject(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
    double textScale = 1.0,
  }) {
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
      home: ExploreDestinationsScreen(exploreBloc: mockExploreBloc),
    );
  }

  group('ExploreDestinationsScreen', () {
    testWidgets(
      'renders 2-column grid on phone, 3-column grid on tablet, and opens Search with tapped destination',
      (WidgetTester tester) async {
        // Phone: 2 columns
        await tester
            .pumpWidget(buildSubject(tester, size: const Size(390, 844)));
        await tester.pumpAndSettle();

        expect(find.text('Popular destinations'), findsOneWidget);
        expect(find.text('3 destinations'), findsOneWidget);
        expect(find.byType(ExploreDestinationCard), findsNWidgets(3));

        final GridView phoneGrid =
            tester.widget<GridView>(find.byType(GridView));
        final SliverGridDelegateWithFixedCrossAxisCount phoneDelegate =
            phoneGrid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
        expect(phoneDelegate.crossAxisCount, 2);

        verifyNever(() => mockExploreBloc.add(any()));

        // Tap Goa -> opens Search with Goa pre-selected & searched.
        await tester.tap(find.text('Goa'));
        await tester.pump();
        verify(
          () => mockNavigator.push<void>(
            AppRouteNames.exploreSearch,
            payload: ExploreSearchArgs(
              destination: goa,
              category: StayCategory.villas,
              arrivalDate: arrival,
              departureDate: departure,
            ),
          ),
        ).called(1);

        // Tablet: 3 columns
        await tester.pumpWidget(
          buildSubject(tester, size: const Size(840, 1024)),
        );
        await tester.pumpAndSettle();

        final GridView tabletGrid =
            tester.widget<GridView>(find.byType(GridView));
        final SliverGridDelegateWithFixedCrossAxisCount tabletDelegate =
            tabletGrid.gridDelegate
                as SliverGridDelegateWithFixedCrossAxisCount;
        expect(tabletDelegate.crossAxisCount, 3);
      },
    );

    testWidgets(
      'loads popular destinations once on cold start when status is initial',
      (WidgetTester tester) async {
        when(() => mockExploreBloc.state).thenReturn(
          ExploreState(
            arrivalDate: arrival,
            departureDate: departure,
          ),
        );

        await tester.pumpWidget(buildSubject(tester));
        await tester.pump();

        verify(
          () => mockExploreBloc.add(
            const ExploreSectionEnsureLoaded(ExploreSectionKind.destinations),
          ),
        ).called(1);
      },
    );

    testWidgets(
      'renders Hindi localization at 1.3x text scale without overflow',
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

        expect(find.text('लोकप्रिय गंतव्य'), findsOneWidget);
        expect(find.text('3 गंतव्य'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
