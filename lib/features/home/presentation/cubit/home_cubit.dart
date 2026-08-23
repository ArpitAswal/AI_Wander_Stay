import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/localization/app_locale.dart';
import 'package:wander_stay/core/services/device_location_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../domain/entities/hotel_destination_entity.dart';
import '../../domain/repositories/home_repository.dart';
import 'package:geolocator/geolocator.dart';

part 'home_state.dart';

/// Cubit managing the Home Screen's stay discovery state.
///
/// The cubit keeps the current destination query in memory so the user can
/// refresh the active search without retyping the same place.
class HomeCubit extends Cubit<HomeState> {
  final HomeRepository _homeRepository;
  final DeviceLocationService _locationService;

  HomeCubit({
    required HomeRepository homeRepository,
    required LocalStorageService storageService,
    required DeviceLocationService locationService,
  }) : _homeRepository = homeRepository,
       _locationService = locationService,
       super(HomeInitial());

  /// Open Device Settings to enable the location permission.
  Future<void> openSetting() async {
    await _locationService.openAppSettings();
  }

  Future<LocationPermission> getPermission() async {
    return await _locationService.checkPermission();
  }

  Future<void> locationServiceEnable() async {
    // emit(HomeLoading(AppConstants.fallbackCountry));
    final enabled = await _locationService.isLocationServiceEnabled();
    if (!enabled) {
      emit(HomeLocationDenied());
      return;
    } else {
      proceedWithLocation();
    }
  }

  /// Triggered after the user acknowledges the location rationale dialog or on app start.
  Future<void> proceedWithLocation() async {
    final (String?, bool) resolvedCountry = await _locationService
        .getCurrentLocation();

    // Set the flag that we are prompting the user

    if (resolvedCountry.$1 == null && resolvedCountry.$2 == false) {
      emit(HomeLocationRequested());
    } else {
      await searchWithQuery('${resolvedCountry.$1} Country');
    }
  }

  Future<void> searchWithQuery(String? searchQuery) async {
    final query = (searchQuery == null || searchQuery.trim().isEmpty)
        ? AppConstants.fallbackCountry
        : searchQuery.trim();
    emit(HomeLoading(query));

    List<HotelDestinationItemEntity>? currentOffers;
    if (state is HomeLoaded) {
      currentOffers = (state as HomeLoaded).offers;
    } else if (state is HomeFailure) {
      currentOffers = (state as HomeFailure).oldOffers;
    } else if (state is HomeLoading) {
      currentOffers = (state as HomeLoading).oldOffers;
    }

    emit(HomeLoading(query, oldOffers: currentOffers));
    try {
      final destinationResult = await _homeRepository.searchHotelDestinations(
        destinationQuery: query,
      );

      if (!destinationResult.apiStatus) {
        developer.log(
          'API returned false status: ${destinationResult.apiMessage}',
          name: 'HomeCubit',
        );
        emit(HomeFailure(destinationResult.apiMessage, query, oldOffers: currentOffers));
      } else if (destinationResult.destinations.isEmpty) {
        developer.log(
          'Stay search returned empty for query: $query',
          name: 'HomeCubit',
        );
        emit(HomeFailure(AppLocale.noStaysFound, query, oldOffers: currentOffers));
      } else {
        developer.log(
          'Stay search successful. Found ${destinationResult.destinations.length} offers for $query',
          name: 'HomeCubit',
        );
        emit(HomeLoaded(destinationResult.destinations));
      }
    } on Failure catch (e) {
      developer.log(
        'Stay search failed due to Failure',
        name: 'HomeCubit',
        error: e,
      );
      emit(HomeFailure(e.messageKey, query, oldOffers: currentOffers));
    } catch (e, stackTrace) {
      developer.log(
        'Unexpected failure during search',
        name: 'HomeCubit',
        error: e,
        stackTrace: stackTrace,
      );
      emit(HomeFailure(AppLocale.bookingServiceUnavailable, query, oldOffers: currentOffers));
    }
  }
}
