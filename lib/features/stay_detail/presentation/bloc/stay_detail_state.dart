import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/stay_detail/domain/entities/stay_details.dart';

/// Immutable presentation state managed by `StayDetailBloc`.
final class StayDetailState extends Equatable {
  /// Creates a [StayDetailState].
  const StayDetailState({
    required this.arrivalDate,
    required this.departureDate,
    this.stayId = '',
    this.adults = 1,
    this.roomQty = 1,
    this.status = StayDetailStatus.initial,
    this.previewListing,
    this.details,
    this.isFromCache = false,
    this.errorKey,
    this.rateLimitRetryAfterSeconds,
  });

  /// Target Booking.com `hotel_id`.
  final String stayId;

  /// Check-in date passed to `getHotelDetails`.
  final DateTime arrivalDate;

  /// Check-out date passed to `getHotelDetails`.
  final DateTime departureDate;

  /// Adult guest count passed to `getHotelDetails`.
  final int adults;

  /// Room count passed to `getHotelDetails`.
  final int roomQty;

  /// Current lifecycle phase (`initial`, `loading`, `loaded`, `unavailable`, `failure`).
  final StayDetailStatus status;

  /// Optional list-card preview displayed immediately in the header while loading.
  final StayListing? previewListing;

  /// Loaded detailed property model when [status] is [StayDetailStatus.loaded].
  final StayDetails? details;

  /// `true` when loaded from local/bundled JSON cache.
  final bool isFromCache;

  /// Typed error classification when [status] is [StayDetailStatus.failure] or
  /// [StayDetailStatus.unavailable].
  final ExploreErrorKey? errorKey;

  /// Server `Retry-After` cooldown seconds for HTTP 429 rate-limit errors.
  final int? rateLimitRetryAfterSeconds;

  /// Number of nights covered by [arrivalDate] and [departureDate] (`>= 1`).
  int get nights {
    final int diff = departureDate.difference(arrivalDate).inDays;
    return diff < 1 ? 1 : diff;
  }

  /// Effective title shown in the app bar across loading/unavailable/loaded states.
  String? get displayTitle => details?.name ?? previewListing?.name;

  /// Returns an updated immutable copy of [StayDetailState].
  StayDetailState copyWith({
    String? stayId,
    DateTime? arrivalDate,
    DateTime? departureDate,
    int? adults,
    int? roomQty,
    StayDetailStatus? status,
    StayListing? previewListing,
    StayDetails? details,
    bool? isFromCache,
    ExploreErrorKey? errorKey,
    bool clearError = false,
    int? rateLimitRetryAfterSeconds,
    bool clearRateLimitRetryAfter = false,
  }) {
    return StayDetailState(
      stayId: stayId ?? this.stayId,
      arrivalDate: arrivalDate ?? this.arrivalDate,
      departureDate: departureDate ?? this.departureDate,
      adults: adults ?? this.adults,
      roomQty: roomQty ?? this.roomQty,
      status: status ?? this.status,
      previewListing: previewListing ?? this.previewListing,
      details: details ?? this.details,
      isFromCache: isFromCache ?? this.isFromCache,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
      rateLimitRetryAfterSeconds: clearRateLimitRetryAfter
          ? null
          : (rateLimitRetryAfterSeconds ?? this.rateLimitRetryAfterSeconds),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        stayId,
        arrivalDate,
        departureDate,
        adults,
        roomQty,
        status,
        previewListing,
        details,
        isFromCache,
        errorKey,
        rateLimitRetryAfterSeconds,
      ];
}
