import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';

/// Event hierarchy processed by `ExploreBloc`.
sealed class ExploreEvent extends Equatable {
  /// Creates an [ExploreEvent].
  const ExploreEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

/// Initial feed load triggered when Explore first mounts.
final class ExploreStarted extends ExploreEvent {
  /// Creates an [ExploreStarted] event; [useCache] defaults to `true` so
  /// locally cached RapidAPI JSON files are reused before hitting network quota.
  const ExploreStarted({this.useCache = true});

  /// Whether to serve cached RapidAPI responses when present on device.
  final bool useCache;

  @override
  List<Object?> get props => <Object?>[useCache];
}

/// Pull-to-refresh event bypassing cache (`useCache: false`) to reload every
/// Explore section live from Booking.com RapidAPI.
final class ExploreRefreshRequested extends ExploreEvent {
  /// Creates an [ExploreRefreshRequested] event.
  const ExploreRefreshRequested();
}

/// Retries an individual failed [section] (`useCache: false`) without discarding
/// other already-loaded sections.
final class ExploreSectionRetried extends ExploreEvent {
  /// Creates an [ExploreSectionRetried] event.
  const ExploreSectionRetried(this.section);

  /// Target section to re-fetch.
  final ExploreSectionKind section;

  @override
  List<Object?> get props => <Object?>[section];
}

/// Selects a Booking.com property-type chip filter (`All`, `Hotels`, `Villas`, etc.).
final class ExploreCategorySelected extends ExploreEvent {
  /// Creates an [ExploreCategorySelected] event.
  const ExploreCategorySelected(this.category);

  /// Selected [StayCategory] filter.
  final StayCategory category;

  @override
  List<Object?> get props => <Object?>[category];
}

/// Updates selected check-in (`arrivalDate`) and check-out (`departureDate`)
/// dates from the Material 3 calendar picker and refreshes stays accordingly.
final class ExploreDatesChanged extends ExploreEvent {
  /// Creates an [ExploreDatesChanged] event.
  const ExploreDatesChanged({
    required this.arrivalDate,
    required this.departureDate,
  });

  /// Check-in date passed as `arrival_date`.
  final DateTime arrivalDate;

  /// Check-out date passed as `departure_date`.
  final DateTime departureDate;

  @override
  List<Object?> get props => <Object?>[arrivalDate, departureDate];
}

/// Switches Explore's active destination when the user taps a Popular
/// Destination card or picks another city.
final class ExploreDestinationChanged extends ExploreEvent {
  /// Creates an [ExploreDestinationChanged] event.
  const ExploreDestinationChanged(this.destination);

  /// Newly selected destination.
  final DestinationItem destination;

  @override
  List<Object?> get props => <Object?>[destination];
}

/// Re-requests native OS location permission (e.g., when user taps "Use my location"),
/// opens OS Location/App Settings automatically if GPS/permission is off, and
/// switches Explore cleanly when city differs from the active destination.
final class ExploreLocationPermissionRequested extends ExploreEvent {
  /// Creates an [ExploreLocationPermissionRequested] event.
  const ExploreLocationPermissionRequested();
}

/// Silently re-checks OS location state when returning from system Settings
/// (`AppLifecycleState.resumed`) so enabling GPS or permission takes effect immediately.
final class ExploreLocationResumeRechecked extends ExploreEvent {
  /// Creates an [ExploreLocationResumeRechecked] event.
  const ExploreLocationResumeRechecked();
}

/// Switches or refreshes Explore stays back to the default city (`India` / `Mumbai`)
/// when the user taps the default city status pill.
final class ExploreDefaultCityTapped extends ExploreEvent {
  /// Creates an [ExploreDefaultCityTapped] event.
  const ExploreDefaultCityTapped();
}

/// Ensures [section] has loaded data when a section screen or destination grid
/// opens directly on a cold start or deep link without dispatching redundant
/// calls when already loaded.
final class ExploreSectionEnsureLoaded extends ExploreEvent {
  /// Creates an [ExploreSectionEnsureLoaded] event.
  const ExploreSectionEnsureLoaded(this.section);

  /// Target Explore section to verify and load once if unpopulated.
  final ExploreSectionKind section;

  @override
  List<Object?> get props => <Object?>[section];
}

/// Requests the next page for a stay [section] when `hasMore` is `true` inside
/// `/explore/section/:key`.
final class ExploreSectionLoadMoreRequested extends ExploreEvent {
  /// Creates an [ExploreSectionLoadMoreRequested] event.
  const ExploreSectionLoadMoreRequested(this.section);

  /// Target stay section (`featured`, `topRated`, or `categoryStays`).
  final ExploreSectionKind section;

  @override
  List<Object?> get props => <Object?>[section];
}

/// Retries a failed load-more page request for [section] (e.g. after HTTP 429).
final class ExploreSectionLoadMoreRetried extends ExploreEvent {
  /// Creates an [ExploreSectionLoadMoreRetried] event.
  const ExploreSectionLoadMoreRetried(this.section);

  /// Target stay section (`featured`, `topRated`, or `categoryStays`).
  final ExploreSectionKind section;

  @override
  List<Object?> get props => <Object?>[section];
}
