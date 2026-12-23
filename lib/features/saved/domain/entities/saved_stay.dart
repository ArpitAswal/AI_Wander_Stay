import 'package:equatable/equatable.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';

/// Immutable domain entity representing a bookmarked stay snapshot paired with
/// UTC timestamps for newest-first ordering and last-write-wins cloud sync.
final class SavedStay extends Equatable {
  /// Creates a [SavedStay].
  const SavedStay({
    required this.listing,
    required this.savedAtMs,
    int? updatedAtMs,
  }) : updatedAtMs = updatedAtMs ?? savedAtMs;

  /// Cached property snapshot (displayed offline with zero API calls).
  final StayListing listing;

  /// UTC epoch milliseconds when the user originally saved this stay.
  final int savedAtMs;

  /// UTC epoch milliseconds of the latest mutation for last-write-wins merges.
  final int updatedAtMs;

  /// Booking.com `hotel_id` serving as primary key in SQLite and Firestore.
  String get id => listing.id;

  /// Returns an updated immutable copy of this saved stay.
  SavedStay copyWith({
    StayListing? listing,
    int? savedAtMs,
    int? updatedAtMs,
  }) {
    return SavedStay(
      listing: listing ?? this.listing,
      savedAtMs: savedAtMs ?? this.savedAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    );
  }

  @override
  List<Object?> get props => <Object?>[listing, savedAtMs, updatedAtMs];
}

/// Snapshot emitted by the remote Firestore wishlist stream along with offline
/// cache and pending-write indicators directly from Firestore metadata.
final class SavedSyncSnapshot extends Equatable {
  /// Creates a [SavedSyncSnapshot].
  const SavedSyncSnapshot({
    required this.items,
    this.isFromCache = false,
    this.hasPendingWrites = false,
  });

  /// Remote saved stays ordered newest-first.
  final List<SavedStay> items;

  /// `true` when served from Firestore's on-device cache while offline.
  final bool isFromCache;

  /// `true` when local writes are queued waiting for server acknowledgment.
  final bool hasPendingWrites;

  @override
  List<Object?> get props => <Object?>[items, isFromCache, hasPendingWrites];
}

/// Locale-independent error keys emitted when background wishlist sync fails.
enum SavedSyncErrorKey {
  /// Firestore security rules rejected the read/write.
  permissionDenied,

  /// Device is offline or Firestore is temporarily unreachable.
  offline,

  /// Unexpected persistence or network error.
  unknown,
}
