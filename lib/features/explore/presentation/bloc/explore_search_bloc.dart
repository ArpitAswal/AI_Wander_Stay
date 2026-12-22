import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/network/api_exception.dart';
import 'package:wanderstay/core/services/location_service.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/features/explore/data/models/destination_dto.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_search_models.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/explore/domain/repositories/explore_repository.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_search_event.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_search_state.dart';

/// Event-driven [Bloc] powering `/explore/search` with 400ms debounced
/// destination autocomplete, recent searches, `getFilter`/`getSortBy` options,
/// and incremental pagination (`CLAUDE.md` §5 & §7).
class ExploreSearchBloc extends Bloc<ExploreSearchEvent, ExploreSearchState> {
  /// Creates an [ExploreSearchBloc].
  ExploreSearchBloc({
    required ExploreRepository exploreRepository,
    required LocationService locationService,
    required PreferencesService preferencesService,
    DateTime Function()? now,
    Duration debounceDuration =
        const Duration(milliseconds: AppConstants.searchDebounceMs),
  })  : _exploreRepository = exploreRepository,
        _locationService = locationService,
        _preferencesService = preferencesService,
        _debounceDuration = debounceDuration,
        super(_createInitialState(now ?? DateTime.now)) {
    on<ExploreSearchStarted>(_onStarted);
    on<ExploreSearchQueryChanged>(
      _onQueryChanged,
      transformer:
          _debounceLatest<ExploreSearchQueryChanged>(_debounceDuration),
    );
    on<ExploreSearchFocusChanged>(_onFocusChanged);
    on<ExploreSearchDestinationSelected>(_onDestinationSelected);
    on<ExploreSearchSubmitted>(_onSubmitted);
    on<ExploreSearchCleared>(_onCleared);
    on<ExploreSearchCategoryChanged>(_onCategoryChanged);
    on<ExploreSearchSortChanged>(_onSortChanged);
    on<ExploreSearchFiltersApplied>(_onFiltersApplied);
    on<ExploreSearchFiltersReset>(_onFiltersReset);
    on<ExploreSearchLoadMoreRequested>(_onLoadMore);
    on<ExploreSearchLoadMoreRetried>(_onLoadMoreRetried);
    on<ExploreSearchRetried>(_onRetried);
  }

  final ExploreRepository _exploreRepository;
  final LocationService _locationService;
  final PreferencesService _preferencesService;
  final Duration _debounceDuration;

  static ExploreSearchState _createInitialState(DateTime Function() now) {
    final DateTime today = now();
    final DateTime cleanToday = DateTime(today.year, today.month, today.day);
    return ExploreSearchState(
      arrivalDate: cleanToday.add(const Duration(days: 1)),
      departureDate: cleanToday.add(const Duration(days: 4)),
    );
  }

  /// Debounces incoming events by [duration] and cancels prior un-awaited
  /// autocomplete requests whenever a newer query arrives.
  static EventTransformer<E> _debounceLatest<E>(Duration duration) {
    return (Stream<E> events, EventMapper<E> mapper) {
      final StreamController<E> controller = StreamController<E>.broadcast();
      Timer? timer;
      final StreamSubscription<E> sub = events.listen(
        (E event) {
          timer?.cancel();
          timer = Timer(duration, () {
            if (!controller.isClosed) controller.add(event);
          });
        },
        onError: controller.addError,
        onDone: () {
          timer?.cancel();
          controller.close();
        },
      );
      controller.onCancel = () {
        timer?.cancel();
        return sub.cancel();
      };
      return controller.stream.asyncExpand(mapper);
    };
  }

  Future<void> _onStarted(
    ExploreSearchStarted event,
    Emitter<ExploreSearchState> emit,
  ) async {
    final ExploreSearchArgs? args = event.args;
    final List<DestinationItem> recents = _readRecentSearches();
    final DestinationItem? initialDest = args?.destination;
    final DateTime arrival = _cleanDate(args?.arrivalDate ?? state.arrivalDate);
    final DateTime rawDeparture =
        _cleanDate(args?.departureDate ?? state.departureDate);
    final DateTime departure = rawDeparture.isAfter(arrival)
        ? rawDeparture
        : arrival.add(const Duration(days: 1));

    emit(
      state.copyWith(
        activeDestination: initialDest,
        query: initialDest?.name ?? '',
        arrivalDate: arrival,
        departureDate: departure,
        selectedCategory: args?.category ?? StayCategory.all,
        recentSearches: recents,
        isSearchFocused: true,
        isOverlayVisible: false,
        status: ExploreSectionStatus.loading,
        clearError: true,
      ),
    );

    DestinationItem? resolvedDest = initialDest;
    if (resolvedDest == null) {
      try {
        final ResolvedLocation loc =
            await _locationService.resolveCityAndCountry(
          requestPermissionIfNeeded: false,
        );
        resolvedDest = await _exploreRepository.resolvePrimaryDestination(
          city: loc.city,
          country: loc.country,
          useCache: AppConstants.useExploreCache,
        );
        if (emit.isDone) return;
        emit(
          state.copyWith(
            activeDestination: resolvedDest,
            query: resolvedDest.name,
          ),
        );
      } catch (err) {
        if (emit.isDone) return;
        emit(
          state.copyWith(
            status: ExploreSectionStatus.failure,
            errorKey: _mapErrorKey(err),
          ),
        );
        return;
      }
    }

    await _loadMetadataAndFirstPage(emit, resolvedDest);
  }

  Future<void> _onQueryChanged(
    ExploreSearchQueryChanged event,
    Emitter<ExploreSearchState> emit,
  ) async {
    emit(
      state.copyWith(
        query: event.query,
        isOverlayVisible: state.recentSearches.isNotEmpty,
      ),
    );
  }

  void _onFocusChanged(
    ExploreSearchFocusChanged event,
    Emitter<ExploreSearchState> emit,
  ) {
    emit(
      state.copyWith(
        isSearchFocused: event.isFocused,
        isOverlayVisible: event.isFocused ? state.isOverlayVisible : false,
      ),
    );
  }

  void _onCleared(
    ExploreSearchCleared event,
    Emitter<ExploreSearchState> emit,
  ) {
    emit(
      state.copyWith(
        query: '',
        isOverlayVisible: false,
      ),
    );
  }

  Future<void> _onDestinationSelected(
    ExploreSearchDestinationSelected event,
    Emitter<ExploreSearchState> emit,
  ) async {
    final List<DestinationItem> updatedRecents =
        await _saveRecentSearch(event.destination);
    if (emit.isDone) return;
    emit(
      state.copyWith(
        activeDestination: event.destination,
        query: event.destination.name,
        isSearchFocused: false,
        isOverlayVisible: false,
        recentSearches: updatedRecents,
        suggestions: const <DestinationItem>[],
        isSuggestionsLoading: false,
        filters: const ExploreSearchFilters(),
        clearSelectedSort: true,
      ),
    );
    await _loadMetadataAndFirstPage(emit, event.destination);
  }

  Future<void> _onSubmitted(
    ExploreSearchSubmitted event,
    Emitter<ExploreSearchState> emit,
  ) async {
    final String clean = event.query.trim();
    if (clean.isEmpty) {
      emit(state.copyWith(isSearchFocused: false));
      return;
    }

    // Immediately show the list shimmer as soon as the user submits so both
    // cached and live RapidAPI searches reflect loading without delay.
    emit(
      state.copyWith(
        query: clean,
        totalCount: 0,
        status: ExploreSectionStatus.loading,
        isSearchFocused: false,
        isOverlayVisible: false,
        isFetchingOverlay: false,
        clearError: true,
        clearLoadMoreError: true,
        clearRateLimitRetryAfter: true,
      ),
    );
    try {
      DestinationItem? picked;
      if (!AppConstants.useExploreCache) {
        final ExploreFeedResult<DestinationItem> matches =
            await _exploreRepository.searchDestinations(
          query: clean,
          useCache: false,
        );
        if (emit.isDone) return;
        picked = matches.items.isNotEmpty ? matches.items.first : null;
      } else {
        // In cache mode, reuse the committed destination if it matches the
        // submitted text (case-insensitively) so existing device-cached stays
        // remain accessible; otherwise inspect cached/bundled destinations.
        final String needle = clean.toLowerCase();
        final DestinationItem? current = state.activeDestination;
        if (current != null &&
            (current.name.trim().toLowerCase() == needle ||
                current.cityName.trim().toLowerCase() == needle)) {
          picked = current;
        } else {
          final ExploreFeedResult<DestinationItem> matches =
              await _exploreRepository.searchDestinations(
            query: clean,
            useCache: true,
          );
          if (emit.isDone) return;
          for (final DestinationItem item in matches.items) {
            if (item.name.toLowerCase().contains(needle) ||
                item.cityName.toLowerCase().contains(needle)) {
              picked = item;
              break;
            }
          }
          picked ??= DestinationItem(
            destId: 'custom_${needle.replaceAll(RegExp(r'\s+'), '_')}',
            searchType: 'city',
            name: clean,
            cityName: clean,
            country: '',
            countryCode: '',
            label: clean,
          );
        }
      }

      if (picked == null) {
        final DestinationItem unmatched = DestinationItem(
          destId: '',
          searchType: 'city',
          name: clean,
          cityName: clean,
          country: '',
          countryCode: '',
          label: clean,
        );
        emit(
          state.copyWith(
            activeDestination: unmatched,
            query: clean,
            results: const <StayListing>[],
            totalCount: 0,
            pageNumber: 1,
            hasMore: false,
            status: ExploreSectionStatus.loaded,
            isLoadingMore: false,
            isFetchingOverlay: false,
          ),
        );
        return;
      }
      final List<DestinationItem> updatedRecents =
          await _saveRecentSearch(picked);
      if (emit.isDone) return;
      emit(
        state.copyWith(
          activeDestination: picked,
          query: picked.name,
          recentSearches: updatedRecents,
          suggestions: const <DestinationItem>[],
          isSuggestionsLoading: false,
          filters: const ExploreSearchFilters(),
          clearSelectedSort: true,
        ),
      );
      await _loadMetadataAndFirstPage(emit, picked);
    } catch (err) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          status: ExploreSectionStatus.failure,
          totalCount: 0,
          errorKey: _mapErrorKey(err),
          rateLimitRetryAfterSeconds:
              err is RateLimitApiException ? err.retryAfter?.inSeconds : null,
          isLoadingMore: false,
          isFetchingOverlay: false,
        ),
      );
    }
  }

  Future<void> _onCategoryChanged(
    ExploreSearchCategoryChanged event,
    Emitter<ExploreSearchState> emit,
  ) async {
    if (event.category == state.selectedCategory) return;
    emit(state.copyWith(selectedCategory: event.category));
    final DestinationItem? dest = state.activeDestination;
    if (dest == null) return;
    await _fetchPageOne(emit, dest);
  }

  Future<void> _onSortChanged(
    ExploreSearchSortChanged event,
    Emitter<ExploreSearchState> emit,
  ) async {
    if (event.sortOption == state.selectedSort) return;
    // When all results are already in memory on page 1, API ranking cannot
    // differ across pages — sort locally without spending quota.
    if (!state.hasMore &&
        state.pageNumber == 1 &&
        state.results.isNotEmpty &&
        state.status == ExploreSectionStatus.loaded) {
      emit(
        state.copyWith(
          selectedSort: event.sortOption,
          clearSelectedSort: event.sortOption == null,
          results: sortStaysLocally(state.results, event.sortOption?.id),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        selectedSort: event.sortOption,
        clearSelectedSort: event.sortOption == null,
      ),
    );
    final DestinationItem? dest = state.activeDestination;
    if (dest == null) return;
    await _fetchPageOne(emit, dest);
  }

  Future<void> _onFiltersApplied(
    ExploreSearchFiltersApplied event,
    Emitter<ExploreSearchState> emit,
  ) async {
    final DateTime nextArrival =
        _cleanDate(event.arrivalDate ?? state.arrivalDate);
    final DateTime rawDeparture =
        _cleanDate(event.departureDate ?? state.departureDate);
    final DateTime nextDeparture = rawDeparture.isAfter(nextArrival)
        ? rawDeparture
        : nextArrival.add(const Duration(days: 1));
    final bool datesChanged = nextArrival != state.arrivalDate ||
        nextDeparture != state.departureDate;
    if (event.filters == state.filters && !datesChanged) return;

    emit(
      state.copyWith(
        filters: event.filters,
        arrivalDate: nextArrival,
        departureDate: nextDeparture,
      ),
    );
    final DestinationItem? dest = state.activeDestination;
    if (dest == null) return;
    if (datesChanged) {
      await _loadMetadataAndFirstPage(emit, dest);
    } else {
      await _fetchPageOne(emit, dest);
    }
  }

  Future<void> _onFiltersReset(
    ExploreSearchFiltersReset event,
    Emitter<ExploreSearchState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedCategory: StayCategory.all,
        filters: const ExploreSearchFilters(),
        clearSelectedSort: true,
      ),
    );
    final DestinationItem? dest = state.activeDestination;
    if (dest == null) return;
    await _fetchPageOne(emit, dest);
  }

  Future<void> _onLoadMore(
    ExploreSearchLoadMoreRequested event,
    Emitter<ExploreSearchState> emit,
  ) async {
    if (state.isLoadingMore ||
        !state.hasMore ||
        state.status != ExploreSectionStatus.loaded ||
        state.errorKey != null ||
        state.loadMoreErrorKey != null) {
      return;
    }
    final DestinationItem? dest = state.activeDestination;
    if (dest == null) return;

    emit(
      state.copyWith(
        isLoadingMore: true,
        clearLoadMoreError: true,
        clearRateLimitRetryAfter: true,
      ),
    );
    final int nextPage = state.pageNumber + 1;
    try {
      final ExploreSearchResultPage page = await _exploreRepository.searchStays(
        destination: dest,
        arrivalDate: state.arrivalDate,
        departureDate: state.departureDate,
        category: state.selectedCategory,
        sortById: state.selectedSort?.id,
        filters: state.filters,
        pageNumber: nextPage,
        useCache: AppConstants.useExploreCache,
      );
      if (emit.isDone) return;
      final Set<String> seenIds =
          state.results.map((StayListing s) => s.id).toSet();
      final List<StayListing> merged = <StayListing>[
        ...state.results,
        ...page.items.where((StayListing s) => !seenIds.contains(s.id)),
      ];
      emit(
        state.copyWith(
          results: List<StayListing>.unmodifiable(merged),
          totalCount:
              page.totalCount > merged.length ? page.totalCount : merged.length,
          pageNumber: nextPage,
          hasMore: page.hasMore,
          isLoadingMore: false,
          clearLoadMoreError: true,
        ),
      );
    } catch (err) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          isLoadingMore: false,
          loadMoreErrorKey: _mapErrorKey(err),
          rateLimitRetryAfterSeconds:
              err is RateLimitApiException ? err.retryAfter?.inSeconds : null,
        ),
      );
    }
  }

  Future<void> _onLoadMoreRetried(
    ExploreSearchLoadMoreRetried event,
    Emitter<ExploreSearchState> emit,
  ) async {
    if (state.isLoadingMore || !state.hasMore) return;
    emit(
      state.copyWith(
        clearLoadMoreError: true,
        clearRateLimitRetryAfter: true,
      ),
    );
    await _onLoadMore(const ExploreSearchLoadMoreRequested(), emit);
  }

  Future<void> _onRetried(
    ExploreSearchRetried event,
    Emitter<ExploreSearchState> emit,
  ) async {
    final DestinationItem? dest = state.activeDestination;
    if (dest == null) {
      await _onStarted(const ExploreSearchStarted(), emit);
      return;
    }
    await _loadMetadataAndFirstPage(emit, dest);
  }

  Future<void> _loadMetadataAndFirstPage(
    Emitter<ExploreSearchState> emit,
    DestinationItem destination,
  ) async {
    emit(
      state.copyWith(
        status: ExploreSectionStatus.loading,
        clearError: true,
        pageNumber: 1,
        hasMore: false,
      ),
    );

    await Future.wait<void>(<Future<void>>[
      _loadCategories(emit, destination),
      _loadSortOptions(emit, destination),
      _loadFiltersMeta(emit, destination),
      _fetchPageOne(emit, destination, emitLoading: false),
    ]);
  }

  Future<void> _loadCategories(
    Emitter<ExploreSearchState> emit,
    DestinationItem destination,
  ) async {
    try {
      final ExploreFeedResult<ExploreFilterCategory> res =
          await _exploreRepository.getAvailableCategories(
        destination: destination,
        arrivalDate: state.arrivalDate,
        departureDate: state.departureDate,
        useCache: AppConstants.useExploreCache,
      );
      if (emit.isDone || res.items.isEmpty) return;
      emit(state.copyWith(categories: res.items));
    } catch (_) {}
  }

  Future<void> _loadSortOptions(
    Emitter<ExploreSearchState> emit,
    DestinationItem destination,
  ) async {
    try {
      final List<ExploreSortOption> options =
          await _exploreRepository.getSortOptions(
        destination: destination,
        arrivalDate: state.arrivalDate,
        departureDate: state.departureDate,
        useCache: AppConstants.useExploreCache,
      );
      if (emit.isDone || options.isEmpty) return;
      emit(state.copyWith(sortOptions: options));
    } catch (_) {}
  }

  Future<void> _loadFiltersMeta(
    Emitter<ExploreSearchState> emit,
    DestinationItem destination,
  ) async {
    try {
      final ExploreSearchFiltersMeta meta =
          await _exploreRepository.getSearchFilters(
        destination: destination,
        arrivalDate: state.arrivalDate,
        departureDate: state.departureDate,
        useCache: AppConstants.useExploreCache,
      );
      if (emit.isDone) return;
      emit(state.copyWith(filtersMeta: meta));
    } catch (_) {}
  }

  Future<void> _fetchPageOne(
    Emitter<ExploreSearchState> emit,
    DestinationItem destination, {
    bool emitLoading = true,
  }) async {
    if (emitLoading) {
      emit(
        state.copyWith(
          status: ExploreSectionStatus.loading,
          clearError: true,
          clearLoadMoreError: true,
          clearRateLimitRetryAfter: true,
          pageNumber: 1,
          hasMore: false,
        ),
      );
    }
    try {
      final ExploreSearchResultPage page = await _exploreRepository.searchStays(
        destination: destination,
        arrivalDate: state.arrivalDate,
        departureDate: state.departureDate,
        category: state.selectedCategory,
        sortById: state.selectedSort?.id,
        filters: state.filters,
        pageNumber: 1,
        useCache: AppConstants.useExploreCache,
      );
      if (emit.isDone) return;
      emit(
        state.copyWith(
          results: page.items,
          totalCount: page.totalCount,
          pageNumber: 1,
          hasMore: page.hasMore,
          isFromCache: page.isFromCache,
          status: ExploreSectionStatus.loaded,
          isLoadingMore: false,
          clearError: true,
          clearLoadMoreError: true,
          clearRateLimitRetryAfter: true,
        ),
      );
    } catch (err) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          status: ExploreSectionStatus.failure,
          errorKey: _mapErrorKey(err),
          rateLimitRetryAfterSeconds:
              err is RateLimitApiException ? err.retryAfter?.inSeconds : null,
          isLoadingMore: false,
        ),
      );
    }
  }

  List<DestinationItem> _readRecentSearches() {
    final List<String> raw = _preferencesService.recentSearches;
    final List<DestinationItem> items = <DestinationItem>[];
    for (final String entry in raw) {
      try {
        final Object? decoded = jsonDecode(entry);
        if (decoded is Map<String, dynamic>) {
          final DestinationItem? item =
              DestinationDto.fromJson(decoded).toDomainOrNull();
          if (item != null) items.add(item);
        }
      } catch (_) {}
    }
    return List<DestinationItem>.unmodifiable(items);
  }

  Future<List<DestinationItem>> _saveRecentSearch(DestinationItem item) async {
    final List<DestinationItem> current = _readRecentSearches()
        .where((DestinationItem d) => d.destId != item.destId)
        .toList();
    current.insert(0, item);
    if (current.length > AppConstants.maxRecentSearches) {
      current.removeRange(AppConstants.maxRecentSearches, current.length);
    }
    final List<String> encoded = current
        .map(
          (DestinationItem d) => jsonEncode(
            DestinationDto(
              destId: d.destId,
              searchType: d.searchType,
              name: d.name,
              cityName: d.cityName,
              country: d.country,
              countryCode: d.countryCode,
              label: d.label,
              imageUrl: d.imageUrl,
              hotelsCount: d.hotelsCount,
              latitude: d.latitude,
              longitude: d.longitude,
            ).toJson(),
          ),
        )
        .toList(growable: false);
    await _preferencesService.setRecentSearches(encoded);
    return List<DestinationItem>.unmodifiable(current);
  }

  static DateTime _cleanDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static ExploreErrorKey _mapErrorKey(Object error) {
    if (error is ApiException) {
      return switch (error) {
        NoConnectionApiException() => ExploreErrorKey.noConnection,
        NetworkTimeoutApiException() => ExploreErrorKey.timeout,
        RateLimitApiException() => ExploreErrorKey.rateLimited,
        MissingApiKeyException() => ExploreErrorKey.missingApiKey,
        UnauthorizedApiException() => ExploreErrorKey.unauthorized,
        ServerApiException() => ExploreErrorKey.serverError,
        StayDetailsUnavailableException() => ExploreErrorKey.detailsUnavailable,
        BadResponseApiException() ||
        CancelledApiException() ||
        UnknownApiException() =>
          ExploreErrorKey.unknown,
      };
    }
    return ExploreErrorKey.unknown;
  }
}
