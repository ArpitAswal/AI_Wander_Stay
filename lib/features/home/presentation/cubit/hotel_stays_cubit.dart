import 'dart:developer' as developer;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wander_stay/features/home/domain/entities/hotel_search_entity.dart';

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

  /// Fetches hotel stays based on the provided [destId] and [searchType].
  ///
  /// Includes robust try/catch/finally logging per `agents.md` guidelines.
  Future<void> loadStay({
    required String destId,
    required String searchType,
    String? arrivalDate,
    String? departureDate,
  }) async {
    developer.log(
      'Loading stays for destId: $destId, searchType: $searchType',
      name: 'HotelStaysCubit',
    );
    emit(HotelStaysLoading());

    try {
      final now = DateTime.now();
      final defaultArrival =
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${(now.day + 1).toString().padLeft(2, '0')}";
      final defaultDeparture =
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${(now.day + 2).toString().padLeft(2, '0')}";

      final BookingHotelEntity stays = await _repository.searchHotels(
        destId: destId,
        searchType: searchType,
        arrivalDate: arrivalDate ?? defaultArrival,
        departureDate: departureDate ?? defaultDeparture,
      );

      if (!stays.apiStatus) {
        developer.log(
          'API returned false status: ${stays.apiMessage}',
          name: 'HomeCubit',
        );
        emit(HotelStaysFailure(stays.apiMessage));
      } else if (stays.hotels.isEmpty) {
        developer.log(
          'Stay search returned empty for query: $destId',
          name: 'HomeCubit',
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
        name: 'HomeCubit',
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
