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

  HomeHotelRepository(this._dio);

  @override
  Future<HotelDestinationEntity> searchHotelDestinations({
    required String destinationQuery,
  }) async {
    final query = destinationQuery.trim();

    final rapidApiKey = AppSecrets.bookingComRapidApiKey;
    if (rapidApiKey.isEmpty) {
      // The key is injected at build time, so we fail fast when it is missing.
      throw const NetworkFailure();
    }

    try {
      final headers = <String, dynamic>{
        'X-RapidAPI-Key': rapidApiKey,
        'X-RapidAPI-Host': ApiEndPoints.rapidApiHost,
      };

      developer.log(
        'Resolving Booking.com destination for "$query"',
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

      developer.log(
        'Fetched ${dto.data.length} Booking.com destinations for "$query"',
        name: 'BookingComHomeRepository',
      );
      return dto.toEntity();
    } on DioException catch (e, stackTrace) {
      developer.log(
        'Booking.com request failed',
        name: 'BookingComHomeRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw const NetworkFailure();
    } catch (e, stackTrace) {
      developer.log(
        'Unexpected Booking.com parsing failure',
        name: 'BookingComHomeRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw const DiscoveryFailure(AppLocale.bookingServiceUnavailable);
    }
  }
}
