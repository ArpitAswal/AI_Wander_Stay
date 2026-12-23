import 'package:equatable/equatable.dart';
import 'package:wanderstay/features/saved/domain/entities/saved_stay.dart';

/// Immutable app-wide state exposed by `SavedStaysCubit`.
class SavedStaysState extends Equatable {
  /// Creates a [SavedStaysState].
  const SavedStaysState({
    this.savedStays = const <SavedStay>[],
    this.savedIds = const <String>{},
    this.isLoading = true,
    this.isSyncing = false,
    this.isOfflineCache = false,
    this.hasPendingWrites = false,
    this.syncErrorKey,
    this.syncErrorSequence = 0,
  });

  /// Bookmarked stays ordered newest-first from local SQLite / cloud sync.
  final List<SavedStay> savedStays;

  /// Fast `O(1)` lookup set powering per-heart `BlocSelector` widgets.
  final Set<String> savedIds;

  /// `true` while the initial SQLite read is in flight.
  final bool isLoading;

  /// `true` while initial sign-in union merge is running.
  final bool isSyncing;

  /// `true` when Firestore reports cached/offline data for a signed-in user.
  final bool isOfflineCache;

  /// `true` while Firestore has local mutations queued for server sync.
  final bool hasPendingWrites;

  /// Most recent background sync failure key (`null` when healthy).
  final SavedSyncErrorKey? syncErrorKey;

  /// Monotonically incremented on each sync error so listeners trigger once.
  final int syncErrorSequence;

  /// Returns `true` when [stayId] is currently saved.
  bool isSaved(String stayId) => savedIds.contains(stayId);

  /// Returns the matching [SavedStay] snapshot for [stayId], or `null`.
  SavedStay? entryFor(String stayId) {
    for (final SavedStay entry in savedStays) {
      if (entry.id == stayId) return entry;
    }
    return null;
  }

  /// Returns an updated immutable copy of this state.
  SavedStaysState copyWith({
    List<SavedStay>? savedStays,
    Set<String>? savedIds,
    bool? isLoading,
    bool? isSyncing,
    bool? isOfflineCache,
    bool? hasPendingWrites,
    SavedSyncErrorKey? syncErrorKey,
    bool clearSyncError = false,
    int? syncErrorSequence,
  }) {
    return SavedStaysState(
      savedStays: savedStays ?? this.savedStays,
      savedIds: savedIds ?? this.savedIds,
      isLoading: isLoading ?? this.isLoading,
      isSyncing: isSyncing ?? this.isSyncing,
      isOfflineCache: isOfflineCache ?? this.isOfflineCache,
      hasPendingWrites: hasPendingWrites ?? this.hasPendingWrites,
      syncErrorKey: clearSyncError ? null : (syncErrorKey ?? this.syncErrorKey),
      syncErrorSequence: syncErrorSequence ?? this.syncErrorSequence,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        savedStays,
        savedIds,
        isLoading,
        isSyncing,
        isOfflineCache,
        hasPendingWrites,
        syncErrorKey,
        syncErrorSequence,
      ];
}
