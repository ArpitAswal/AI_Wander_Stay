import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_navigator.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/services/share_service.dart';
import 'package:wanderstay/core/theme/app_theme.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/saved/domain/repositories/saved_stays_repository.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';
import 'package:wanderstay/features/stay_detail/domain/entities/stay_details.dart';
import 'package:wanderstay/features/stay_detail/presentation/bloc/stay_detail_bloc.dart';
import 'package:wanderstay/features/stay_detail/presentation/bloc/stay_detail_event.dart';
import 'package:wanderstay/features/stay_detail/presentation/bloc/stay_detail_state.dart';
import 'package:wanderstay/features/stay_detail/presentation/screens/listing_detail_screen.dart';
import 'package:wanderstay/features/stay_detail/presentation/widgets/stay_detail_bottom_bar.dart';
import 'package:wanderstay/features/stay_detail/presentation/widgets/stay_detail_states.dart';

class _MockStayDetailBloc extends MockBloc<StayDetailEvent, StayDetailState>
    implements StayDetailBloc {}

class _MockAppNavigator extends Mock implements AppNavigator {}

class _MockSavedStaysRepository extends Mock implements SavedStaysRepository {}

class _MockShareService extends Mock implements ShareService {}

void main() {
  late _MockStayDetailBloc mockDetailBloc;
  late _MockAppNavigator mockNavigator;
  late _MockSavedStaysRepository mockSavedRepo;
  late _MockShareService mockShareService;
  late StreamController<List<StayListing>> savedController;
  late SavedStaysCubit savedStaysCubit;

  final DateTime arrival = DateTime(2026, 12, 20);
  final DateTime departure = DateTime(2026, 12, 23);

  const StayListing previewStay = StayListing(
    id: '191605',
    name: 'Novotel Mumbai Juhu Beach',
    city: 'Mumbai',
    country: 'India',
    countryCode: 'in',
    coverPhotoUrl: '',
    photoUrls: <String>[],
    ratingOutOfFive: 4.4,
    rawReviewScore: 8.8,
    reviewScoreWord: 'Fabulous',
    reviewCount: 4236,
    nightlyPrice: 4000,
    totalPrice: 12000,
    currencyCode: 'INR',
    nights: 3,
    propertyClass: 5,
    category: StayCategory.hotels,
  );

  const StayDetails loadedDetails = StayDetails(
    hotelId: '191605',
    name: 'Novotel Mumbai Juhu Beach',
    address: 'Balraj Sahani Marg, Juhu Beach',
    city: 'Mumbai',
    country: 'India',
    countryCode: 'in',
    photoUrls: <String>[],
    ratingOutOfFive: 4.4,
    rawReviewScore: 8.8,
    reviewScoreWord: 'Fabulous',
    reviewCount: 4236,
    nightlyPrice: 4000,
    totalPrice: 12000,
    currencyCode: 'INR',
    nights: 3,
    availableRooms: 4,
    isSoldOut: false,
    isGeniusDeal: true,
    distanceToCenterKm: 6.7,
    amenities: <String>[
      'Beachfront',
      'Free WiFi',
      'Outdoor swimming pool',
      'Fitness centre',
      'Free parking',
      'Spa',
      'Airport shuttle',
    ],
    importantInfo: <String>['Check-in starts at 15:00'],
    rooms: <StayRoomOption>[
      StayRoomOption(
        roomId: '19160501',
        name: 'Superior King Room',
        description: 'Bright ocean-facing room with king bed.',
        isRefundable: true,
        maxOccupancy: 2,
        roomSizeM2: 29,
        bedSummary: '1 extra-large double bed',
        cancellationTitle: 'Free cancellation',
      ),
    ],
  );

  setUpAll(() {
    registerFallbackValue(const StayDetailStarted(stayId: '191605'));
    registerFallbackValue(previewStay);
  });

  setUp(() async {
    await GetIt.instance.reset();
    mockNavigator = _MockAppNavigator();
    when(() => mockNavigator.canPop).thenReturn(true);
    when(() => mockNavigator.pop<Object?>()).thenReturn(null);
    when(() => mockNavigator.go(any())).thenReturn(null);
    GetIt.instance.registerSingleton<AppNavigator>(mockNavigator);

    mockDetailBloc = _MockStayDetailBloc();
    mockSavedRepo = _MockSavedStaysRepository();
    mockShareService = _MockShareService();
    when(
      () => mockShareService.shareContent(
        text: any(named: 'text'),
        subject: any(named: 'subject'),
        title: any(named: 'title'),
        imageUrl: any(named: 'imageUrl'),
        sharePositionOrigin: any(named: 'sharePositionOrigin'),
      ),
    ).thenAnswer((_) async {});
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
    String stayId = '191605',
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
    double textScale = 1.0,
  }) {
    savedStaysCubit = SavedStaysCubit(mockSavedRepo);
    addTearDown(savedStaysCubit.close);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    return MaterialApp(
      locale: locale,
      theme: AppTheme.light,
      localizationsDelegates: AppLocalization.localizationsDelegates,
      supportedLocales: AppLocalization.supportedLocales,
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        );
      },
      home: ListingDetailScreen(
        stayId: stayId,
        listing: previewStay,
        arrivalDate: arrival,
        departureDate: departure,
        adults: 2,
        roomQty: 1,
        heroTag: 'stay_hero_detailPreview_$stayId',
        detailBloc: mockDetailBloc,
        savedStaysCubit: savedStaysCubit,
        shareService: mockShareService,
      ),
    );
  }

  group('ListingDetailScreen', () {
    testWidgets('shows loading shimmer while loading',
        (WidgetTester tester) async {
      when(() => mockDetailBloc.state).thenReturn(
        StayDetailState(
          stayId: '191605',
          arrivalDate: arrival,
          departureDate: departure,
          status: StayDetailStatus.loading,
          previewListing: previewStay,
        ),
      );

      await tester.pumpWidget(buildSubject(tester));
      expect(find.byType(StayDetailLoadingShimmer), findsOneWidget);
      verify(() => mockDetailBloc.add(any(that: isA<StayDetailStarted>())))
          .called(1);
    });

    testWidgets(
      'renders loaded details, sticky bottom bar with Book stay, and heart toggle',
      (WidgetTester tester) async {
        when(() => mockDetailBloc.state).thenReturn(
          StayDetailState(
            stayId: '191605',
            arrivalDate: arrival,
            departureDate: departure,
            adults: 2,
            roomQty: 1,
            status: StayDetailStatus.loaded,
            previewListing: previewStay,
            details: loadedDetails,
            isFromCache: true,
          ),
        );

        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();

        expect(find.text('Novotel Mumbai Juhu Beach'), findsWidgets);
        expect(find.text('Superior King Room'), findsOneWidget);
        expect(find.text('Amenities & highlights'), findsOneWidget);
        expect(find.text('Airport shuttle'), findsNothing);
        await tester.ensureVisible(find.text('Show all (7)'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Show all (7)'));
        await tester.pumpAndSettle();
        expect(find.text('Airport shuttle'), findsOneWidget);
        expect(find.text('Add stay'), findsOneWidget);
        expect(find.text('Room quantity'), findsOneWidget);
        expect(find.text('Up to 4 rooms available'), findsNothing);
        expect(find.text('1 room'), findsOneWidget);
        expect(find.text('Wishlist'), findsOneWidget);
        expect(find.text('Checkout'), findsOneWidget);
        expect(find.text('Share'), findsOneWidget);
        expect(find.byIcon(Icons.zoom_in_rounded), findsNothing);
        expect(find.byIcon(Icons.workspace_premium_outlined), findsOneWidget);
        expect(
            find.byIcon(Icons.local_fire_department_outlined), findsOneWidget);
        expect(find.byIcon(Icons.restaurant_menu_rounded), findsNothing);

        await tester.ensureVisible(find.byIcon(Icons.add_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.add_rounded));
        await tester.pump();
        verify(() => mockDetailBloc.add(const StayDetailRoomQtyChanged(2)))
            .called(1);
        expect(find.byType(StayDetailBottomBar), findsOneWidget);

        await tester.ensureVisible(find.byIcon(Icons.favorite_border_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.favorite_border_rounded));
        await tester.pump();
        verify(() => mockSavedRepo.toggleSaved(any())).called(1);
        expect(find.text('Saved to your stays'), findsOneWidget);
        await tester.pumpAndSettle(const Duration(seconds: 3));

        when(() => mockSavedRepo.toggleSaved(any()))
            .thenAnswer((_) async => false);
        savedController.add(<StayListing>[previewStay]);
        await tester.pump();
        await tester.pumpAndSettle();
        expect(find.text('Saved'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.favorite_rounded));
        await tester.pump();
        expect(find.text('Removed from saved stays'), findsOneWidget);
        await tester.pumpAndSettle(const Duration(seconds: 3));
      },
    );

    testWidgets(
      'shows unavailable message and Go back button when cached hotel_id is absent',
      (WidgetTester tester) async {
        when(() => mockDetailBloc.state).thenReturn(
          StayDetailState(
            stayId: '461464',
            arrivalDate: arrival,
            departureDate: departure,
            status: StayDetailStatus.unavailable,
            errorKey: ExploreErrorKey.detailsUnavailable,
          ),
        );

        await tester.pumpWidget(buildSubject(tester, stayId: '461464'));
        await tester.pumpAndSettle();

        expect(find.byType(StayDetailUnavailableView), findsOneWidget);
        await tester.tap(find.text('Go back'));
        await tester.pump();
        verify(() => mockNavigator.pop<Object?>()).called(1);
      },
    );

    testWidgets(
      'shows full-screen error and dispatches StayDetailRetried on Retry',
      (WidgetTester tester) async {
        when(() => mockDetailBloc.state).thenReturn(
          StayDetailState(
            stayId: '191605',
            arrivalDate: arrival,
            departureDate: departure,
            status: StayDetailStatus.failure,
            errorKey: ExploreErrorKey.rateLimited,
            rateLimitRetryAfterSeconds: 20,
          ),
        );

        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Retry'));
        await tester.pump();
        verify(() => mockDetailBloc.add(const StayDetailRetried())).called(1);
      },
    );

    testWidgets(
      'adapts cleanly on short landscape, tablet width, and Hindi 1.3x scale without overflow',
      (WidgetTester tester) async {
        when(() => mockDetailBloc.state).thenReturn(
          StayDetailState(
            stayId: '191605',
            arrivalDate: arrival,
            departureDate: departure,
            status: StayDetailStatus.loaded,
            previewListing: previewStay,
            details: loadedDetails,
          ),
        );

        await tester.pumpWidget(
          buildSubject(tester, size: const Size(844, 390)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          buildSubject(
            tester,
            size: const Size(840, 1024),
            locale: const Locale('hi'),
            textScale: 1.3,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'hides Hotel/Breakfast/WiFi pills and renders room availability switch messages',
      (WidgetTester tester) async {
        StayDetails buildWithRooms({
          required int availableRooms,
          bool isSoldOut = false,
        }) {
          return StayDetails(
            hotelId: loadedDetails.hotelId,
            name: loadedDetails.name,
            address: loadedDetails.address,
            city: loadedDetails.city,
            country: loadedDetails.country,
            countryCode: loadedDetails.countryCode,
            photoUrls: loadedDetails.photoUrls,
            ratingOutOfFive: loadedDetails.ratingOutOfFive,
            rawReviewScore: loadedDetails.rawReviewScore,
            reviewScoreWord: loadedDetails.reviewScoreWord,
            reviewCount: loadedDetails.reviewCount,
            nightlyPrice: loadedDetails.nightlyPrice,
            totalPrice: loadedDetails.totalPrice,
            currencyCode: loadedDetails.currencyCode,
            nights: loadedDetails.nights,
            availableRooms: availableRooms,
            isSoldOut: isSoldOut,
            isGeniusDeal: false,
          );
        }

        // Case 1: < 5 rooms (3 rooms).
        when(() => mockDetailBloc.state).thenReturn(
          StayDetailState(
            stayId: '191605',
            arrivalDate: arrival,
            departureDate: departure,
            status: StayDetailStatus.loaded,
            details: buildWithRooms(availableRooms: 3),
          ),
        );
        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();
        expect(find.text('Hurry, 3 rooms left'), findsOneWidget);

        // Case 2: 1 room left.
        await tester.pumpWidget(const SizedBox.shrink());
        when(() => mockDetailBloc.state).thenReturn(
          StayDetailState(
            stayId: '191605',
            arrivalDate: arrival,
            departureDate: departure,
            status: StayDetailStatus.loaded,
            details: buildWithRooms(availableRooms: 1),
          ),
        );
        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();
        expect(find.text('Only 1 room left!'), findsOneWidget);

        // Case 3: 0 rooms / sold out.
        await tester.pumpWidget(const SizedBox.shrink());
        when(() => mockDetailBloc.state).thenReturn(
          StayDetailState(
            stayId: '191605',
            arrivalDate: arrival,
            departureDate: departure,
            status: StayDetailStatus.loaded,
            details: buildWithRooms(availableRooms: 0, isSoldOut: true),
          ),
        );
        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();
        expect(find.text('All rooms booked'), findsOneWidget);
      },
    );

    testWidgets(
      'shows review icon without star when ratingOutOfFive is zero',
      (WidgetTester tester) async {
        const StayDetails unratedDetails = StayDetails(
          hotelId: '191605',
          name: 'Novotel Mumbai Juhu Beach',
          address: 'Balraj Sahani Marg, Juhu Beach',
          city: 'Mumbai',
          country: 'India',
          countryCode: 'in',
          photoUrls: <String>[],
          ratingOutOfFive: 0.0,
          rawReviewScore: 0.0,
          reviewScoreWord: '',
          reviewCount: 2335,
          nightlyPrice: 4000,
          totalPrice: 12000,
          currencyCode: 'INR',
          nights: 3,
          availableRooms: 7,
          isSoldOut: false,
          isGeniusDeal: false,
        );

        when(() => mockDetailBloc.state).thenReturn(
          StayDetailState(
            stayId: '191605',
            arrivalDate: arrival,
            departureDate: departure,
            status: StayDetailStatus.loaded,
            details: unratedDetails,
          ),
        );

        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.star_rounded), findsNothing);
        expect(find.byIcon(Icons.rate_review_outlined), findsOneWidget);
        expect(find.text('2335 guest reviews'), findsOneWidget);
        expect(find.text('7 rooms available'), findsOneWidget);
      },
    );

    testWidgets(
      'invokes native ShareService with HTTPS deep link and falls back to Explore when canPop is false',
      (WidgetTester tester) async {
        when(() => mockNavigator.canPop).thenReturn(false);
        when(() => mockDetailBloc.state).thenReturn(
          StayDetailState(
            stayId: '191605',
            arrivalDate: arrival,
            departureDate: departure,
            adults: 2,
            roomQty: 3,
            status: StayDetailStatus.loaded,
            details: loadedDetails,
          ),
        );

        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Share'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Share'));
        await tester.pump();

        final VerificationResult captured = verify(
          () => mockShareService.shareContent(
            text: captureAny(named: 'text'),
            subject: 'Novotel Mumbai Juhu Beach',
            title: 'Novotel Mumbai Juhu Beach',
            imageUrl: null,
            sharePositionOrigin: any(named: 'sharePositionOrigin'),
          ),
        )..called(1);
        final String sharedText = captured.captured.single as String;
        expect(
          sharedText,
          contains(
            'https://moderate-firebase-projects.web.app/explore/listing/191605',
          ),
        );
        expect(sharedText, contains('arrival=2026-12-20'));
        expect(sharedText, contains('departure=2026-12-23'));
        expect(sharedText, contains('adults=2'));
        expect(sharedText, contains('rooms=3'));

        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pump();
        verify(() => mockNavigator.go(AppRouteNames.explore)).called(1);
      },
    );

    testWidgets(
      'passes primary stay image URL when photoUrls is non-empty and prevents duplicate concurrent shares',
      (WidgetTester tester) async {
        final Completer<void> shareCompleter = Completer<void>();
        when(
          () => mockShareService.shareContent(
            text: any(named: 'text'),
            subject: any(named: 'subject'),
            title: any(named: 'title'),
            imageUrl: any(named: 'imageUrl'),
            sharePositionOrigin: any(named: 'sharePositionOrigin'),
          ),
        ).thenAnswer((_) => shareCompleter.future);

        final StayDetails detailsWithPhoto = StayDetails(
          hotelId: loadedDetails.hotelId,
          name: loadedDetails.name,
          address: loadedDetails.address,
          city: loadedDetails.city,
          country: loadedDetails.country,
          countryCode: loadedDetails.countryCode,
          photoUrls: const <String>[
            'https://cf.bstatic.com/images/hotel/primary.jpg',
            'https://cf.bstatic.com/images/hotel/secondary.jpg',
          ],
          ratingOutOfFive: loadedDetails.ratingOutOfFive,
          rawReviewScore: loadedDetails.rawReviewScore,
          reviewScoreWord: loadedDetails.reviewScoreWord,
          reviewCount: loadedDetails.reviewCount,
          nightlyPrice: loadedDetails.nightlyPrice,
          totalPrice: loadedDetails.totalPrice,
          currencyCode: loadedDetails.currencyCode,
          nights: loadedDetails.nights,
          availableRooms: loadedDetails.availableRooms,
          isSoldOut: loadedDetails.isSoldOut,
          isGeniusDeal: loadedDetails.isGeniusDeal,
          distanceToCenterKm: loadedDetails.distanceToCenterKm,
          amenities: loadedDetails.amenities,
          importantInfo: loadedDetails.importantInfo,
          rooms: loadedDetails.rooms,
        );

        when(() => mockDetailBloc.state).thenReturn(
          StayDetailState(
            stayId: '191605',
            arrivalDate: arrival,
            departureDate: departure,
            status: StayDetailStatus.loaded,
            details: detailsWithPhoto,
          ),
        );

        await tester.pumpWidget(buildSubject(tester));
        await tester.pump(const Duration(milliseconds: 200));

        await tester.ensureVisible(find.text('Share'));
        await tester.pump();
        await tester.tap(find.text('Share'));
        await tester.tap(find.text('Share'));
        await tester.pump();

        verify(
          () => mockShareService.shareContent(
            text: any(named: 'text'),
            subject: 'Novotel Mumbai Juhu Beach',
            title: 'Novotel Mumbai Juhu Beach',
            imageUrl: 'https://cf.bstatic.com/images/hotel/primary.jpg',
            sharePositionOrigin: any(named: 'sharePositionOrigin'),
          ),
        ).called(1);

        shareCompleter.complete();
        await tester.pump();
      },
    );

    testWidgets(
      'shows friendly error toast when native share sheet throws',
      (WidgetTester tester) async {
        when(
          () => mockShareService.shareContent(
            text: any(named: 'text'),
            subject: any(named: 'subject'),
            title: any(named: 'title'),
            imageUrl: any(named: 'imageUrl'),
            sharePositionOrigin: any(named: 'sharePositionOrigin'),
          ),
        ).thenThrow(Exception('share unavailable'));
        when(() => mockDetailBloc.state).thenReturn(
          StayDetailState(
            stayId: '191605',
            arrivalDate: arrival,
            departureDate: departure,
            status: StayDetailStatus.loaded,
            details: loadedDetails,
          ),
        );

        await tester.pumpWidget(buildSubject(tester));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Share'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Share'));
        await tester.pump();

        expect(
          find.text("Couldn't open the share sheet right now."),
          findsOneWidget,
        );
        await tester.pumpAndSettle(const Duration(seconds: 5));
      },
    );
  });
}
