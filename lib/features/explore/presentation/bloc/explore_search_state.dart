import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/services/location_service.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_search_models.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_state.dart';

/// Immutable presentation state for `ExploreSearchScreen`.
final class ExploreSearchState extends Equatable {
  /// Creates an [ExploreSearchState].
  const ExploreSearchState({
    required this.arrivalDate,
    required this.departureDate,
    this.activeDestination,
    this.query = '',
    this.isSearchFocused = false,
    this.isOverlayVisible = false,
    this.selectedCategory = StayCategory.all,
    this.categories = ExploreState.defaultCategories,
    this.sortOptions = const <ExploreSortOption>[],
    this.selectedSort,
    this.filtersMeta = ExploreSearchFiltersMeta.empty,
    this.filters = const ExploreSearchFilters(),
    this.recentSearches = const <DestinationItem>[],
    this.suggestions = const <DestinationItem>[],
    this.isSuggestionsLoading = false,
    this.results = const <StayListing>[],
    this.totalCount = 0,
    this.pageNumber = 1,
    this.hasMore = false,
    this.status = ExploreSectionStatus.initial,
    this.isLoadingMore = false,
    this.isResolvingLocation = false,
    this.isFetchingOverlay = false,
    this.isFromCache = false,
    this.errorKey,
    this.loadMoreErrorKey,
    this.rateLimitRetryAfterSeconds,
    this.locationPromptOutcome,
    this.locationPromptSequence = 0,
  });

  final DestinationItem? activeDestination;
  final String query;
  final bool isSearchFocused;
  final bool isOverlayVisible;
  final DateTime arrivalDate;
  final DateTime departureDate;
  final StayCategory selectedCategory;
  final List<ExploreFilterCategory> categories;
  final List<ExploreSortOption> sortOptions;
  final ExploreSortOption? selectedSort;
  final ExploreSearchFiltersMeta filtersMeta;
  final ExploreSearchFilters filters;
  final List<DestinationItem> recentSearches;
  final List<DestinationItem> suggestions;
  final bool isSuggestionsLoading;
  final List<StayListing> results;
  final int totalCount;
  final int pageNumber;
  final bool hasMore;
  final ExploreSectionStatus status;
  final bool isLoadingMore;
  final bool isResolvingLocation;
  final bool isFetchingOverlay;
  final bool isFromCache;
  final ExploreErrorKey? errorKey;
  final ExploreErrorKey? loadMoreErrorKey;
  final int? rateLimitRetryAfterSeconds;
  final LocationPermissionOutcome? locationPromptOutcome;
  final int locationPromptSequence;

  /// Number of nights between [arrivalDate] and [departureDate] (`>= 1`).
  int get nights {
    final int diff = departureDate.difference(arrivalDate).inDays;
    return diff < 1 ? 1 : diff;
  }

  /// `true` when user has typed a new query different from the active destination.
  bool get isTypingNewQuery {
    final String clean = query.trim().toLowerCase();
    if (clean.isEmpty) return false;
    final String activeName =
        (activeDestination?.name ?? '').trim().toLowerCase();
    final String activeLabel =
        (activeDestination?.subtitleLabel ?? '').trim().toLowerCase();
    return clean != activeName && clean != activeLabel;
  }

  /// Whether the floating recent-searches overlay should be visible.
  ///
  /// Opens only after the user actively edits the field (`onChanged`) while
  /// [recentSearches] is non-empty, and closes on clear (`×`), submit, or unfocus.
  bool get showSuggestionsOverlay =>
      isOverlayVisible && recentSearches.isNotEmpty;

  /// Returns an updated immutable copy of [ExploreSearchState].
  ExploreSearchState copyWith({
    DestinationItem? activeDestination,
    String? query,
    bool? isSearchFocused,
    bool? isOverlayVisible,
    DateTime? arrivalDate,
    DateTime? departureDate,
    StayCategory? selectedCategory,
    List<ExploreFilterCategory>? categories,
    List<ExploreSortOption>? sortOptions,
    ExploreSortOption? selectedSort,
    bool clearSelectedSort = false,
    ExploreSearchFiltersMeta? filtersMeta,
    ExploreSearchFilters? filters,
    List<DestinationItem>? recentSearches,
    List<DestinationItem>? suggestions,
    bool? isSuggestionsLoading,
    List<StayListing>? results,
    int? totalCount,
    int? pageNumber,
    bool? hasMore,
    ExploreSectionStatus? status,
    bool? isLoadingMore,
    bool? isResolvingLocation,
    bool? isFetchingOverlay,
    bool? isFromCache,
    ExploreErrorKey? errorKey,
    bool clearError = false,
    ExploreErrorKey? loadMoreErrorKey,
    bool clearLoadMoreError = false,
    int? rateLimitRetryAfterSeconds,
    bool clearRateLimitRetryAfter = false,
    LocationPermissionOutcome? locationPromptOutcome,
    bool clearLocationPrompt = false,
    int? locationPromptSequence,
  }) {
    return ExploreSearchState(
      activeDestination: activeDestination ?? this.activeDestination,
      query: query ?? this.query,
      isSearchFocused: isSearchFocused ?? this.isSearchFocused,
      isOverlayVisible: isOverlayVisible ?? this.isOverlayVisible,
      arrivalDate: arrivalDate ?? this.arrivalDate,
      departureDate: departureDate ?? this.departureDate,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      categories: categories ?? this.categories,
      sortOptions: sortOptions ?? this.sortOptions,
      selectedSort:
          clearSelectedSort ? null : (selectedSort ?? this.selectedSort),
      filtersMeta: filtersMeta ?? this.filtersMeta,
      filters: filters ?? this.filters,
      recentSearches: recentSearches ?? this.recentSearches,
      suggestions: suggestions ?? this.suggestions,
      isSuggestionsLoading: isSuggestionsLoading ?? this.isSuggestionsLoading,
      results: results ?? this.results,
      totalCount: totalCount ?? this.totalCount,
      pageNumber: pageNumber ?? this.pageNumber,
      hasMore: hasMore ?? this.hasMore,
      status: status ?? this.status,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isResolvingLocation: isResolvingLocation ?? this.isResolvingLocation,
      isFetchingOverlay: isFetchingOverlay ?? this.isFetchingOverlay,
      isFromCache: isFromCache ?? this.isFromCache,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
      loadMoreErrorKey: clearLoadMoreError
          ? null
          : (loadMoreErrorKey ?? this.loadMoreErrorKey),
      rateLimitRetryAfterSeconds: clearRateLimitRetryAfter
          ? null
          : (rateLimitRetryAfterSeconds ?? this.rateLimitRetryAfterSeconds),
      locationPromptOutcome: clearLocationPrompt
          ? null
          : (locationPromptOutcome ?? this.locationPromptOutcome),
      locationPromptSequence:
          locationPromptSequence ?? this.locationPromptSequence,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        activeDestination,
        query,
        isSearchFocused,
        isOverlayVisible,
        arrivalDate,
        departureDate,
        selectedCategory,
        categories,
        sortOptions,
        selectedSort,
        filtersMeta,
        filters,
        recentSearches,
        suggestions,
        isSuggestionsLoading,
        results,
        totalCount,
        pageNumber,
        hasMore,
        status,
        isLoadingMore,
        isResolvingLocation,
        isFetchingOverlay,
        isFromCache,
        errorKey,
        loadMoreErrorKey,
        rateLimitRetryAfterSeconds,
        locationPromptOutcome,
        locationPromptSequence,
      ];
}
