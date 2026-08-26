import 'dart:convert';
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

  static final Map<String, dynamic> _mockJsonResponse =
      jsonDecode(r'''
{
  "status": true,
  "message": "Success",
  "timestamp": 1698331801126,
  "data": {
    "hotels": [
      {
        "accessibilityLabel": "The Taj Mahal Tower, Mumbai. Colaba • 11 miles from centre Travel Sustainable. This property has free cots available. Free cancellation.",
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
          "reviewScore": 9,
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
      },
      {
        "accessibilityLabel": "Sunset Heaven.\nPowai • 4 miles from centre.\n 495.1 ft² : 2 beds • 1 bedroom • 1 living room • 2 bathrooms.\nOriginal price 9086 INR. Current price 7330 INR..\nIncludes taxes and charges.\nFree cancellation.\nNo prepayment needed.",
        "property": {
          "ufi": -2092174,
          "reviewCount": 0,
          "reviewScoreWord": "",
          "accuratePropertyClass": 0,
          "rankingPosition": 1,
          "propertyClass": 0,
          "countryCode": "in",
          "reviewScore": 0,
          "checkin": {
            "fromTime": "14:00",
            "untilTime": "00:00"
          },
          "isFirstPage": true,
          "qualityClass": 0,
          "latitude": 19.1200589,
          "checkout": {
            "untilTime": "11:00",
            "fromTime": "11:00"
          },
          "position": 1,
          "photoUrls": [
            "https://cf.bstatic.com/xdata/images/hotel/square60/492673163.jpg?k=630d18165ec29ed9b94030c94d8c505a99027c1abdeaf1589ee857c59ef060df&o="
          ],
          "checkoutDate": "2023-11-22",
          "wishlistName": "Mumbai",
          "blockIds": [
            "1077565801_380345253_4_0_0"
          ],
          "optOutFromGalleryChanges": 0,
          "priceBreakdown": {
            "strikethroughPrice": {
              "value": 9086.00005507469,
              "currency": "INR"
            },
            "taxExceptions": [],
            "benefitBadges": [],
            "grossPrice": {
              "value": 7330.39998244494,
              "currency": "INR"
            }
          },
          "mainPhotoId": 492673163,
          "name": "Sunset Heaven",
          "longitude": 72.9171316,
          "checkinDate": "2023-11-21",
          "currency": "INR",
          "id": 10775658
        }
      },
      {
        "accessibilityLabel": "La Terra Cosy Studio Service Apartment.\n4 out of 5 for property rating.\nWestern Suburbs • 9 miles from centre.\n 2,691 ft² : 1 bed • 1 bedroom • 1 bathroom.\n3326 INR.\nIncludes taxes and charges.",
        "property": {
          "reviewScoreWord": "",
          "accuratePropertyClass": 0,
          "ufi": -2092174,
          "reviewCount": 0,
          "checkin": {
            "fromTime": "13:00",
            "untilTime": "23:30"
          },
          "isFirstPage": true,
          "qualityClass": 4,
          "rankingPosition": 2,
          "propertyClass": 0,
          "countryCode": "in",
          "reviewScore": 0,
          "position": 2,
          "photoUrls": [
            "https://cf.bstatic.com/xdata/images/hotel/square60/495003037.jpg?k=937caa5f5495a97fe8fc464131d6d7dafb0b8d8897a5ff5511fa99dcd136fdfa&o="
          ],
          "checkoutDate": "2023-11-22",
          "checkout": {
            "fromTime": "07:00",
            "untilTime": "11:00"
          },
          "latitude": 19.198281317507,
          "checkinDate": "2023-11-21",
          "currency": "INR",
          "id": 9972500,
          "mainPhotoId": 495003037,
          "name": "La Terra Cosy Studio Service Apartment",
          "longitude": 72.85712434938,
          "priceBreakdown": {
            "benefitBadges": [],
            "grossPrice": {
              "currency": "INR",
              "value": 3326.39999203384
            },
            "taxExceptions": []
          },
          "blockIds": [
            "997250001_372587785_3_1_0"
          ],
          "wishlistName": "Mumbai",
          "optOutFromGalleryChanges": 0
        }
      },
      {
        "accessibilityLabel": "Novotel Mumbai Juhu Beach.\n5 out of 5 stars.\n6.8 Pleasant 2341 reviews.\nJuhu • 4.1 miles from centre\nBeachfront\nTravel Sustainable\nThis property has free cots available.\n Hotel room : 2 beds.\n15340 INR.\nIncludes taxes and charges.\nFree cancellation.\nNo prepayment needed.",
        "property": {
          "accuratePropertyClass": 5,
          "reviewScoreWord": "Pleasant",
          "ufi": -2092174,
          "reviewCount": 2341,
          "qualityClass": 0,
          "checkin": {
            "untilTime": "00:00",
            "fromTime": "15:00"
          },
          "isFirstPage": true,
          "reviewScore": 6.8,
          "propertyClass": 5,
          "countryCode": "in",
          "rankingPosition": 3,
          "position": 3,
          "checkoutDate": "2023-11-22",
          "photoUrls": [
            "https://cf.bstatic.com/xdata/images/hotel/square60/252005217.jpg?k=9d4ae263d055f30dd78158dbf2f6c34900e5c9078b1a545caa28a3c8466b6a69&o="
          ],
          "checkout": {
            "untilTime": "12:00",
            "fromTime": "00:00"
          },
          "latitude": 19.1085017376187,
          "priceBreakdown": {
            "taxExceptions": [],
            "benefitBadges": [],
            "grossPrice": {
              "value": 15340.0000929832,
              "currency": "INR"
            }
          },
          "wishlistName": "Mumbai",
          "blockIds": [
            "19160501_95454962_2_34_0"
          ],
          "optOutFromGalleryChanges": 0,
          "id": 191605,
          "currency": "INR",
          "checkinDate": "2023-11-21",
          "name": "Novotel Mumbai Juhu Beach",
          "longitude": 72.8243981301785,
          "mainPhotoId": 252005217
        }
      },
      {
        "accessibilityLabel": "Taj Santacruz.\n5 out of 5 stars.\n8.8 Fabulous 3479 reviews.\n1.9 miles from centre\n1.7 miles from beach\nTravel Sustainable.\n1 bed.\n23600 INR.\nIncludes taxes and charges.\nFree cancellation.",
        "property": {
          "photoUrls": [
            "https://cf.bstatic.com/xdata/images/hotel/square60/125011716.jpg?k=a11b2cf7938b3214652ec26dbe0a51850850e41270bf9a43e986e3d3de848748&o="
          ],
          "checkoutDate": "2023-11-22",
          "position": 4,
          "checkout": {
            "untilTime": "12:00",
            "fromTime": "00:00"
          },
          "latitude": 19.0921868701275,
          "priceBreakdown": {
            "grossPrice": {
              "currency": "INR",
              "value": 23600.0001430511
            },
            "benefitBadges": [],
            "taxExceptions": []
          },
          "optOutFromGalleryChanges": 0,
          "wishlistName": "Mumbai",
          "blockIds": [
            "154823717_373397689_2_34_0"
          ],
          "id": 1548237,
          "currency": "INR",
          "checkinDate": "2023-11-21",
          "name": "Taj Santacruz",
          "longitude": 72.853407561779,
          "mainPhotoId": 125011716,
          "accuratePropertyClass": 5,
          "reviewScoreWord": "Fabulous",
          "isPreferred": true,
          "reviewCount": 3479,
          "ufi": -2092174,
          "qualityClass": 0,
          "isFirstPage": true,
          "checkin": {
            "fromTime": "14:00",
            "untilTime": "00:00"
          },
          "reviewScore": 8.8,
          "propertyClass": 5,
          "countryCode": "in",
          "rankingPosition": 4
        }
      },
      {
        "accessibilityLabel": "Trident Nariman Point.\n5 out of 5 stars.\n8.8 Fabulous 4000 reviews.\nIn city centre\n1.8 miles from beach\nTravel Sustainable.\n Hotel room : 1 bed.\n14603 INR.\nIncludes taxes and charges.",
        "property": {
          "checkoutDate": "2023-11-22",
          "photoUrls": [
            "https://cf.bstatic.com/xdata/images/hotel/square60/32810813.jpg?k=7b5f861c6aad4e51ef13e55c8b68ac945cebdf77aeca84d9c2798bb9af46d24d&o="
          ],
          "position": 5,
          "latitude": 18.9276509091609,
          "checkout": {
            "untilTime": "12:00",
            "fromTime": "00:00"
          },
          "id": 78794,
          "checkinDate": "2023-11-21",
          "currency": "INR",
          "name": "Trident Nariman Point",
          "mainPhotoId": 32810813,
          "longitude": 72.8205800056458,
          "priceBreakdown": {
            "taxExceptions": [],
            "benefitBadges": [],
            "grossPrice": {
              "value": 14602.5000885129,
              "currency": "INR"
            }
          },
          "optOutFromGalleryChanges": 0,
          "blockIds": [
            "7879403_88871784_2_2_0"
          ],
          "wishlistName": "Mumbai",
          "accuratePropertyClass": 5,
          "reviewScoreWord": "Fabulous",
          "isPreferred": true,
          "reviewCount": 4000,
          "ufi": -2092174,
          "qualityClass": 0,
          "isFirstPage": true,
          "checkin": {
            "fromTime": "14:00",
            "untilTime": "00:00"
          },
          "propertyClass": 5,
          "reviewScore": 8.8,
          "countryCode": "in",
          "rankingPosition": 5
        }
      }
    ],
    "meta": [
      {
        "title": "393 properties"
      }
    ]
  }
}
''')
          as Map<String, dynamic>;

  HotelSearchRepositoryImpl(this._dio);

  /// Initiates the hotel search network call (or mock override) mapping
  /// query parameters into the required API format and returning the mapped domain entity.
  @override
  Future<BookingHotelEntity> searchHotels({
    required String destId,
    required String searchType,
    required String arrivalDate,
    required String departureDate,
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
      'arrival_date': arrivalDate,
      'departure_date': departureDate,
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
        var entity = dto.toEntity();

        // MOCK FILTER LOGIC:
        // If the user explicitly sets dates (which won't match the auto-generated fallback of "tomorrow"),
        // simulate filtering by dropping half the results.
        final now = DateTime.now();
        final defaultArrival =
            "${now.year}-${now.month.toString().padLeft(2, '0')}-${(now.day + 1).toString().padLeft(2, '0')}";

        if (arrivalDate != defaultArrival && entity.hotels.length > 2) {
          final filteredHotels = entity.hotels
              .where((h) => h.hotelId.hashCode % 2 == 0)
              .toList();
          entity = BookingHotelEntity(
            apiMessage: entity.apiMessage,
            apiStatus: entity.apiStatus,
            apiTimestamp: entity.apiTimestamp,
            hotels: filteredHotels,
            totalProperties: filteredHotels.length.toString(),
          );
        }

        developer.log(
          '<-- API RESPONSE SUCCESS (Mock Response): true\n'
          'Returned ${entity.hotels.length} hotels.',
          name: 'HotelSearchRepositoryImpl',
        );

        return entity;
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
