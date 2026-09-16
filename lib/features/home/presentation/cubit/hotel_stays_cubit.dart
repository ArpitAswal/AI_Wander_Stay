import 'dart:developer' as developer;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wander_stay/features/home/domain/entities/hotel_search_entity.dart';
import 'package:wander_stay/features/home/domain/models/stay_filters_model.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/localization/app_locale.dart';
import '../../domain/repositories/hotel_search_repository.dart';
import 'hotel_stays_state.dart';

/// Manages the state for fetching and displaying hotel stays for a given destination.
///
/// Communicates with the [HotelSearchRepository] to request data and emits
/// [HotelStaysLoading], [HotelStaysLoaded], or [HotelStaysFailure] accordingly.
class HotelStaysCubit extends Cubit<HotelStaysState> {
  final HotelSearchRepository _repository;

  HotelStaysCubit({required HotelSearchRepository repository})
    : _repository = repository,
      super(HotelStaysInitial());

  /// Fetches hotel stays for [destId]/[searchType] with the given [filters].
  ///
  /// [localeCode] is the current app language code ('en', 'hi') and is used
  /// to automatically resolve the correct [LocaleApiConfig] (language + currency).
  /// Includes robust try/catch/finally logging per `agents.md` guidelines.
  Future<void> loadStay({
    required String destId,
    required String searchType,
    required String localeCode,
    StayFiltersModel filters = const StayFiltersModel(),
  }) async {
    developer.log(
      'Loading stays for destId: $destId, searchType: $searchType, '
      'locale: $localeCode, adults: ${filters.adults}, rooms: ${filters.roomQty}, '
      'priceMin: ${filters.priceMin}, priceMax: ${filters.priceMax}',
      name: 'HotelStaysCubit',
    );
    emit(HotelStaysLoading());

    // Resolve default dates when not supplied by the user.
    final now = DateTime.now();
    final defaultArrival =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${(now.day + 1).toString().padLeft(2, '0')}';
    final defaultDeparture =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${(now.day + 2).toString().padLeft(2, '0')}';

    // Derive API language + currency from the active locale.
    final localeConfig = LocaleApiConfig.fromLocale(localeCode);

    try {
      final BookingHotelEntity stays = await _repository.searchHotels(
        destId: destId,
        searchType: searchType,
        arrivalDate: filters.arrivalDate ?? defaultArrival,
        departureDate: filters.departureDate ?? defaultDeparture,
        adults: filters.adults,
        roomQty: filters.roomQty,
        languageCode: localeConfig.languageCode,
        currencyCode: localeConfig.currencyCode,
        priceMin: filters.priceMin,
        priceMax: filters.priceMax,
      );

      if (!stays.apiStatus) {
        developer.log(
          'API returned false status: ${stays.apiMessage}',
          name: 'HotelStaysCubit',
        );
        emit(HotelStaysFailure(stays.apiMessage));
      } else if (stays.hotels.isEmpty) {
        developer.log(
          'Stay search returned empty for query: $destId',
          name: 'HotelStaysCubit',
        );
        emit(HotelStaysFailure(AppLocale.noStaysFound));
      } else {
        developer.log(
          'Successfully loaded ${stays.hotels.length} stays.',
          name: 'HotelStaysCubit',
        );
        emit(HotelStaysLoaded(stays.hotels));
      }
    } on Failure catch (e) {
      developer.log(
        'Hotel Stay search failed due to Failure',
        name: 'HotelStaysCubit',
        error: e,
      );
      emit(HotelStaysFailure(e.messageKey));
    } catch (e, stackTrace) {
      developer.log(
        'Failed to load hotel stays',
        name: 'HotelStaysCubit',
        error: e,
        stackTrace: stackTrace,
      );
      emit(HotelStaysFailure(AppLocale.bookingServiceUnavailable));
    } finally {
      developer.log('Completed loadStay operation', name: 'HotelStaysCubit');
    }
  }
}
