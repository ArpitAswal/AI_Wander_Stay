import 'package:equatable/equatable.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';

/// Immutable app-wide state exposed by `SavedStaysCubit`.
class SavedStaysState extends Equatable {
  /// Creates a [SavedStaysState].
  const SavedStaysState({
    this.savedStays = const <StayListing>[],
    this.savedIds = const <String>{},
    this.isLoading = true,
  });

  /// Bookmarked stays ordered newest-first from local SQLite (`saved_stays`).
  final List<StayListing> savedStays;

  /// Fast `O(1)` lookup set powering heart icons across Explore, Search, and Details.
  final Set<String> savedIds;

  /// `true` while initial SQLite read is in flight.
  final bool isLoading;

  /// Returns `true` when [stayId] is currently saved locally.
  bool isSaved(String stayId) => savedIds.contains(stayId);

  /// Returns an updated immutable copy of this state.
  SavedStaysState copyWith({
    List<StayListing>? savedStays,
    Set<String>? savedIds,
    bool? isLoading,
  }) {
    return SavedStaysState(
      savedStays: savedStays ?? this.savedStays,
      savedIds: savedIds ?? this.savedIds,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => <Object?>[savedStays, savedIds, isLoading];
}
