import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/saved/domain/repositories/saved_stays_repository.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_state.dart';

/// App-wide singleton [Cubit] synchronizing heart bookmarks across Explore,
/// Search, Listing Detail, and the Saved tab using local SQLite (`saved_stays`).
class SavedStaysCubit extends Cubit<SavedStaysState> {
  /// Creates a [SavedStaysCubit] and attaches immediately to [_repository].
  SavedStaysCubit(this._repository) : super(const SavedStaysState()) {
    _sub = _repository.watchSavedStays().listen(
      (List<StayListing> stays) {
        if (isClosed) return;
        emit(
          SavedStaysState(
            savedStays: List<StayListing>.unmodifiable(stays),
            savedIds: Set<String>.unmodifiable(
              stays.map((StayListing s) => s.id),
            ),
            isLoading: false,
          ),
        );
      },
      onError: (_) {
        if (!isClosed) {
          emit(state.copyWith(isLoading: false));
        }
      },
    );
  }

  final SavedStaysRepository _repository;
  StreamSubscription<List<StayListing>>? _sub;

  /// Toggles bookmark state for [listing] and returns `true` when saved or
  /// `false` when removed.
  Future<bool> toggleSaved(StayListing listing) =>
      _repository.toggleSaved(listing);

  /// Clears all locally bookmarked stays.
  Future<void> clear() => _repository.clearSavedStays();

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
