import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/network/api_exception.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/stay_detail/domain/entities/stay_details.dart';
import 'package:wanderstay/features/stay_detail/domain/repositories/stay_detail_repository.dart';
import 'package:wanderstay/features/stay_detail/presentation/bloc/stay_detail_bloc.dart';
import 'package:wanderstay/features/stay_detail/presentation/bloc/stay_detail_event.dart';
import 'package:wanderstay/features/stay_detail/presentation/bloc/stay_detail_state.dart';

class _MockStayDetailRepository extends Mock implements StayDetailRepository {}

void main() {
  late _MockStayDetailRepository mockRepository;

  final DateTime fixedNow = DateTime(2026, 12, 19, 10, 30);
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
    ratingOutOfFive: 4.3,
    rawReviewScore: 8.6,
    reviewScoreWord: 'Fabulous',
    reviewCount: 4236,
    nightlyPrice: 4000,
    totalPrice: 12000,
    currencyCode: 'INR',
    nights: 3,
    propertyClass: 5,
    category: StayCategory.hotels,
  );

  const StayDetails sampleDetails = StayDetails(
    hotelId: '191605',
    name: 'Novotel Mumbai Juhu Beach',
    address: 'Balraj Sahani Marg, Juhu Beach',
    city: 'Mumbai',
    country: 'India',
    countryCode: 'in',
    photoUrls: <String>['https://example.com/room.jpg'],
    ratingOutOfFive: 4.3,
    rawReviewScore: 8.6,
    reviewScoreWord: 'Fabulous',
    reviewCount: 4236,
    nightlyPrice: 4000,
    totalPrice: 12000,
    currencyCode: 'INR',
    nights: 3,
    availableRooms: 4,
    isSoldOut: false,
    isGeniusDeal: false,
    amenities: <String>['Free WiFi', 'Outdoor swimming pool'],
    rooms: <StayRoomOption>[
      StayRoomOption(
        roomId: '19160501',
        name: 'Superior King Room',
        description: 'Ocean-facing king room',
        isRefundable: true,
        maxOccupancy: 2,
        roomSizeM2: 29,
      ),
    ],
  );

  setUp(() {
    mockRepository = _MockStayDetailRepository();
  });

  StayDetailBloc buildBloc() => StayDetailBloc(
        stayDetailRepository: mockRepository,
        now: () => fixedNow,
      );

  group('StayDetailBloc', () {
    test('initializes with tomorrow + 3 nights default trip window', () {
      final StayDetailBloc bloc = buildBloc();
      expect(bloc.state.status, StayDetailStatus.initial);
      expect(bloc.state.arrivalDate, arrival);
      expect(bloc.state.departureDate, departure);
      expect(bloc.state.nights, 3);
      bloc.close();
    });

    blocTest<StayDetailBloc, StayDetailState>(
      'StayDetailStarted loads details and forwards arrivalDate, departureDate, adults, roomQty',
      build: () {
        when(
          () => mockRepository.getHotelDetails(
            hotelId: '191605',
            arrivalDate: arrival,
            departureDate: departure,
            adults: 2,
            roomQty: 1,
            previewListing: previewStay,
            useCache: any(named: 'useCache'),
          ),
        ).thenAnswer(
          (_) async => const ExploreFeedResult<StayDetails>(
            items: <StayDetails>[sampleDetails],
            isFromCache: true,
          ),
        );
        return buildBloc();
      },
      act: (StayDetailBloc bloc) => bloc.add(
        StayDetailStarted(
          stayId: '191605',
          previewListing: previewStay,
          arrivalDate: arrival,
          departureDate: departure,
          adults: 2,
          roomQty: 1,
        ),
      ),
      expect: () => <StayDetailState>[
        StayDetailState(
          stayId: '191605',
          arrivalDate: arrival,
          departureDate: departure,
          adults: 2,
          roomQty: 1,
          status: StayDetailStatus.loading,
          previewListing: previewStay,
        ),
        StayDetailState(
          stayId: '191605',
          arrivalDate: arrival,
          departureDate: departure,
          adults: 2,
          roomQty: 1,
          status: StayDetailStatus.loaded,
          previewListing: previewStay,
          details: sampleDetails,
          isFromCache: true,
        ),
      ],
    );

    blocTest<StayDetailBloc, StayDetailState>(
      'StayDetailStarted emits StayDetailStatus.unavailable when StayDetailsUnavailableException is thrown',
      build: () {
        when(
          () => mockRepository.getHotelDetails(
            hotelId: '461464',
            arrivalDate: arrival,
            departureDate: departure,
            adults: 1,
            roomQty: 1,
            previewListing: any(named: 'previewListing'),
            useCache: any(named: 'useCache'),
          ),
        ).thenThrow(const StayDetailsUnavailableException());
        return buildBloc();
      },
      act: (StayDetailBloc bloc) => bloc.add(
        StayDetailStarted(
          stayId: '461464',
          arrivalDate: arrival,
          departureDate: departure,
        ),
      ),
      expect: () => <StayDetailState>[
        StayDetailState(
          stayId: '461464',
          arrivalDate: arrival,
          departureDate: departure,
          status: StayDetailStatus.loading,
        ),
        StayDetailState(
          stayId: '461464',
          arrivalDate: arrival,
          departureDate: departure,
          status: StayDetailStatus.unavailable,
          errorKey: ExploreErrorKey.detailsUnavailable,
        ),
      ],
    );

    blocTest<StayDetailBloc, StayDetailState>(
      'StayDetailStarted captures HTTP 429 retryAfterSeconds and StayDetailRetried recovers',
      build: () {
        int calls = 0;
        when(
          () => mockRepository.getHotelDetails(
            hotelId: '191605',
            arrivalDate: arrival,
            departureDate: departure,
            adults: 1,
            roomQty: 1,
            previewListing: any(named: 'previewListing'),
            useCache: any(named: 'useCache'),
          ),
        ).thenAnswer((_) async {
          calls += 1;
          if (calls == 1) {
            throw const RateLimitApiException(
              'Rate limit reached',
              Duration(seconds: 25),
            );
          }
          return const ExploreFeedResult<StayDetails>(
            items: <StayDetails>[sampleDetails],
            isFromCache: false,
          );
        });
        return buildBloc();
      },
      act: (StayDetailBloc bloc) async {
        bloc.add(
          StayDetailStarted(
            stayId: '191605',
            arrivalDate: arrival,
            departureDate: departure,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const StayDetailRetried());
      },
      expect: () => <StayDetailState>[
        StayDetailState(
          stayId: '191605',
          arrivalDate: arrival,
          departureDate: departure,
          status: StayDetailStatus.loading,
        ),
        StayDetailState(
          stayId: '191605',
          arrivalDate: arrival,
          departureDate: departure,
          status: StayDetailStatus.failure,
          errorKey: ExploreErrorKey.rateLimited,
          rateLimitRetryAfterSeconds: 25,
        ),
        StayDetailState(
          stayId: '191605',
          arrivalDate: arrival,
          departureDate: departure,
          status: StayDetailStatus.loading,
        ),
        StayDetailState(
          stayId: '191605',
          arrivalDate: arrival,
          departureDate: departure,
          status: StayDetailStatus.loaded,
          details: sampleDetails,
          isFromCache: false,
        ),
      ],
    );

    blocTest<StayDetailBloc, StayDetailState>(
      'StayDetailRoomQtyChanged clamps between 1 and availableRooms without API calls',
      build: buildBloc,
      seed: () => StayDetailState(
        stayId: '191605',
        arrivalDate: arrival,
        departureDate: departure,
        status: StayDetailStatus.loaded,
        details: sampleDetails, // availableRooms: 4
      ),
      act: (StayDetailBloc bloc) {
        bloc.add(const StayDetailRoomQtyChanged(3));
        bloc.add(const StayDetailRoomQtyChanged(10));
        bloc.add(const StayDetailRoomQtyChanged(0));
      },
      expect: () => <StayDetailState>[
        StayDetailState(
          stayId: '191605',
          arrivalDate: arrival,
          departureDate: departure,
          roomQty: 3,
          status: StayDetailStatus.loaded,
          details: sampleDetails,
        ),
        StayDetailState(
          stayId: '191605',
          arrivalDate: arrival,
          departureDate: departure,
          roomQty: 4,
          status: StayDetailStatus.loaded,
          details: sampleDetails,
        ),
        StayDetailState(
          stayId: '191605',
          arrivalDate: arrival,
          departureDate: departure,
          roomQty: 1,
          status: StayDetailStatus.loaded,
          details: sampleDetails,
        ),
      ],
    );
  });
}
