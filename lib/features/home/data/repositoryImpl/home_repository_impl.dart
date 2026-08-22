import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import '../../../../core/constants/app_secrets.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/network/wanderstay_end_points.dart';
import '../../domain/entities/hotel_destination_entity.dart';
import '../../domain/repositories/home_repository.dart';
import '../models/hotel_destination_model.dart';

/// Booking.com implementation for the Home discovery feed.
///
/// The repository first resolves the user's free-text query into a Booking.com
/// destination ID, then fetches the matching stay list for the requested date
/// window. This mirrors the old two-step Amadeus flow but uses RapidAPI now.
class HomeHotelRepository implements HomeRepository {
  final Dio _dio;

  /// Local static mock JSON data matching the Booking.com search response structure.
  static const Map<String, dynamic> _mockJsonResponse = {
    "status": true,
    "message": "Success",
    "timestamp": 1698310086738,
    "data": [
      {
        "dest_type": "district",
        "cc1": "us",
        "city_name": "New York",
        "label": "Manhattan, New York, New York State, United States",
        "longitude": -73.970894,
        "latitude": 40.776115,
        "type": "di",
        "region": "New York State",
        "city_ufi": 20088325,
        "name": "Manhattan",
        "roundtrip": "GgEwIAAoATICZW46A21hbkAASgBQAA==",
        "country": "United States",
        "image_url":
            "https://cf.bstatic.com/xdata/images/district/150x150/37931.jpg?k=aaab7e2d310b7db8e7ea0752b451880c93d664bb538331f843810ce6f1a37a82&o=",
        "dest_id": "929",
        "nr_hotels": 568,
        "lc": "en",
        "hotels": 568,
      },
      {
        "dest_id": "-2437894",
        "nr_hotels": 4798,
        "country": "Philippines",
        "image_url":
            "https://cf.bstatic.com/xdata/images/city/150x150/685726.jpg?k=25b602b90c38b13fe9e858b62a9bbd3c773bf459b16e84b26642a8a056c9f524&o=",
        "hotels": 4798,
        "lc": "en",
        "city_ufi": null,
        "type": "ci",
        "region": "Luzon",
        "roundtrip": "GgEwIAEoATICZW46A21hbkAASgBQAA==",
        "name": "Manila",
        "longitude": 120.98368,
        "latitude": 14.5967655,
        "cc1": "ph",
        "dest_type": "city",
        "label": "Manila, Luzon, Philippines",
        "city_name": "Manila",
      },
      {
        "label": "Manchester, New Hampshire, United States",
        "city_name": "Manchester",
        "cc1": "us",
        "dest_type": "city",
        "latitude": 42.9956,
        "longitude": -71.4553,
        "roundtrip": "GgEwIAIoATICZW46A21hbkAASgBQAA==",
        "name": "Manchester",
        "city_ufi": null,
        "type": "ci",
        "region": "New Hampshire",
        "hotels": 21,
        "lc": "en",
        "nr_hotels": 21,
        "dest_id": "20079942",
        "country": "United States",
        "image_url":
            "https://cf.bstatic.com/xdata/images/city/150x150/957300.jpg?k=6c15d9e11351e7f2206489fdfa50308dc8f248aec7c3f378e73ea5cab182a5f6&o=",
      },
      {
        "cc1": "gb",
        "dest_type": "city",
        "label": "Manchester, Greater Manchester, United Kingdom",
        "city_name": "Manchester",
        "longitude": -2.23615,
        "latitude": 53.4812,
        "city_ufi": null,
        "region": "Greater Manchester",
        "type": "ci",
        "roundtrip": "GgEwIAMoATICZW46A21hbkAASgBQAA==",
        "name": "Manchester",
        "dest_id": "-2602512",
        "nr_hotels": 1087,
        "image_url":
            "https://cf.bstatic.com/xdata/images/city/150x150/976977.jpg?k=8d13c94917fa00569d115c9123c7b5789ad41f7383b6fad32a1bda8e215e8936&o=",
        "country": "United Kingdom",
        "hotels": 1087,
        "lc": "en",
      },
      {
        "hotels": 208,
        "lc": "en",
        "nr_hotels": 208,
        "dest_id": "1077",
        "image_url":
            "https://cf.bstatic.com/xdata/images/district/150x150/56351.jpg?k=81acc465a1c7b3a58b068901ae18dd157da72b472a9753515b9801dfa1c1f832&o=",
        "country": "United Kingdom",
        "roundtrip": "GgEwIAQoATICZW46A21hbkAASgBQAA==",
        "name": "Manchester City Centre",
        "city_ufi": -2602512,
        "region": "Greater Manchester",
        "type": "di",
        "latitude": 53.47925,
        "longitude": -2.241755,
        "label":
            "Manchester City Centre, Manchester, Greater Manchester, United Kingdom",
        "city_name": "Manchester",
        "cc1": "gb",
        "dest_type": "district",
      },
    ],
  };

  /// Boolean toggle configuration to switch between local mock data and real RapidAPI requests.
  static const bool _useMockData = true;

  HomeHotelRepository(this._dio);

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
        await Future.delayed(const Duration(milliseconds: 600));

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
