import 'dart:developer' as developer;
import 'package:dio/dio.dart';

import '../../../../core/constants/app_secrets.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/network/wanderstay_end_points.dart';
import '../../domain/entities/hotel_search_entity.dart';
import '../../domain/repositories/hotel_search_repository.dart';
import '../models/hotel_search_model.dart';

/// Concrete implementation of [HotelSearchRepository].
///
/// Fetches real hotel data from the RapidAPI Booking.com endpoints, with a built-in
/// mock branch for development bypassing actual network calls.
class HotelSearchRepositoryImpl implements HotelSearchRepository {
  final Dio _dio;

  static const bool _useMockData = true;

  static const Map<String, dynamic> _mockJsonResponse = {
    "status": true,
    "message": "Success",
    "timestamp": 1698331801126,
    "data": {
      "hotels": [
        {
          "accessibilityLabel": "The Taj Mahal Tower, Mumbai. 5 out of 5 stars. 9.0 Superb 4887 reviews. Colaba • 11 miles from centre Travel Sustainable This property has free cots available. 1 bed. 24190 INR. Includes taxes and charges. Free cancellation.",
          "property": {
            "reviewScoreWord": "Superb",
            "accuratePropertyClass": 5,
            "reviewCount": 4887,
            "ufi": -2092174,
            "isPreferred": true,
            "isFirstPage": true,
            "checkin": {
              "untilTime": "00:00",
              "fromTime": "14:00"
            },
            "qualityClass": 0,
            "rankingPosition": 0,
            "reviewScore": 9.0,
            "countryCode": "in",
            "propertyClass": 5,
            "photoUrls": [
              "https://cf.bstatic.com/xdata/images/hotel/square60/31204963.jpg?k=90c11832231c37a814e9631123bd28820e8ad8cd983b78ad529ea139791653d1&o="
            ],
            "checkoutDate": "2023-11-22",
            "position": 0,
            "latitude": 18.9215006738599,
            "checkout": {
              "fromTime": "00:00",
              "untilTime": "12:00"
            },
            "priceBreakdown": {
              "benefitBadges": [],
              "grossPrice": {
                "currency": "INR",
                "value": 24190.0001466274
              },
              "taxExceptions": []
            },
            "optOutFromGalleryChanges": 0,
            "wishlistName": "Mumbai",
            "blockIds": [
              "7471708_158036154_2_42_0"
            ],
            "currency": "INR",
            "checkinDate": "2023-11-21",
            "id": 74717,
            "mainPhotoId": 31204963,
            "name": "The Taj Mahal Tower, Mumbai",
            "longitude": 72.8332896530628
          }
        }
      ],
      "meta": [
        {
          "title": "393 properties"
        }
      ]
    }
  };

  HotelSearchRepositoryImpl(this._dio);

  /// Initiates the hotel search network call (or mock override) mapping 
  /// query parameters into the required API format and returning the mapped domain entity.
  @override
  Future<BookingHotelEntity> searchHotels({
    required String destId,
    required String searchType,
    int adults = 1,
    String childrenAge = '0,17',
    int roomQty = 1,
    int pageNumber = 1,
    String units = 'metric',
    String temperatureUnit = 'c',
    String languageCode = 'en-us',
    String currencyCode = 'AED',
    String location = 'US',
  }) async {
    final queryParameters = <String, dynamic>{
      'dest_id': destId,
      'search_type': searchType,
      'adults': adults,
      'children_age': childrenAge,
      'room_qty': roomQty,
      'page_number': pageNumber,
      'units': units,
      'temperature_unit': temperatureUnit,
      'languagecode': languageCode,
      'currency_code': currencyCode,
      'location': location,
    };

    // ─────────────────────────────────────────────────────────────────────────
    // BRANCH A: Local Mock Response for Development Stage
    // ─────────────────────────────────────────────────────────────────────────
    if (_useMockData) {
      try {
        developer.log(
          '--> API REQUEST (MOCK): GET ${ApiEndPoints.searchHotelsEndpoint}\n'
          'Query Params: $queryParameters',
          name: 'HotelSearchRepositoryImpl',
        );

        // Simulate network delay
        await Future.delayed(const Duration(seconds: 2));

        final dto = HotelSearchResponseDTO.fromJson(_mockJsonResponse);

        developer.log(
          '<-- API RESPONSE SUCCESS (Mock Response): true\n'
          'Data: $_mockJsonResponse',
          name: 'HotelSearchRepositoryImpl',
        );

        return dto.toEntity();
      } catch (e, stackTrace) {
        developer.log(
          'Unexpected mock parsing failure',
          name: 'HotelSearchRepositoryImpl',
          error: e,
          stackTrace: stackTrace,
        );
        throw const DiscoveryFailure(AppLocale.bookingServiceUnavailable);
      }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // BRANCH B: Real Production RapidAPI Booking.com Request
    // ─────────────────────────────────────────────────────────────────────────
    final rapidApiKey = AppSecrets.bookingComRapidApiKey;
    if (rapidApiKey.isEmpty) {
      throw const NetworkFailure();
    }

    try {
      final headers = <String, dynamic>{
        'X-RapidAPI-Key': rapidApiKey,
        'X-RapidAPI-Host': ApiEndPoints.rapidApiHost,
      };

      developer.log(
        '--> API REQUEST: GET ${ApiEndPoints.searchHotelsEndpoint}\n'
        'Query Params: $queryParameters',
        name: 'HotelSearchRepositoryImpl',
      );

      final response = await _dio.get(
        ApiEndPoints.searchHotelsEndpoint,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );

      final dto = HotelSearchResponseDTO.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );

      if (dto.status) {
        developer.log(
          '<-- API RESPONSE SUCCESS: true\n'
          'Data: ${response.data}',
          name: 'HotelSearchRepositoryImpl',
        );
      }

      return dto.toEntity();
    } on DioException catch (e, stackTrace) {
      developer.log(
        'Booking.com hotels search request failed',
        name: 'HotelSearchRepositoryImpl',
        error: e,
        stackTrace: stackTrace,
      );
      throw const NetworkFailure();
    } catch (e, stackTrace) {
      developer.log(
        'Unexpected Booking.com hotels parsing failure',
        name: 'HotelSearchRepositoryImpl',
        error: e,
        stackTrace: stackTrace,
      );
      throw const DiscoveryFailure(AppLocale.bookingServiceUnavailable);
    }
  }
}
