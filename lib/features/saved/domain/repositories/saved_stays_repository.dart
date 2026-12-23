import 'package:wanderstay/features/saved/domain/entities/saved_stay.dart';

/// Domain contract managing app-wide saved ("hearted") stays across local
/// SQLite (`saved_stays`) and owner-scoped Cloud Firestore
/// (`users/{uid}/saved_stays/{stayId}`).
abstract interface class SavedStaysRepository {
  // ── Local SQLite source of truth ───────────────────────────────────────────

  /// Emits saved stays immediately on subscribe and re-emits after every write.
  Stream<List<SavedStay>> watchSavedStays();

  /// Reads all locally saved stays ordered from newest save to oldest.
  Future<List<SavedStay>> getSavedStays();

  /// Inserts or replaces [entry] in local SQLite.
  Future<void> upsertLocal(SavedStay entry);

  /// Removes [stayId] from local SQLite.
  Future<void> removeLocal(String stayId);

  /// Atomically replaces all local rows with [entries] (used after cloud merge).
  Future<void> replaceLocalAll(List<SavedStay> entries);

  /// Clears all locally bookmarked stays (invoked on sign-out & account delete).
  Future<void> clearSavedStays();

  // ── Cloud Firestore sync (owner-scoped) ────────────────────────────────────

  /// Whether a remote Firestore DAO is configured in this build/test instance.
  bool get supportsRemoteSync;

  /// Listens to `users/{uid}/saved_stays` ordered newest-first, surfacing
  /// Firestore's native `isFromCache` and `hasPendingWrites` metadata.
  Stream<SavedSyncSnapshot> watchRemote(String uid);

  /// Writes [entry] to `users/{uid}/saved_stays/{entry.id}` (queued offline).
  Future<void> pushUpsert(String uid, SavedStay entry);

  /// Deletes `users/{uid}/saved_stays/{stayId}` (queued offline).
  Future<void> pushDelete(String uid, String stayId);

  /// Deletes all [stayIds] under `users/{uid}/saved_stays` in chunked batches.
  Future<void> pushDeleteAll(String uid, List<String> stayIds);

  /// Performs a non-destructive union merge between local guest saves and
  /// remote account saves (last-write-wins per stay via `updatedAtMs`), pushes
  /// guest-only or newer local rows to Firestore, and persists the merged list
  /// locally. Returns the merged newest-first list.
  Future<List<SavedStay>> mergeGuestAndRemote(String uid);
}
