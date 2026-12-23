import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/network/api_exception.dart';
import 'package:wanderstay/core/storage/json_cache_service.dart';
import 'package:wanderstay/features/explore/data/datasources/booking_remote_datasource.dart';
import 'package:wanderstay/features/explore/data/datasources/explore_cache_datasource.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/stay_detail/data/models/hotel_details_dto.dart';
import 'package:wanderstay/features/stay_detail/data/repositories/stay_detail_repository_impl.dart';
import 'package:wanderstay/features/stay_detail/domain/entities/stay_details.dart';

class _MockBookingRemoteDataSource extends Mock
    implements BookingRemoteDataSource {}

void main() {
  late Directory tempDir;
  late JsonCacheService jsonCache;
  late ExploreCacheDataSource cacheDataSource;
  late _MockBookingRemoteDataSource mockRemote;
  late StayDetailRepositoryImpl repository;
  late Map<String, dynamic> realGetHotelDetailsJson;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    realGetHotelDetailsJson = jsonDecode(
      File('rapidAPIJson/getHotelDetails.json').readAsStringSync(),
    ) as Map<String, dynamic>;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('stay_detail_repo_test_');
    jsonCache = JsonCacheService(directoryProvider: () async => tempDir);
    cacheDataSource = ExploreCacheDataSource(jsonCache);
    mockRemote = _MockBookingRemoteDataSource();
    repository = StayDetailRepositoryImpl(
      remoteDataSource: mockRemote,
      cacheDataSource: cacheDataSource,
      enableBundledCacheFallback: false,
    );
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('HotelDetailsDto & StayDetailRepositoryImpl.getHotelDetails', () {
    final DateTime arrival = DateTime(2026, 12, 20);
    final DateTime departure = DateTime(2026, 12, 23);

    test(
      'findMatchingPayload matches single-object & multi-entry list JSON by hotel_id',
      () {
        final Map<String, dynamic>? singleMatch =
            HotelDetailsDto.findMatchingPayload(
          realGetHotelDetailsJson,
          hotelId: '191605',
        );
        expect(singleMatch, isNotNull);
        final StayDetails? parsed = HotelDetailsDto(
          singleMatch!['data'] as Map<String, dynamic>,
        ).toDomainOrNull(requestedNights: 3);
        expect(parsed, isNotNull);
        expect(parsed!.hotelId, '191605');
        expect(parsed.name, 'Novotel Mumbai Juhu Beach');
        expect(parsed.photoUrls.length, 4);
        expect(parsed.rooms, isNotEmpty);

        final List<dynamic> listWrapper = <dynamic>[
          <String, dynamic>{
            'data': <String, dynamic>{'hotel_id': 999},
          },
          realGetHotelDetailsJson,
        ];
        expect(
          HotelDetailsDto.findMatchingPayload(listWrapper, hotelId: '191605'),
          isNotNull,
        );
        expect(
          HotelDetailsDto.findMatchingPayload(listWrapper, hotelId: '461464'),
          isNull,
        );
      },
    );

    test(
      'getHotelDetails loads matched bundled hotel_id when useCache is true and throws StayDetailsUnavailableException when missing',
      () async {
        final StayDetailRepositoryImpl bundledRepo = StayDetailRepositoryImpl(
          remoteDataSource: mockRemote,
          cacheDataSource: cacheDataSource,
          enableBundledCacheFallback: true,
        );

        final ExploreFeedResult<StayDetails> hit =
            await bundledRepo.getHotelDetails(
          hotelId: '191605',
          arrivalDate: arrival,
          departureDate: departure,
          adults: 2,
          roomQty: 1,
          useCache: true,
        );
        expect(hit.isFromCache, isTrue);
        expect(hit.items.single.hotelId, '191605');
        expect(hit.items.single.name, 'Novotel Mumbai Juhu Beach');

        await expectLater(
          () => bundledRepo.getHotelDetails(
            hotelId: '461464',
            arrivalDate: arrival,
            departureDate: departure,
            useCache: true,
          ),
          throwsA(isA<StayDetailsUnavailableException>()),
        );

        verifyNever(
          () => mockRemote.getHotelDetails(
            hotelId: any(named: 'hotelId'),
            arrivalDate: any(named: 'arrivalDate'),
            departureDate: any(named: 'departureDate'),
            adults: any(named: 'adults'),
            roomQty: any(named: 'roomQty'),
          ),
        );
      },
    );

    test(
      'getHotelDetails calls live remote API when useCache is false, writes cache, and hits cache afterward',
      () async {
        when(
          () => mockRemote.getHotelDetails(
            hotelId: '191605',
            arrivalDate: arrival,
            departureDate: departure,
            adults: 2,
            roomQty: 1,
          ),
        ).thenAnswer((_) async => realGetHotelDetailsJson);

        final ExploreFeedResult<StayDetails> live =
            await repository.getHotelDetails(
          hotelId: '191605',
          arrivalDate: arrival,
          departureDate: departure,
          adults: 2,
          roomQty: 1,
          useCache: false,
        );
        expect(live.isFromCache, isFalse);
        expect(live.items.single.hotelId, '191605');

        final ExploreFeedResult<StayDetails> cached =
            await repository.getHotelDetails(
          hotelId: '191605',
          arrivalDate: arrival,
          departureDate: departure,
          adults: 2,
          roomQty: 1,
          useCache: true,
        );
        expect(cached.isFromCache, isTrue);
        expect(cached.items.single.name, 'Novotel Mumbai Juhu Beach');

        verify(
          () => mockRemote.getHotelDetails(
            hotelId: '191605',
            arrivalDate: arrival,
            departureDate: departure,
            adults: 2,
            roomQty: 1,
          ),
        ).called(1);
      },
    );
  });
}
