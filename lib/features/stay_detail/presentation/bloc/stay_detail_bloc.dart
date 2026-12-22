import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/network/api_exception.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/stay_detail/domain/entities/stay_details.dart';
import 'package:wanderstay/features/stay_detail/domain/repositories/stay_detail_repository.dart';
import 'package:wanderstay/features/stay_detail/presentation/bloc/stay_detail_event.dart';
import 'package:wanderstay/features/stay_detail/presentation/bloc/stay_detail_state.dart';

/// Event-driven [Bloc] orchestrating `/explore/listing/:id` (`Get Hotel Details`)
/// fetches, cache-hit `hotel_id` resolution, unavailable cache fallbacks, and
/// manual retry transitions (`CLAUDE.md` §5).
class StayDetailBloc extends Bloc<StayDetailEvent, StayDetailState> {
  /// Creates a [StayDetailBloc] with injectable [now] for deterministic date tests.
  StayDetailBloc({
    required StayDetailRepository stayDetailRepository,
    DateTime Function()? now,
  })  : _stayDetailRepository = stayDetailRepository,
        super(_createInitialState(now ?? DateTime.now)) {
    on<StayDetailStarted>(_onStarted);
    on<StayDetailRetried>(_onRetried);
    on<StayDetailRoomQtyChanged>(_onRoomQtyChanged);
  }

  final StayDetailRepository _stayDetailRepository;

  static StayDetailState _createInitialState(DateTime Function() now) {
    final DateTime today = now();
    final DateTime cleanToday = DateTime(today.year, today.month, today.day);
    return StayDetailState(
      arrivalDate: cleanToday.add(const Duration(days: 1)),
      departureDate: cleanToday.add(const Duration(days: 4)),
    );
  }

  Future<void> _onStarted(
    StayDetailStarted event,
    Emitter<StayDetailState> emit,
  ) async {
    final DateTime arrival = _cleanDate(event.arrivalDate ?? state.arrivalDate);
    final DateTime rawDeparture =
        _cleanDate(event.departureDate ?? state.departureDate);
    final DateTime departure = rawDeparture.isAfter(arrival)
        ? rawDeparture
        : arrival.add(const Duration(days: 1));
    final int safeAdults = event.adults < 1 ? 1 : event.adults;
    final int safeRooms = event.roomQty < 1 ? 1 : event.roomQty;

    emit(
      state.copyWith(
        stayId: event.stayId.trim(),
        previewListing: event.previewListing,
        arrivalDate: arrival,
        departureDate: departure,
        adults: safeAdults,
        roomQty: safeRooms,
        status: StayDetailStatus.loading,
        clearError: true,
        clearRateLimitRetryAfter: true,
      ),
    );

    await _loadDetails(emit, useCache: AppConstants.useExploreCache);
  }

  Future<void> _onRetried(
    StayDetailRetried event,
    Emitter<StayDetailState> emit,
  ) async {
    if (state.stayId.isEmpty) return;
    emit(
      state.copyWith(
        status: StayDetailStatus.loading,
        clearError: true,
        clearRateLimitRetryAfter: true,
      ),
    );
    await _loadDetails(emit, useCache: AppConstants.useExploreCache);
  }

  Future<void> _loadDetails(
    Emitter<StayDetailState> emit, {
    required bool useCache,
  }) async {
    try {
      final ExploreFeedResult<StayDetails> result =
          await _stayDetailRepository.getHotelDetails(
        hotelId: state.stayId,
        arrivalDate: state.arrivalDate,
        departureDate: state.departureDate,
        adults: state.adults,
        roomQty: state.roomQty,
        previewListing: state.previewListing,
        useCache: useCache,
      );
      if (emit.isDone) return;

      if (result.items.isEmpty) {
        emit(
          state.copyWith(
            status: StayDetailStatus.unavailable,
            errorKey: ExploreErrorKey.detailsUnavailable,
          ),
        );
        return;
      }

      final StayDetails loaded = result.items.first;
      final int maxRooms =
          loaded.availableRooms > 0 ? loaded.availableRooms : 1;
      final int clampedQty = state.roomQty.clamp(1, maxRooms);

      emit(
        state.copyWith(
          status: StayDetailStatus.loaded,
          details: loaded,
          roomQty: clampedQty,
          isFromCache: result.isFromCache,
          clearError: true,
          clearRateLimitRetryAfter: true,
        ),
      );
    } on StayDetailsUnavailableException {
      if (emit.isDone) return;
      // When useCache == true and the tapped hotel_id is absent from cache,
      // expose the dedicated unavailable state rather than a network error.
      emit(
        state.copyWith(
          status: StayDetailStatus.unavailable,
          errorKey: ExploreErrorKey.detailsUnavailable,
        ),
      );
    } catch (err) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          status: StayDetailStatus.failure,
          errorKey: _mapErrorKey(err),
          rateLimitRetryAfterSeconds:
              err is RateLimitApiException ? err.retryAfter?.inSeconds : null,
        ),
      );
    }
  }

  void _onRoomQtyChanged(
    StayDetailRoomQtyChanged event,
    Emitter<StayDetailState> emit,
  ) {
    final StayDetails? details = state.details;
    if (details != null && details.isSoldOut) return;
    final int maxRooms = (details != null && details.availableRooms > 0)
        ? details.availableRooms
        : 1;
    final int clamped = event.roomQty.clamp(1, maxRooms);
    if (clamped == state.roomQty) return;
    emit(state.copyWith(roomQty: clamped));
  }

  static DateTime _cleanDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static ExploreErrorKey _mapErrorKey(Object error) {
    if (error is ApiException) {
      return switch (error) {
        NoConnectionApiException() => ExploreErrorKey.noConnection,
        NetworkTimeoutApiException() => ExploreErrorKey.timeout,
        RateLimitApiException() => ExploreErrorKey.rateLimited,
        MissingApiKeyException() => ExploreErrorKey.missingApiKey,
        UnauthorizedApiException() => ExploreErrorKey.unauthorized,
        ServerApiException() => ExploreErrorKey.serverError,
        StayDetailsUnavailableException() => ExploreErrorKey.detailsUnavailable,
        BadResponseApiException() ||
        CancelledApiException() ||
        UnknownApiException() =>
          ExploreErrorKey.unknown,
      };
    }
    return ExploreErrorKey.unknown;
  }
}
