import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wanderstay/core/constants/firestore_paths.dart';
import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/core/storage/dao/base_dao.dart';
import 'package:wanderstay/features/booking/data/models/booking_firestore_dto.dart';
import 'package:wanderstay/features/booking/domain/entities/booking_record.dart';

/// Cloud Firestore DAO persisting confirmed bookings under
/// `WanderStay/data/users/{uid}/bookings/{bookingId}` and atomically removing
/// paid cart items in the same `WriteBatch`.
class FirestoreBookingDao implements BaseDao {
  /// Creates a [FirestoreBookingDao] backed by [_firestore].
  const FirestoreBookingDao(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _bookingsCollection(String uid) {
    return _firestore.collection(FirestorePaths.userBookings(uid));
  }

  DocumentReference<Map<String, dynamic>> _bookingDoc(
    String uid,
    String bookingId,
  ) {
    return _firestore.doc(FirestorePaths.userBooking(uid, bookingId));
  }

  DocumentReference<Map<String, dynamic>> _cartDoc(
    String uid,
    String cartDocId,
  ) {
    return _firestore.doc(FirestorePaths.userCartItem(uid, cartDocId));
  }

  /// Streams confirmed bookings for [uid] newest-first (`createdAtMs` desc).
  Stream<BookingSyncSnapshot> watchAll(String uid) {
    return _bookingsCollection(uid)
        .orderBy('createdAtMs', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
      final List<BookingRecord> items = <BookingRecord>[];
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
          in snapshot.docs) {
        final BookingRecord? parsed = BookingFirestoreDto.fromJson(
          doc.data(),
          fallbackId: doc.id,
        ).toDomainOrNull();
        if (parsed != null) items.add(parsed);
      }
      items.sort(
        (BookingRecord a, BookingRecord b) =>
            b.createdAtMs.compareTo(a.createdAtMs),
      );
      return BookingSyncSnapshot(
        bookings: List<BookingRecord>.unmodifiable(items),
        isFromCache: snapshot.metadata.isFromCache,
        hasPendingWrites: snapshot.metadata.hasPendingWrites,
      );
    }).handleError((Object error, StackTrace _) {
      throw _mapError(error);
    });
  }

  /// Atomically writes all [bookings] and deletes [cartDocIdsToRemove] inside
  /// a single Firestore `WriteBatch` so both succeed or neither commits.
  Future<void> commitBookingsAndRemoveCart({
    required String uid,
    required List<BookingRecord> bookings,
    required List<String> cartDocIdsToRemove,
  }) async {
    if (bookings.isEmpty) return;
    try {
      final WriteBatch batch = _firestore.batch();
      for (final BookingRecord booking in bookings) {
        final BookingFirestoreDto dto = BookingFirestoreDto.fromDomain(booking);
        batch.set(_bookingDoc(uid, dto.id), dto.toJson());
      }
      final Set<String> seenCartIds = <String>{};
      for (final String rawId in cartDocIdsToRemove) {
        final String trimmed = rawId.trim();
        if (trimmed.isEmpty || !seenCartIds.add(trimmed)) continue;
        batch.delete(_cartDoc(uid, trimmed));
      }
      await batch.commit();
    } catch (error) {
      throw _mapError(error);
    }
  }

  AppFirestoreException _mapError(Object error) {
    if (error is AppFirestoreException) return error;
    if (error is FirebaseException) {
      return switch (error.code) {
        'permission-denied' => const FirestorePermissionDeniedException(),
        'unavailable' ||
        'deadline-exceeded' =>
          const FirestoreUnavailableException(),
        _ => const UnknownFirestoreException(),
      };
    }
    return const UnknownFirestoreException();
  }
}
