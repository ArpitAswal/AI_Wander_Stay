import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_search_models.dart';

/// Base class for all events handled by `ExploreSearchBloc`.
sealed class ExploreSearchEvent extends Equatable {
  const ExploreSearchEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

/// Initializes Search from optional [args] carried from Explore Home.
final class ExploreSearchStarted extends ExploreSearchEvent {
  const ExploreSearchStarted([this.args]);

  final ExploreSearchArgs? args;

  @override
  List<Object?> get props => <Object?>[args];
}

/// Fired whenever the user edits the destination input (debounced 400ms).
final class ExploreSearchQueryChanged extends ExploreSearchEvent {
  const ExploreSearchQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => <Object?>[query];
}

/// Fired when the user presses keyboard Search/Submit on the destination field.
final class ExploreSearchSubmitted extends ExploreSearchEvent {
  const ExploreSearchSubmitted(this.query);

  final String query;

  @override
  List<Object?> get props => <Object?>[query];
}

/// Fired when the user taps the clear (`×`) button on the destination field.
final class ExploreSearchCleared extends ExploreSearchEvent {
  const ExploreSearchCleared();
}

/// Tracks destination field focus so the recent/suggestion overlay opens or closes.
final class ExploreSearchFocusChanged extends ExploreSearchEvent {
  const ExploreSearchFocusChanged(this.isFocused);

  final bool isFocused;

  @override
  List<Object?> get props => <Object?>[isFocused];
}

/// Selects a destination from recent searches or `searchDestination` suggestions.
final class ExploreSearchDestinationSelected extends ExploreSearchEvent {
  const ExploreSearchDestinationSelected(this.destination);

  final DestinationItem destination;

  @override
  List<Object?> get props => <Object?>[destination];
}

/// Switches the inline property-type filter chip and reloads stays.
final class ExploreSearchCategoryChanged extends ExploreSearchEvent {
  const ExploreSearchCategoryChanged(this.category);

  final StayCategory category;

  @override
  List<Object?> get props => <Object?>[category];
}

/// Switches the `getSortBy` dropdown selection and reloads stays.
final class ExploreSearchSortChanged extends ExploreSearchEvent {
  const ExploreSearchSortChanged(this.sortOption);

  final ExploreSortOption? sortOption;

  @override
  List<Object?> get props => <Object?>[sortOption];
}

/// Applies filter & date changes from the Filter modal bottom sheet and reloads stays.
final class ExploreSearchFiltersApplied extends ExploreSearchEvent {
  const ExploreSearchFiltersApplied(
    this.filters, {
    this.arrivalDate,
    this.departureDate,
  });

  final ExploreSearchFilters filters;
  final DateTime? arrivalDate;
  final DateTime? departureDate;

  @override
  List<Object?> get props => <Object?>[filters, arrivalDate, departureDate];
}

/// Resets active filters & category back to defaults and reloads stays.
final class ExploreSearchFiltersReset extends ExploreSearchEvent {
  const ExploreSearchFiltersReset();
}

/// Requests the next page of search results when scrolling near the bottom.
final class ExploreSearchLoadMoreRequested extends ExploreSearchEvent {
  const ExploreSearchLoadMoreRequested();
}

/// Retries loading the next page after a pagination failure.
final class ExploreSearchLoadMoreRetried extends ExploreSearchEvent {
  const ExploreSearchLoadMoreRetried();
}

/// Retries the last failed search query.
final class ExploreSearchRetried extends ExploreSearchEvent {
  const ExploreSearchRetried();
}
