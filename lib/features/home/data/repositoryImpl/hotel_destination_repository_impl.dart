import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import '../../../../core/constants/app_secrets.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/network/wanderstay_end_points.dart';
import '../../domain/entities/hotel_destination_entity.dart';
import '../../domain/repositories/hotel_destination_repository.dart';
import '../models/hotel_destination_model.dart';

/// Booking.com implementation for the Home discovery feed.
///
/// The repository first resolves the user's free-text query into a Booking.com
/// destination ID, then fetches the matching stay list for the requested date
/// window. This mirrors the old two-step Amadeus flow but uses RapidAPI now.
class HomeHotelDestinationRepositoryImpl
    implements HomeHotelDestinationRepository {
  final Dio _dio;

  /// Local static mock JSON data matching the Booking.com search response structure.
  static const Map<String, dynamic> _mockJsonResponse = {
    "status": true,
    "message": "Success",
    "timestamp": 1698310086738,
    "data": [
      {
        "dest_id": "16490802",
        "search_type": "hotel",
        "roundtrip":
            "GhA0NTUwMzk4NDRhNjEwMTgwIAAoATICZW46DUluZGlhIENvdW50cnlAAEoAUAA=",
        "cc1": "in",
        "country": "India",
        "hotels": 1,
        "city_name": "Gwalior",
        "label": "Countrysidecharm, Gwalior, Madhya Pradesh, India",
        "region": "Madhya Pradesh",
        "type": "ho",
        "city_ufi": -2096956,
        "name": "Countrysidecharm",
        "image_url":
            "https://cf.bstatic.com/xdata/images/hotel/150x150/872524481.jpg?k=86de0f107ec4391e79e7a71bddc5ec08c71e718a61ee6db98fe6a8ebac677cf0&o=",
        "lc": "en",
        "nr_hotels": 1,
        "longitude": 78.22068,
        "dest_type": "hotel",
        "latitude": 26.233522,
      },
      {
        "dest_id": "14340772",
        "search_type": "hotel",
        "longitude": 8.71429,
        "image_url":
            "https://cf.bstatic.com/xdata/images/hotel/150x150/852299012.jpg?k=4f3d671a1e1a77cf8431faeaefbf2a74d0887518374643dfde80d1dab37f8086&o=",
        "nr_hotels": 1,
        "lc": "en",
        "name": "Fico d'India Country View",
        "city_ufi": -114665,
        "dest_type": "hotel",
        "latitude": 40.90902,
        "cc1": "it",
        "roundtrip":
            "GhA0NTUwMzk4NDRhNjEwMTgwIAEoATICZW46DUluZGlhIENvdW50cnlAAEoAUAA=",
        "type": "ho",
        "label": "Fico d'India Country View, Castelsardo, Sardinia, Italy",
        "region": "Sardinia",
        "city_name": "Castelsardo",
        "hotels": 1,
        "country": "Italy",
      },
      {
        "dest_id": "1188584",
        "search_type": "hotel",
        "dest_type": "hotel",
        "latitude": 22.527893,
        "longitude": 88.150894,
        "nr_hotels": 1,
        "image_url":
            "https://cf.bstatic.com/xdata/images/hotel/150x150/37646691.jpg?k=ed6d8b753fcf62d4e375f2cafaf25070ac42d3b3bae704b74965ecd2eac1b696&o=",
        "lc": "en",
        "name": "Country Roads",
        "city_ufi": -2097144,
        "type": "ho",
        "label": "Country Roads, Hāora, West Bengal, India",
        "region": "West Bengal",
        "hotels": 1,
        "city_name": "Hāora",
        "country": "India",
        "cc1": "in",
        "roundtrip":
            "GhA0NTUwMzk4NDRhNjEwMTgwIAIoATICZW46DUluZGlhIENvdW50cnlAAEoAUAA=",
      },
      {
        "dest_id": "246477",
        "search_type": "hotel",
        "dest_type": "hotel",
        "latitude": 28.654055,
        "city_ufi": -2096227,
        "image_url":
            "https://cf.bstatic.com/xdata/images/hotel/150x150/759403775.jpg?k=d0a69925dda4abaec7728a237f4e7fecab5022e4bdfa38dfdd5bc50800efcbe6&o=",
        "nr_hotels": 1,
        "lc": "en",
        "longitude": 77.343544,
        "name": "Country Inn & Suites By Radisson, Sahibabad",
        "country": "India",
        "region": "Uttar Pradesh",
        "label":
            "Country Inn & Suites By Radisson, Sahibabad, Ghaziabad, Uttar Pradesh, India",
        "type": "ho",
        "city_name": "Ghaziabad",
        "hotels": 1,
        "roundtrip":
            "GhA0NTUwMzk4NDRhNjEwMTgwIAMoATICZW46DUluZGlhIENvdW50cnlAAEoAUAA=",
        "cc1": "in",
      },
      {
        "dest_id": "13674139",
        "search_type": "hotel",
        "latitude": 56.306446,
        "dest_type": "hotel",
        "city_ufi": -3207144,
        "name": "18 oaks Private Countryside-palace apartment INDIA",
        "longitude": 24.405771,
        "image_url":
            "https://cf.bstatic.com/xdata/images/hotel/150x150/651562139.jpg?k=3f0ce646b51af365c5abe4605716bbb2d7840d62e2f8793a0a9b29d6fa83d673&o=",
        "lc": "en",
        "nr_hotels": 1,
        "country": "Latvia",
        "hotels": 1,
        "city_name": "Bauska",
        "type": "ho",
        "label":
            "18 oaks Private Countryside-palace apartment INDIA, Bauska, Zemgale, Latvia",
        "region": "Zemgale",
        "roundtrip":
            "GhA0NTUwMzk4NDRhNjEwMTgwIAQoATICZW46DUluZGlhIENvdW50cnlAAEoAUAA=",
        "cc1": "lv",
      },
    ],
  };

  /// Boolean toggle configuration to switch between local mock data and real RapidAPI requests.
  static const bool _useMockData = true;

  HomeHotelDestinationRepositoryImpl(this._dio);

  @override
  Future<HotelDestinationEntity> searchHotelDestinations({
    required String destinationQuery,
  }) async {
    final query = destinationQuery.trim();

    // ─────────────────────────────────────────────────────────────────────────
    // BRANCH A: Local Mock Response for Development Stage
    // ─────────────────────────────────────────────────────────────────────────
    if (_useMockData) {
      try {
        // Log the mock API request details
        developer.log(
          '--> API REQUEST (MOCK): GET ${ApiEndPoints.searchHotelDestinationEndpoint}\n'
          'Query Params: ${{'query': query, 'locale': 'en-us'}}',
          name: 'HomeHotelRepository',
        );

        // Simulate a small network delay for a realistic loading experience in development
        await Future.delayed(const Duration(seconds: 2));
        // throw const NetworkFailure();
        // Filter the mock data list based on query (case-insensitive contains match)
        final List<dynamic> list = _mockJsonResponse['data'] as List<dynamic>;
        final filtered = list.where((dynamic item) {
          final Map<String, dynamic> map = Map<String, dynamic>.from(
            item as Map,
          );
          final name = map['name'].toString().toLowerCase();
          final cityName = map['city_name'].toString().toLowerCase();
          final country = map['country'].toString().toLowerCase();
          final label = map['label'].toString().toLowerCase();
          final q = query.toLowerCase();
          return name.contains(q) ||
              cityName.contains(q) ||
              country.contains(q) ||
              label.contains(q);
        }).toList();

        final mockResponseData = <String, dynamic>{
          'status': true,
          'message': 'Success',
          'timestamp': 1698310086738,
          'data': filtered.isNotEmpty ? filtered : list,
        };

        final dto = HotelDestinationDTO.fromJson(mockResponseData);

        // Log the successful response body details
        if (dto.status && dto.data.isNotEmpty) {
          developer.log(
            '<-- API RESPONSE SUCCESS: true (Mock Response)\n'
            'Data: $mockResponseData',
            name: 'HomeHotelRepository',
          );
        }

        return dto.toEntity();
      } catch (e, stackTrace) {
        // Log unexpected error and throw DiscoveryFailure
        developer.log(
          'Unexpected mock parsing failure',
          name: 'HomeHotelRepository',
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
      // Key injected at build time, fail fast if missing
      throw const NetworkFailure();
    }

    try {
      final headers = <String, dynamic>{
        'X-RapidAPI-Key': rapidApiKey,
        'X-RapidAPI-Host': ApiEndPoints.rapidApiHost,
      };

      // Log request details
      developer.log(
        '--> API REQUEST: GET ${ApiEndPoints.searchHotelDestinationEndpoint}\n'
        'Query Params: ${{'query': query, 'locale': 'en-us'}}',
        name: 'HomeHotelRepository',
      );

      final destinationResponse = await _dio.get(
        ApiEndPoints.searchHotelDestinationEndpoint,
        queryParameters: <String, dynamic>{'query': query, 'locale': 'en-us'},
        options: Options(headers: headers),
      );

      final dto = HotelDestinationDTO.fromJson(
        Map<String, dynamic>.from(destinationResponse.data as Map),
      );

      // Log response body on success
      if (dto.status && dto.data.isNotEmpty) {
        developer.log(
          '<-- API RESPONSE SUCCESS: true\n'
          'Data: ${destinationResponse.data}',
          name: 'HomeHotelRepository',
        );
      }

      return dto.toEntity();
    } on DioException catch (e, stackTrace) {
      // Log request failures
      developer.log(
        'Booking.com request failed',
        name: 'HomeHotelRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw const NetworkFailure();
    } catch (e, stackTrace) {
      // Log unexpected parsing failures
      developer.log(
        'Unexpected Booking.com parsing failure',
        name: 'HomeHotelRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw const DiscoveryFailure(AppLocale.bookingServiceUnavailable);
    }
  }
}
