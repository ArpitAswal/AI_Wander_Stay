import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/features/booking/domain/entities/booking_record.dart';

/// Immutable state managed by the app-wide `TripsCubit`.
final class TripsState extends Equatable {
  /// Creates a [TripsState].
  const TripsState({
    this.bookings = const <BookingRecord>[],
    this.isLoading = false,
    this.isFromCache = false,
    this.hasPendingSync = false,
    this.errorKey,
  });

  /// Combined remote-confirmed and local pending-sync bookings (newest first).
  final List<BookingRecord> bookings;

  /// `true` during initial Firestore/local load for a signed-in user.
  final bool isLoading;

  /// `true` when Firestore served the trips list from offline cache.
  final bool isFromCache;

  /// `true` when at least one paid booking is queued locally for sync.
  final bool hasPendingSync;

  /// Locale-independent cloud sync error classification, if any.
  final AppFirestoreException? errorKey;

  /// Total number of trips shown in Profile (`"2 trips"`).
  int get tripCount => bookings.length;

  /// Returns an updated immutable copy of [TripsState].
  TripsState copyWith({
    List<BookingRecord>? bookings,
    bool? isLoading,
    bool? isFromCache,
    bool? hasPendingSync,
    AppFirestoreException? errorKey,
    bool clearError = false,
  }) {
    return TripsState(
      bookings: bookings ?? this.bookings,
      isLoading: isLoading ?? this.isLoading,
      isFromCache: isFromCache ?? this.isFromCache,
      hasPendingSync: hasPendingSync ?? this.hasPendingSync,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        bookings,
        isLoading,
        isFromCache,
        hasPendingSync,
        errorKey,
      ];
}
