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

part 'home_state.dart';

/// Cubit managing the Home Screen's stay discovery state.
///
/// The cubit keeps the current destination query in memory so the user can
/// refresh the active search without retyping the same place.
class HomeCubit extends Cubit<HomeState> {
  final HomeRepository _homeRepository;
  final LocalStorageService _storageService;
  final DeviceLocationService _locationService;

  HomeCubit({
    required HomeRepository homeRepository,
    required LocalStorageService storageService,
    required DeviceLocationService locationService,
  })  : _homeRepository = homeRepository,
        _storageService = storageService,
        _locationService = locationService,
        super(HomeInitial());

  /// Loads the featured destination so the HomePage shows results immediately.
  Future<void> loadFeaturedStays() async {
    final storedQuery = _storageService.defaultHomeSearchQuery;
 
    // If no stored query exists, it means the user hasn't gone through
    // the location flow yet. Pause and ask for permission via UI.
    if (storedQuery == null || storedQuery.trim().isEmpty) {
      emit(HomeLocationRequested());
      return;
    }
 
    await _searchWithQuery(storedQuery);
  }

  /// Triggered after the user acknowledges the location rationale dialog.
  Future<void> proceedWithLocation() async {
    // Show loading spinner underneath the OS permission dialog
    emit(HomeLoading(AppConstants.fallbackCountry));
    
    final resolvedCountry = await _locationService.getCurrentLocation();

    // await _storageService.setDefaultHomeSearchQuery(query);
    developer.log('Location query resolved to: ${resolvedCountry?.trim() ?? AppConstants.fallbackCountry}', name: 'HomeCubit');
    
    await _searchWithQuery(resolvedCountry);
  }

  /// Initiates a search for stays in the given destination query.
  Future<void> searchHotelsRequested(String cityCode) async {
    final query =  cityCode.trim();
    await _searchWithQuery(query);
  }

  /// Re-runs the current search query, which powers pull-to-refresh.
  Future<void> refreshCurrentSearch() async {
    await _searchWithQuery('');
  }

  Future<void> _searchWithQuery(String? searchQuery) async {

    final query = (searchQuery == null || searchQuery.trim().isEmpty)
        ? AppConstants.fallbackCountry
        : searchQuery.trim();

    emit(HomeLoading(query));
    try {

      final destinationResult = await _homeRepository.searchHotelDestinations(
        destinationQuery: query,
      );

      if (!destinationResult.apiStatus) {
        developer.log(
          'API returned false status: ${destinationResult.apiMessage}',
          name: 'HomeCubit',
        );
        emit(HomeFailure(destinationResult.apiMessage, query));
      } else if (destinationResult.destinations.isEmpty) {
        developer.log(
          'Stay search returned empty for query: $query',
          name: 'HomeCubit',
        );
        emit(HomeFailure(AppLocale.noStaysFound, query));
      } else {
        developer.log(
          'Stay search successful. Found ${destinationResult.destinations.length} offers for $query',
          name: 'HomeCubit',
        );
        emit(HomeLoaded(destinationResult.destinations, query));
      }
    } on Failure catch (e) {
      developer.log(
        'Stay search failed due to Failure',
        name: 'HomeCubit',
        error: e,
      );
      emit(HomeFailure(e.messageKey, query));
    } catch (e, stackTrace) {
      developer.log(
        'Unexpected failure during search',
        name: 'HomeCubit',
        error: e,
        stackTrace: stackTrace,
      );
      emit(HomeFailure(AppLocale.bookingServiceUnavailable, query));
    }
  }
}
