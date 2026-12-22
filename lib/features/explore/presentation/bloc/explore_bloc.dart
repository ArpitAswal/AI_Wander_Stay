import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/network/api_config.dart';
import 'package:wanderstay/core/network/api_exception.dart';
import 'package:wanderstay/core/services/location_service.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_search_models.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/explore/domain/repositories/explore_repository.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_event.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_state.dart';

/// Event-driven [Bloc] orchestrating Explore's location resolution, calendar
/// dates, category filters, and independent RapidAPI feed sections (`CLAUDE.md` §5).
class ExploreBloc extends Bloc<ExploreEvent, ExploreState> {
  /// Creates an [ExploreBloc] with injectable [now] for determinsistic date tests.
  ExploreBloc({
    required ExploreRepository exploreRepository,
    required LocationService locationService,
    DateTime Function()? now,
  })  : _exploreRepository = exploreRepository,
        _locationService = locationService,
        _now = now ?? DateTime.now,
        super(_createInitialState(now ?? DateTime.now)) {
    on<ExploreStarted>(_onStarted);
    on<ExploreRefreshRequested>(_onRefreshRequested);
    on<ExploreSectionRetried>(_onSectionRetried);
    on<ExploreCategorySelected>(_onCategorySelected);
    on<ExploreDatesChanged>(_onDatesChanged);
    on<ExploreDestinationChanged>(_onDestinationChanged);
    on<ExploreLocationPermissionRequested>(_onLocationPermissionRequested);
    on<ExploreLocationResumeRechecked>(_onLocationResumeRechecked);
    on<ExploreDefaultCityTapped>(_onDefaultCityTapped);
    on<ExploreSectionEnsureLoaded>(_onSectionEnsureLoaded);
    on<ExploreSectionLoadMoreRequested>(_onSectionLoadMoreRequested);
    on<ExploreSectionLoadMoreRetried>(_onSectionLoadMoreRetried);
  }

  final ExploreRepository _exploreRepository;
  final LocationService _locationService;
  final DateTime Function() _now;
  bool _awaitingSettingsReturn = false;

  static ExploreState _createInitialState(DateTime Function() now) {
    final DateTime today = now();
    final DateTime cleanToday = DateTime(today.year, today.month, today.day);
    final DateTime defaultArrival = cleanToday.add(const Duration(days: 1));
    final DateTime defaultDeparture = cleanToday.add(const Duration(days: 4));
    return ExploreState(
      arrivalDate: defaultArrival,
      departureDate: defaultDeparture,
    );
  }

  Future<void> _onStarted(
    ExploreStarted event,
    Emitter<ExploreState> emit,
  ) async {
    emit(
      state.copyWith(
        isResolvingLocation: true,
        destinations: state.destinations.copyWith(
          status: ExploreSectionStatus.loading,
          clearError: true,
        ),
        featured: state.featured.copyWith(
          status: ExploreSectionStatus.loading,
          clearError: true,
        ),
        topRated: state.topRated.copyWith(
          status: ExploreSectionStatus.loading,
          clearError: true,
        ),
        categoryStays: state.categoryStays.copyWith(
          status: ExploreSectionStatus.loading,
          clearError: true,
        ),
      ),
    );

    final ResolvedLocation location =
        await _locationService.resolveCityAndCountry();
    if (emit.isDone) return;
    // Never redirect out to OS Settings on app startup; always continue loading
    // Explore with the resolved city or India/Mumbai default fallback.
    emit(state.copyWith(resolvedLocation: location));

    DestinationItem? primaryDestination;
    try {
      primaryDestination = await _exploreRepository.resolvePrimaryDestination(
        city: location.city,
        country: location.country,
        useCache: AppConstants.useExploreCache,
      );
    } on ApiException catch (err) {
      final ExploreErrorKey errorKey = _mapErrorKey(err);
      if (!emit.isDone) {
        emit(
          state.copyWith(
            isResolvingLocation: false,
            rateLimitRetryAfterSeconds:
                err is RateLimitApiException ? err.retryAfter?.inSeconds : null,
            featured: ExploreSectionData<StayListing>(
              status: ExploreSectionStatus.failure,
              errorKey: errorKey,
            ),
            topRated: ExploreSectionData<StayListing>(
              status: ExploreSectionStatus.failure,
              errorKey: errorKey,
            ),
            categoryStays: ExploreSectionData<StayListing>(
              status: ExploreSectionStatus.failure,
              errorKey: errorKey,
            ),
          ),
        );
      }
      // Still load curated popular destinations even if primary lookup failed.
      await _loadDestinations(emit, useCache: AppConstants.useExploreCache);
      return;
    } catch (_) {
      primaryDestination = _fallbackDestination(location);
    }

    if (emit.isDone) return;
    emit(
      state.copyWith(
        isResolvingLocation: false,
        activeDestination: primaryDestination,
      ),
    );

    await Future.wait<void>(<Future<void>>[
      _loadDestinations(emit, useCache: AppConstants.useExploreCache),
      _loadCategories(
        emit,
        primaryDestination,
        useCache: AppConstants.useExploreCache,
      ),
      _loadStaySections(
        emit,
        primaryDestination,
        useCache: AppConstants.useExploreCache,
      ),
    ]);
  }

  Future<void> _onRefreshRequested(
    ExploreRefreshRequested event,
    Emitter<ExploreState> emit,
  ) async {
    if (state.isRefreshing) return;
    emit(state.copyWith(isRefreshing: true));

    DestinationItem? dest = state.activeDestination;
    if (dest == null) {
      final ResolvedLocation loc = state.resolvedLocation ??
          await _locationService.resolveCityAndCountry(
            requestPermissionIfNeeded: false,
          );
      try {
        dest = await _exploreRepository.resolvePrimaryDestination(
          city: loc.city,
          country: loc.country,
          useCache: AppConstants.useExploreCache,
        );
        if (!emit.isDone) {
          emit(state.copyWith(resolvedLocation: loc, activeDestination: dest));
        }
      } catch (_) {}
    }

    await _loadDestinations(emit, useCache: AppConstants.useExploreCache);
    if (dest != null && !emit.isDone) {
      await Future.wait<void>(<Future<void>>[
        _loadCategories(emit, dest, useCache: AppConstants.useExploreCache),
        _loadStaySections(emit, dest, useCache: AppConstants.useExploreCache),
      ]);
    }

    if (!emit.isDone) {
      emit(state.copyWith(isRefreshing: false));
    }
  }

  Future<void> _onSectionRetried(
    ExploreSectionRetried event,
    Emitter<ExploreState> emit,
  ) async {
    if (event.section == ExploreSectionKind.destinations) {
      await _loadDestinations(emit, useCache: AppConstants.useExploreCache);
      return;
    }

    DestinationItem? dest = state.activeDestination;
    if (dest == null) {
      await _onStarted(const ExploreStarted(), emit);
      return;
    }

    await _loadStaySections(emit, dest, useCache: AppConstants.useExploreCache);
  }

  bool get _shouldShowFetchingOverlay =>
      !AppConstants.useExploreCache && state.hasLoadedContent;

  Future<void> _onCategorySelected(
    ExploreCategorySelected event,
    Emitter<ExploreState> emit,
  ) async {
    if (event.category == state.selectedCategory) return;

    if (state.baseStayPool.isNotEmpty) {
      // Filter the already-fetched stay pool locally across all 3 sections
      // with zero extra RapidAPI calls.
      emit(
        _applyCuratedSections(
          state.copyWith(selectedCategory: event.category),
          basePool: state.baseStayPool,
          category: event.category,
          isFromCache: state.baseIsFromCache,
          cachedAt: state.baseCachedAt,
          baseTotalCount: state.baseTotalCount,
          basePageNumber: 1,
          baseHasMore: state.baseHasMore,
        ),
      );
      return;
    }

    final DestinationItem? dest = state.activeDestination;
    if (dest == null) {
      emit(state.copyWith(selectedCategory: event.category));
      return;
    }

    final bool preserveContent = state.hasLoadedContent;
    final bool showOverlay = _shouldShowFetchingOverlay;
    emit(
      state.copyWith(
        selectedCategory: event.category,
        isFetchingOverlay: showOverlay,
      ),
    );

    await _loadStaySections(
      emit,
      dest,
      useCache: AppConstants.useExploreCache,
      preserveExistingContent: preserveContent,
    );

    if (showOverlay && !emit.isDone) {
      emit(state.copyWith(isFetchingOverlay: false));
    }
  }

  Future<void> _onDatesChanged(
    ExploreDatesChanged event,
    Emitter<ExploreState> emit,
  ) async {
    final DateTime cleanArrival = DateTime(
      event.arrivalDate.year,
      event.arrivalDate.month,
      event.arrivalDate.day,
    );
    final DateTime rawDeparture = DateTime(
      event.departureDate.year,
      event.departureDate.month,
      event.departureDate.day,
    );
    final DateTime cleanDeparture = rawDeparture.isAfter(cleanArrival)
        ? rawDeparture
        : cleanArrival.add(const Duration(days: 1));
    final bool preserveContent = state.hasLoadedContent;
    final bool showOverlay = _shouldShowFetchingOverlay;

    emit(
      state.copyWith(
        arrivalDate: cleanArrival,
        departureDate: cleanDeparture,
        isFetchingOverlay: showOverlay,
      ),
    );

    final DestinationItem? dest = state.activeDestination;
    if (dest == null) {
      if (showOverlay && !emit.isDone) {
        emit(state.copyWith(isFetchingOverlay: false));
      }
      return;
    }

    await Future.wait<void>(<Future<void>>[
      _loadCategories(emit, dest, useCache: AppConstants.useExploreCache),
      _loadStaySections(
        emit,
        dest,
        useCache: AppConstants.useExploreCache,
        preserveExistingContent: preserveContent,
      ),
    ]);

    if (showOverlay && !emit.isDone) {
      emit(state.copyWith(isFetchingOverlay: false));
    }
  }

  Future<void> _onDestinationChanged(
    ExploreDestinationChanged event,
    Emitter<ExploreState> emit,
  ) async {
    final bool preserveContent = state.hasLoadedContent;
    final bool showOverlay = _shouldShowFetchingOverlay;
    emit(
      state.copyWith(
        activeDestination: event.destination,
        isFetchingOverlay: showOverlay,
      ),
    );
    await Future.wait<void>(<Future<void>>[
      _loadCategories(
        emit,
        event.destination,
        useCache: AppConstants.useExploreCache,
      ),
      _loadStaySections(
        emit,
        event.destination,
        useCache: AppConstants.useExploreCache,
        preserveExistingContent: preserveContent,
      ),
    ]);
    if (showOverlay && !emit.isDone) {
      emit(state.copyWith(isFetchingOverlay: false));
    }
  }

  Future<void> _onDefaultCityTapped(
    ExploreDefaultCityTapped event,
    Emitter<ExploreState> emit,
  ) async {
    final bool preserveContent = state.hasLoadedContent;
    final bool showOverlay = _shouldShowFetchingOverlay;
    emit(state.copyWith(isFetchingOverlay: showOverlay));
    try {
      final String previousCountry =
          state.activeDestination?.country.trim().toLowerCase() ?? '';
      final DestinationItem defaultDest =
          await _exploreRepository.resolvePrimaryDestination(
        city: ApiConfig.defaultCity,
        country: ApiConfig.defaultCountry,
        useCache: AppConstants.useExploreCache,
      );
      if (emit.isDone) return;
      emit(state.copyWith(activeDestination: defaultDest));
      final bool countryChanged = previousCountry.isNotEmpty &&
          previousCountry != defaultDest.country.trim().toLowerCase();
      await Future.wait<void>(<Future<void>>[
        if (countryChanged)
          _loadDestinations(emit, useCache: AppConstants.useExploreCache),
        _loadCategories(
          emit,
          defaultDest,
          useCache: AppConstants.useExploreCache,
        ),
        _loadStaySections(
          emit,
          defaultDest,
          useCache: AppConstants.useExploreCache,
          preserveExistingContent: preserveContent,
        ),
      ]);
    } catch (_) {
      // Keep visible stays untouched if live refresh fails cleanly.
    } finally {
      if (showOverlay && !emit.isDone) {
        emit(state.copyWith(isFetchingOverlay: false));
      }
    }
  }

  Future<void> _onLocationPermissionRequested(
    ExploreLocationPermissionRequested event,
    Emitter<ExploreState> emit,
  ) async {
    emit(state.copyWith(isResolvingLocation: true));

    final LocationPermissionOutcome access =
        await _locationService.ensureLocationAccess(
      requestPermissionIfNeeded: true,
    );
    if (emit.isDone) return;

    if (access != LocationPermissionOutcome.granted) {
      await _handleLocationOutcome(
        emit,
        ResolvedLocation.defaultFallback(access),
        allowOpeningSettings: true,
        notifyOnFailure: true,
      );
      return;
    }

    // Show LoadingOverlay ONLY once permission is allowed AND device GPS is on
    // while fetching coordinates & reverse-geocoding the city.
    emit(
      state.copyWith(
        isLocationOverlay: state.hasLoadedContent,
      ),
    );
    final ResolvedLocation location =
        await _locationService.fetchDeviceCityAndCountry();
    if (emit.isDone) return;

    await _handleLocationOutcome(
      emit,
      location,
      allowOpeningSettings: true,
      notifyOnFailure: true,
    );
  }

  Future<void> _onLocationResumeRechecked(
    ExploreLocationResumeRechecked event,
    Emitter<ExploreState> emit,
  ) async {
    final bool wasUsingDevice = state.resolvedLocation?.isFromDevice ?? false;
    final bool awaitedSettings = _awaitingSettingsReturn;
    if (!awaitedSettings && !wasUsingDevice) return;
    _awaitingSettingsReturn = false;

    final LocationPermissionOutcome access =
        await _locationService.ensureLocationAccess(
      requestPermissionIfNeeded: false,
    );
    if (emit.isDone) return;

    if (access != LocationPermissionOutcome.granted) {
      await _handleLocationOutcome(
        emit,
        ResolvedLocation.defaultFallback(access),
        allowOpeningSettings: false,
        notifyOnFailure: awaitedSettings,
      );
      return;
    }

    if (awaitedSettings && state.hasLoadedContent) {
      emit(state.copyWith(isLocationOverlay: true));
    }
    final ResolvedLocation location =
        await _locationService.fetchDeviceCityAndCountry();
    if (emit.isDone) return;

    await _handleLocationOutcome(
      emit,
      location,
      allowOpeningSettings: false,
      notifyOnFailure: awaitedSettings,
    );
  }

  Future<void> _revertToDefaultCityIfNeeded(Emitter<ExploreState> emit) async {
    if (_isSameCityAndCountry(
      state.activeDestination,
      ApiConfig.defaultCity,
      ApiConfig.defaultCountry,
    )) {
      return;
    }

    final bool preserveContent = state.hasLoadedContent;
    final bool showOverlay = _shouldShowFetchingOverlay;
    if (showOverlay) {
      emit(state.copyWith(isFetchingOverlay: true));
    }
    try {
      final String previousCountry =
          state.activeDestination?.country.trim().toLowerCase() ?? '';
      final DestinationItem defaultDest =
          await _exploreRepository.resolvePrimaryDestination(
        city: ApiConfig.defaultCity,
        country: ApiConfig.defaultCountry,
        useCache: AppConstants.useExploreCache,
      );
      if (emit.isDone) return;
      emit(state.copyWith(activeDestination: defaultDest));
      final bool countryChanged = previousCountry.isNotEmpty &&
          previousCountry != defaultDest.country.trim().toLowerCase();
      await Future.wait<void>(<Future<void>>[
        if (countryChanged)
          _loadDestinations(emit, useCache: AppConstants.useExploreCache),
        _loadCategories(
          emit,
          defaultDest,
          useCache: AppConstants.useExploreCache,
        ),
        _loadStaySections(
          emit,
          defaultDest,
          useCache: AppConstants.useExploreCache,
          preserveExistingContent: preserveContent,
        ),
      ]);
    } catch (_) {
      // Keep visible stays intact if fallback destination refresh fails.
    } finally {
      if (showOverlay && !emit.isDone) {
        emit(state.copyWith(isFetchingOverlay: false));
      }
    }
  }

  Future<void> _handleLocationOutcome(
    Emitter<ExploreState> emit,
    ResolvedLocation location, {
    required bool allowOpeningSettings,
    required bool notifyOnFailure,
  }) async {
    switch (location.outcome) {
      case LocationPermissionOutcome.granted:
        _awaitingSettingsReturn = false;
        // Skip redundant RapidAPI calls when device GPS city matches the
        // already-loaded destination (e.g. device is also in Mumbai, India).
        if (_isSameCityAndCountry(
          state.activeDestination,
          location.city,
          location.country,
        )) {
          emit(
            state.copyWith(
              isResolvingLocation: false,
              isLocationOverlay: false,
              resolvedLocation: location,
              clearLocationPrompt: true,
            ),
          );
          return;
        }

        final bool preserveContent = state.hasLoadedContent;
        final bool showOverlay = _shouldShowFetchingOverlay;
        emit(
          state.copyWith(
            isResolvingLocation: false,
            isLocationOverlay: false,
            resolvedLocation: location,
            isFetchingOverlay: showOverlay,
            clearLocationPrompt: true,
          ),
        );
        try {
          final String previousCountry =
              state.activeDestination?.country.trim().toLowerCase() ?? '';
          final DestinationItem resolvedDest =
              await _exploreRepository.resolvePrimaryDestination(
            city: location.city,
            country: location.country,
            useCache: AppConstants.useExploreCache,
          );
          if (emit.isDone) return;
          emit(state.copyWith(activeDestination: resolvedDest));
          final bool countryChanged = previousCountry.isNotEmpty &&
              previousCountry != resolvedDest.country.trim().toLowerCase();
          await Future.wait<void>(<Future<void>>[
            if (countryChanged)
              _loadDestinations(emit, useCache: AppConstants.useExploreCache),
            _loadCategories(
              emit,
              resolvedDest,
              useCache: AppConstants.useExploreCache,
            ),
            _loadStaySections(
              emit,
              resolvedDest,
              useCache: AppConstants.useExploreCache,
              preserveExistingContent: preserveContent,
            ),
          ]);
        } catch (_) {
          // Leave existing stays intact if destination lookup failed.
        } finally {
          if (showOverlay && !emit.isDone) {
            emit(state.copyWith(isFetchingOverlay: false));
          }
        }

      case LocationPermissionOutcome.serviceDisabled:
        final bool opened = allowOpeningSettings
            ? await _locationService.openLocationSettings()
            : false;
        if (emit.isDone) return;
        _awaitingSettingsReturn = allowOpeningSettings && opened;
        final bool shouldNotify =
            notifyOnFailure && (!allowOpeningSettings || !opened);
        emit(
          state.copyWith(
            isResolvingLocation: false,
            isLocationOverlay: false,
            resolvedLocation: location,
            locationPromptOutcome:
                shouldNotify ? LocationPermissionOutcome.serviceDisabled : null,
            locationPromptSequence: shouldNotify
                ? state.locationPromptSequence + 1
                : state.locationPromptSequence,
          ),
        );
        await _revertToDefaultCityIfNeeded(emit);

      case LocationPermissionOutcome.deniedForever:
        final bool opened = allowOpeningSettings
            ? await _locationService.openAppPermissionSettings()
            : false;
        if (emit.isDone) return;
        _awaitingSettingsReturn = allowOpeningSettings && opened;
        final bool shouldNotify =
            notifyOnFailure && (!allowOpeningSettings || !opened);
        emit(
          state.copyWith(
            isResolvingLocation: false,
            isLocationOverlay: false,
            resolvedLocation: location,
            locationPromptOutcome:
                shouldNotify ? LocationPermissionOutcome.deniedForever : null,
            locationPromptSequence: shouldNotify
                ? state.locationPromptSequence + 1
                : state.locationPromptSequence,
          ),
        );
        await _revertToDefaultCityIfNeeded(emit);

      case LocationPermissionOutcome.denied:
        _awaitingSettingsReturn = false;
        emit(
          state.copyWith(
            isResolvingLocation: false,
            isLocationOverlay: false,
            resolvedLocation: location,
            locationPromptOutcome: notifyOnFailure ? location.outcome : null,
            locationPromptSequence: notifyOnFailure
                ? state.locationPromptSequence + 1
                : state.locationPromptSequence,
          ),
        );
        await _revertToDefaultCityIfNeeded(emit);

      case LocationPermissionOutcome.unavailable:
        _awaitingSettingsReturn = false;
        final bool keepExisting = state.activeDestination != null &&
            (state.resolvedLocation?.isFromDevice ?? false);
        emit(
          state.copyWith(
            isResolvingLocation: false,
            isLocationOverlay: false,
            resolvedLocation: keepExisting ? state.resolvedLocation : location,
            locationPromptOutcome: notifyOnFailure ? location.outcome : null,
            locationPromptSequence: notifyOnFailure
                ? state.locationPromptSequence + 1
                : state.locationPromptSequence,
          ),
        );
        if (!keepExisting) {
          await _revertToDefaultCityIfNeeded(emit);
        }
    }
  }

  Future<void> _loadSection<T>({
    required Emitter<ExploreState> emit,
    required ExploreSectionData<T> Function(ExploreState state) readSection,
    required ExploreState Function(
      ExploreState state,
      ExploreSectionData<T> section,
    ) writeSection,
    required Future<ExploreFeedResult<T>> Function() fetch,
    bool preserveExistingContent = false,
  }) async {
    if (!preserveExistingContent) {
      emit(
        writeSection(
          state,
          readSection(state).copyWith(
            status: ExploreSectionStatus.loading,
            clearError: true,
          ),
        ),
      );
    }
    try {
      final ExploreFeedResult<T> result = await fetch();
      if (emit.isDone) return;
      emit(
        writeSection(
          state,
          ExploreSectionData<T>(
            status: ExploreSectionStatus.loaded,
            items: result.items,
            isFromCache: result.isFromCache,
            cachedAt: result.cachedAt,
            totalCount: result.totalCount ?? result.items.length,
            pageNumber: result.pageNumber,
            hasMore: result.hasMore,
          ),
        ),
      );
    } catch (err) {
      if (emit.isDone) return;
      emit(
        writeSection(
          state,
          readSection(state).copyWith(
            status: ExploreSectionStatus.failure,
            errorKey: _mapErrorKey(err),
          ),
        ).copyWith(
          rateLimitRetryAfterSeconds:
              err is RateLimitApiException ? err.retryAfter?.inSeconds : null,
        ),
      );
    }
  }

  Future<void> _loadDestinations(
    Emitter<ExploreState> emit, {
    required bool useCache,
  }) {
    final String targetCountry = state.activeDestination?.country ??
        state.resolvedLocation?.country ??
        ApiConfig.defaultCountry;
    final String? targetCountryCode = state.activeDestination?.countryCode;
    return _loadSection<DestinationItem>(
      emit: emit,
      readSection: (ExploreState s) => s.destinations,
      writeSection: (ExploreState s, ExploreSectionData<DestinationItem> sec) =>
          s.copyWith(destinations: sec),
      fetch: () => _exploreRepository.getPopularDestinations(
        country: targetCountry,
        countryCode: targetCountryCode,
        useCache: useCache,
      ),
    );
  }

  Future<void> _loadCategories(
    Emitter<ExploreState> emit,
    DestinationItem destination, {
    required bool useCache,
  }) async {
    try {
      final ExploreFeedResult<ExploreFilterCategory> result =
          await _exploreRepository.getAvailableCategories(
        destination: destination,
        arrivalDate: state.arrivalDate,
        departureDate: state.departureDate,
        useCache: useCache,
      );
      if (emit.isDone) return;
      if (result.items.isNotEmpty) {
        emit(state.copyWith(categories: result.items));
      }
    } catch (_) {
      // Fall back silently to ExploreState.defaultCategories so chips stay usable.
    }
  }

  /// Fetches stays once via `getCategoryStays` (`StayCategory.all`, `sortBy: null`)
  /// and locally curates `featured`, `topRated`, and `categoryStays` to conserve
  /// RapidAPI quota while preventing duplicate section lists.
  Future<void> _loadStaySections(
    Emitter<ExploreState> emit,
    DestinationItem destination, {
    required bool useCache,
    bool preserveExistingContent = false,
  }) async {
    if (!preserveExistingContent) {
      emit(
        state.copyWith(
          featured: state.featured.copyWith(
            status: ExploreSectionStatus.loading,
            clearError: true,
          ),
          topRated: state.topRated.copyWith(
            status: ExploreSectionStatus.loading,
            clearError: true,
          ),
          categoryStays: state.categoryStays.copyWith(
            status: ExploreSectionStatus.loading,
            clearError: true,
          ),
        ),
      );
    }
    try {
      final ExploreFeedResult<StayListing> result =
          await _exploreRepository.getCategoryStays(
        destination: destination,
        arrivalDate: state.arrivalDate,
        departureDate: state.departureDate,
        category: StayCategory.all,
        useCache: useCache,
      );
      final ExploreFeedResult<StayListing> previewResult = useCache
          ? await _exploreRepository.getDetailPreviewStays(
              destination: destination,
              arrivalDate: state.arrivalDate,
              departureDate: state.departureDate,
              useCache: true,
            )
          : const ExploreFeedResult<StayListing>(
              items: <StayListing>[],
              isFromCache: false,
            );
      if (emit.isDone) return;

      final List<StayListing> basePool =
          List<StayListing>.unmodifiable(result.items);
      final int sectionTotal = result.totalCount ?? basePool.length;

      emit(
        _applyCuratedSections(
          state.copyWith(
            baseStayPool: basePool,
            baseTotalCount: sectionTotal,
            baseHasMore: result.hasMore,
            baseIsFromCache: result.isFromCache,
            baseCachedAt: result.cachedAt,
            detailPreview: ExploreSectionData<StayListing>(
              status: ExploreSectionStatus.loaded,
              items: previewResult.items,
              isFromCache: previewResult.isFromCache,
              cachedAt: previewResult.cachedAt,
              totalCount: previewResult.items.length,
              pageNumber: 1,
              hasMore: false,
            ),
          ),
          basePool: basePool,
          category: state.selectedCategory,
          isFromCache: result.isFromCache,
          cachedAt: result.cachedAt,
          baseTotalCount: sectionTotal,
          basePageNumber: result.pageNumber,
          baseHasMore: result.hasMore,
        ),
      );
    } catch (err) {
      if (emit.isDone) return;
      final ExploreErrorKey errorKey = _mapErrorKey(err);
      emit(
        state.copyWith(
          rateLimitRetryAfterSeconds:
              err is RateLimitApiException ? err.retryAfter?.inSeconds : null,
          featured: state.featured.copyWith(
            status: ExploreSectionStatus.failure,
            errorKey: errorKey,
          ),
          topRated: state.topRated.copyWith(
            status: ExploreSectionStatus.failure,
            errorKey: errorKey,
          ),
          categoryStays: state.categoryStays.copyWith(
            status: ExploreSectionStatus.failure,
            errorKey: errorKey,
          ),
        ),
      );
    }
  }

  Future<void> _onSectionEnsureLoaded(
    ExploreSectionEnsureLoaded event,
    Emitter<ExploreState> emit,
  ) async {
    if (event.section == ExploreSectionKind.destinations) {
      if (state.destinations.status == ExploreSectionStatus.loaded ||
          state.destinations.status == ExploreSectionStatus.loading) {
        return;
      }
      await _loadDestinations(emit, useCache: AppConstants.useExploreCache);
      return;
    }

    final ExploreSectionData<StayListing> current =
        state.staySectionFor(event.section);
    if (current.status == ExploreSectionStatus.loaded ||
        current.status == ExploreSectionStatus.loading) {
      return;
    }

    DestinationItem? dest = state.activeDestination;
    if (dest == null) {
      final ResolvedLocation loc = state.resolvedLocation ??
          await _locationService.resolveCityAndCountry();
      if (emit.isDone) return;
      emit(state.copyWith(resolvedLocation: loc));
      try {
        dest = await _exploreRepository.resolvePrimaryDestination(
          city: loc.city,
          country: loc.country,
          useCache: AppConstants.useExploreCache,
        );
      } on ApiException catch (err) {
        if (emit.isDone) return;
        final ExploreErrorKey errorKey = _mapErrorKey(err);
        emit(
          _writeStaySection(
            state,
            event.section,
            current.copyWith(
              status: ExploreSectionStatus.failure,
              errorKey: errorKey,
            ),
          ).copyWith(
            rateLimitRetryAfterSeconds:
                err is RateLimitApiException ? err.retryAfter?.inSeconds : null,
          ),
        );
        return;
      } catch (_) {
        dest = _fallbackDestination(loc);
      }
      if (emit.isDone) return;
      emit(state.copyWith(activeDestination: dest));
    }

    await _loadStaySections(
      emit,
      dest,
      useCache: AppConstants.useExploreCache,
    );
  }

  Future<void> _onSectionLoadMoreRequested(
    ExploreSectionLoadMoreRequested event,
    Emitter<ExploreState> emit,
  ) async {
    if (event.section == ExploreSectionKind.destinations ||
        event.section == ExploreSectionKind.detailPreview) {
      return;
    }

    final ExploreSectionData<StayListing> section =
        state.staySectionFor(event.section);
    if (section.status != ExploreSectionStatus.loaded ||
        !section.hasMore ||
        section.isLoadingMore ||
        section.errorKey != null ||
        section.loadMoreErrorKey != null) {
      return;
    }

    final DestinationItem? dest = state.activeDestination;
    if (dest == null) return;

    emit(
      _writeStaySection(
        state,
        event.section,
        section.copyWith(
          isLoadingMore: true,
          clearLoadMoreError: true,
        ),
      ).copyWith(clearRateLimitRetryAfter: true),
    );

    final int nextPage = section.pageNumber + 1;
    try {
      final ExploreFeedResult<StayListing> page = switch (event.section) {
        ExploreSectionKind.featured =>
          await _exploreRepository.getFeaturedStays(
            destination: dest,
            arrivalDate: state.arrivalDate,
            departureDate: state.departureDate,
            category: state.selectedCategory,
            pageNumber: nextPage,
            useCache: AppConstants.useExploreCache,
          ),
        ExploreSectionKind.topRated =>
          await _exploreRepository.getTopRatedStays(
            destination: dest,
            arrivalDate: state.arrivalDate,
            departureDate: state.departureDate,
            category: state.selectedCategory,
            pageNumber: nextPage,
            useCache: AppConstants.useExploreCache,
          ),
        ExploreSectionKind.categoryStays ||
        ExploreSectionKind.detailPreview ||
        ExploreSectionKind.destinations =>
          await _exploreRepository.getCategoryStays(
            destination: dest,
            arrivalDate: state.arrivalDate,
            departureDate: state.departureDate,
            category: state.selectedCategory,
            pageNumber: nextPage,
            useCache: AppConstants.useExploreCache,
          ),
      };
      if (emit.isDone) return;

      final Set<String> seenIds =
          section.items.map((StayListing item) => item.id).toSet();
      final List<StayListing> newlyAdded = page.items
          .where((StayListing item) => !seenIds.contains(item.id))
          .toList(growable: false);
      final List<StayListing> merged = List<StayListing>.unmodifiable(
        <StayListing>[...section.items, ...newlyAdded],
      );
      final int reportedTotal = page.totalCount ?? section.totalCount;
      final int effectiveTotal =
          reportedTotal > merged.length ? reportedTotal : merged.length;

      emit(
        _writeStaySection(
          state,
          event.section,
          section.copyWith(
            items: merged,
            totalCount: effectiveTotal,
            pageNumber: nextPage,
            hasMore: page.hasMore && newlyAdded.isNotEmpty,
            isLoadingMore: false,
            clearLoadMoreError: true,
          ),
        ),
      );
    } catch (err) {
      if (emit.isDone) return;
      emit(
        _writeStaySection(
          state,
          event.section,
          section.copyWith(
            isLoadingMore: false,
            loadMoreErrorKey: _mapErrorKey(err),
          ),
        ).copyWith(
          rateLimitRetryAfterSeconds:
              err is RateLimitApiException ? err.retryAfter?.inSeconds : null,
        ),
      );
    }
  }

  Future<void> _onSectionLoadMoreRetried(
    ExploreSectionLoadMoreRetried event,
    Emitter<ExploreState> emit,
  ) async {
    if (event.section == ExploreSectionKind.destinations ||
        event.section == ExploreSectionKind.detailPreview) {
      return;
    }
    final ExploreSectionData<StayListing> section =
        state.staySectionFor(event.section);
    if (section.isLoadingMore || !section.hasMore) return;

    emit(
      _writeStaySection(
        state,
        event.section,
        section.copyWith(clearLoadMoreError: true),
      ).copyWith(clearRateLimitRetryAfter: true),
    );
    await _onSectionLoadMoreRequested(
      ExploreSectionLoadMoreRequested(event.section),
      emit,
    );
  }

  static ExploreState _applyCuratedSections(
    ExploreState state, {
    required List<StayListing> basePool,
    required StayCategory category,
    required bool isFromCache,
    required DateTime? cachedAt,
    required int baseTotalCount,
    required int basePageNumber,
    required bool baseHasMore,
  }) {
    final ({
      List<StayListing> featured,
      List<StayListing> topRated,
      List<StayListing> categoryStays,
    }) curated = curateExploreStaySections(
      basePool,
      category: category,
      featuredMinScore: AppConstants.featuredMinReviewScore,
      topRatedMinScore: AppConstants.topRatedMinReviewScore,
    );

    ExploreSectionData<StayListing> buildSlice(List<StayListing> items) {
      final bool isTrimmedLocally =
          category != StayCategory.all || items.length < basePool.length;
      final bool hasMore = !isFromCache && !isTrimmedLocally && baseHasMore;
      final int total = hasMore ? baseTotalCount : items.length;
      return ExploreSectionData<StayListing>(
        status: ExploreSectionStatus.loaded,
        items: items,
        isFromCache: isFromCache,
        cachedAt: cachedAt,
        totalCount: total,
        pageNumber: basePageNumber,
        hasMore: hasMore,
      );
    }

    return state.copyWith(
      featured: buildSlice(curated.featured),
      topRated: buildSlice(curated.topRated),
      categoryStays: buildSlice(curated.categoryStays),
    );
  }

  static ExploreState _writeStaySection(
    ExploreState state,
    ExploreSectionKind kind,
    ExploreSectionData<StayListing> next,
  ) {
    return switch (kind) {
      ExploreSectionKind.detailPreview => state.copyWith(detailPreview: next),
      ExploreSectionKind.featured => state.copyWith(featured: next),
      ExploreSectionKind.topRated => state.copyWith(topRated: next),
      ExploreSectionKind.categoryStays ||
      ExploreSectionKind.destinations =>
        state.copyWith(categoryStays: next),
    };
  }

  static bool _isSameCityAndCountry(
    DestinationItem? dest,
    String city,
    String country,
  ) {
    if (dest == null) return false;
    final String normCity = city.trim().toLowerCase();
    final String destCity =
        (dest.cityName.trim().isNotEmpty ? dest.cityName : dest.name)
            .trim()
            .toLowerCase();
    if (normCity.isEmpty || destCity != normCity) return false;
    final String normCountry = country.trim().toLowerCase();
    final String destCountry = dest.country.trim().toLowerCase();
    return normCountry.isEmpty ||
        destCountry.isEmpty ||
        destCountry == normCountry;
  }

  static DestinationItem _fallbackDestination(ResolvedLocation location) {
    final String city =
        location.city.isNotEmpty ? location.city : ApiConfig.defaultCity;
    final String country = location.country.isNotEmpty
        ? location.country
        : ApiConfig.defaultCountry;
    return DestinationItem(
      destId: '-2092174',
      searchType: 'city',
      name: city,
      cityName: city,
      country: country,
      countryCode: 'in',
      label: '$city, $country',
    );
  }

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

  @override
  Future<void> close() {
    // Keep _now reference harmless; no unmanaged controllers remain.
    _now;
    return super.close();
  }
}
