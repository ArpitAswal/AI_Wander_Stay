import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';

/// Domain contract managing app-wide saved ("hearted") stays stored locally in
/// SQLite (`saved_stays`) for both guests and signed-in users.
///
/// Registered as factory in `Injection` (`get_it`) and consumed by `SavedStaysCubit`.
abstract interface class SavedStaysRepository {
  /// Emits saved stays immediately on subscribe and re-emits whenever toggled.
  Stream<List<StayListing>> watchSavedStays();

  /// Reads all saved stays ordered by most recently bookmarked.
  Future<List<StayListing>> getSavedStays();

  /// Adds [listing] when not saved or removes it when already saved; returns
  /// `true` if saved after the toggle and `false` if removed.
  Future<bool> toggleSaved(StayListing listing);

  /// Clears all locally bookmarked stays (optional account-deletion cleanup).
  Future<void> clearSavedStays();
}
