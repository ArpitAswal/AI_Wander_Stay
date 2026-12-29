import 'package:wanderstay/features/booking/data/datasources/firestore_booking_dao.dart';
import 'package:wanderstay/features/booking/data/datasources/local_pending_booking_dao.dart';
import 'package:wanderstay/features/booking/domain/entities/booking_record.dart';
import 'package:wanderstay/features/booking/domain/repositories/booking_repository.dart';

/// Repository coordinating atomic Firestore booking commits + cart item
/// deletions with local SQLite pending reconciliation using idempotent
/// `attemptId`-derived booking document IDs.
class BookingRepositoryImpl implements BookingRepository {
  /// Creates a [BookingRepositoryImpl].
  BookingRepositoryImpl({
    required LocalPendingBookingDao localPendingDao,
    FirestoreBookingDao? remoteDao,
  })  : _localPendingDao = localPendingDao,
        _remoteDao = remoteDao;

  final LocalPendingBookingDao _localPendingDao;
  final FirestoreBookingDao? _remoteDao;

  @override
  Stream<BookingSyncSnapshot> watchBookings(String uid) {
    final FirestoreBookingDao? remote = _remoteDao;
    if (remote == null) {
      return const Stream<BookingSyncSnapshot>.empty();
    }
    return remote.watchAll(uid);
  }

  @override
  Future<List<BookingRecord>> getPendingBookings(String uid) async {
    final List<PendingBookingEntry> entries =
        await _localPendingDao.getAllByUid(uid);
    return entries
        .map((PendingBookingEntry e) => e.record.copyWith(isPendingSync: true))
        .toList(growable: false);
  }

  @override
  Future<({bool savedToCloud, List<BookingRecord> bookings})>
      commitConfirmedBookings({
    required String uid,
    required String attemptId,
    required List<BookingRecord> bookings,
    required List<String> cartDocIdsToRemove,
  }) async {
    final FirestoreBookingDao? remote = _remoteDao;
    if (remote != null) {
      // Try once, then run one immediate retry before falling back to the
      // local pending reconciliation queue.
      for (int attempt = 0; attempt < 2; attempt++) {
        try {
          await remote.commitBookingsAndRemoveCart(
            uid: uid,
            bookings: bookings,
            cartDocIdsToRemove: cartDocIdsToRemove,
          );
          await _localPendingDao.deleteByIds(
            bookings.map((BookingRecord b) => b.id).toList(),
          );
          return (
            savedToCloud: true,
            bookings: bookings
                .map((BookingRecord b) => b.copyWith(isPendingSync: false))
                .toList(growable: false),
          );
        } catch (_) {
          if (attempt == 0) {
            await Future<void>.delayed(const Duration(milliseconds: 250));
          }
        }
      }
    }

    // Payment succeeded, so queue a local copy paired with its cart doc IDs for
    // automatic reconciliation on next launch without risking double charge.
    final List<PendingBookingEntry> pendingEntries = <PendingBookingEntry>[
      for (int i = 0; i < bookings.length; i++)
        PendingBookingEntry(
          record: bookings[i].copyWith(isPendingSync: true),
          cartDocId: i < cartDocIdsToRemove.length ? cartDocIdsToRemove[i] : '',
        ),
    ];
    await _localPendingDao.upsertPendingBatch(pendingEntries);
    return (
      savedToCloud: false,
      bookings: pendingEntries
          .map((PendingBookingEntry e) => e.record)
          .toList(growable: false),
    );
  }

  @override
  Future<void> reconcilePendingBookings(String uid) async {
    final FirestoreBookingDao? remote = _remoteDao;
    if (remote == null) return;

    final List<PendingBookingEntry> entries =
        await _localPendingDao.getAllByUid(uid);
    if (entries.isEmpty) return;

    // Group entries by attemptId so each original payment batch commits cleanly.
    final Map<String, List<PendingBookingEntry>> byAttempt =
        <String, List<PendingBookingEntry>>{};
    for (final PendingBookingEntry entry in entries) {
      byAttempt
          .putIfAbsent(entry.record.attemptId, () => <PendingBookingEntry>[])
          .add(entry);
    }

    for (final List<PendingBookingEntry> group in byAttempt.values) {
      try {
        await remote.commitBookingsAndRemoveCart(
          uid: uid,
          bookings: group
              .map((PendingBookingEntry e) =>
                  e.record.copyWith(isPendingSync: false))
              .toList(growable: false),
          cartDocIdsToRemove: group
              .map((PendingBookingEntry e) => e.cartDocId)
              .where((String id) => id.isNotEmpty)
              .toList(growable: false),
        );
        await _localPendingDao.deleteByIds(
          group.map((PendingBookingEntry e) => e.record.id).toList(),
        );
      } catch (_) {
        // Leave unreconciled entries in SQLite for the next launch or sync.
      }
    }
  }

  @override
  Future<void> clearLocalData() => _localPendingDao.clearAll();
}
