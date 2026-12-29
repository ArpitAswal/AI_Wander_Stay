import 'package:wanderstay/features/booking/domain/entities/booking_record.dart';

/// Repository managing atomic Cloud Firestore booking commits + cart item
/// removals, local pending reconciliation, and live Trips streams.
abstract interface class BookingRepository {
  /// Watches confirmed bookings for [uid] from Cloud Firestore.
  Stream<BookingSyncSnapshot> watchBookings(String uid);

  /// Reads paid bookings queued locally after a failed Firestore write.
  Future<List<BookingRecord>> getPendingBookings(String uid);

  /// Atomically commits all paid [bookings] to
  /// `WanderStay/data/users/{uid}/bookings/{bookingId}` and removes matching
  /// [cartDocIdsToRemove] from `WanderStay/data/users/{uid}/cart/{cartDocId}`
  /// in one Firestore `WriteBatch`.
  ///
  /// Retries transient failures once; if saving still fails, persists the
  /// bookings locally keyed by `attemptId` + booking ID and returns
  /// `savedToCloud: false` so reconciliation runs automatically on next launch.
  Future<({bool savedToCloud, List<BookingRecord> bookings})>
      commitConfirmedBookings({
    required String uid,
    required String attemptId,
    required List<BookingRecord> bookings,
    required List<String> cartDocIdsToRemove,
  });

  /// Replays any locally queued pending bookings for [uid] into Cloud Firestore
  /// using their original `bookingId` + `attemptId` and deletes their matching
  /// cart documents atomically.
  Future<void> reconcilePendingBookings(String uid);

  /// Clears all locally persisted pending bookings on sign-out.
  Future<void> clearLocalData();
}
