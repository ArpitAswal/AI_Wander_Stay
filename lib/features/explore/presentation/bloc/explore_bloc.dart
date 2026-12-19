import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/network/api_config.dart';
import 'package:wanderstay/core/network/api_exception.dart';
import 'package:wanderstay/core/services/location_service.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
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
    if (location.outcome == LocationPermissionOutcome.serviceDisabled) {
      final bool opened = await _locationService.openLocationSettings();
      if (emit.isDone) return;
      _awaitingSettingsReturn = opened;
      if (opened) {
        emit(
          state.copyWith(
            isResolvingLocation: false,
            resolvedLocation: location,
          ),
        );
        return;
      }
    }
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

    final bool preserveContent = state.hasLoadedContent;
    final bool showOverlay = _shouldShowFetchingOverlay;
    emit(
      state.copyWith(
        selectedCategory: event.category,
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
    final ResolvedLocation location =
        await _locationService.resolveCityAndCountry(
      requestPermissionIfNeeded: true,
    );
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

    final ResolvedLocation location =
        await _locationService.resolveCityAndCountry(
      requestPermissionIfNeeded: false,
    );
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

  /// Fetches stays once via `getCategoryStays` (`sortBy: null`) and locally
  /// derives `featured`, `topRated`, and `categoryStays` to conserve API quota.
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
        category: state.selectedCategory,
        useCache: useCache,
      );
      if (emit.isDone) return;

      final List<StayListing> featuredItems = List<StayListing>.of(result.items)
        ..sort((StayListing a, StayListing b) {
          final int byReviews = b.reviewCount.compareTo(a.reviewCount);
          if (byReviews != 0) return byReviews;
          return b.rawReviewScore.compareTo(a.rawReviewScore);
        });

      final List<StayListing> topRatedItems = List<StayListing>.of(result.items)
        ..sort((StayListing a, StayListing b) {
          final int byScore = b.rawReviewScore.compareTo(a.rawReviewScore);
          if (byScore != 0) return byScore;
          return b.reviewCount.compareTo(a.reviewCount);
        });

      emit(
        state.copyWith(
          featured: ExploreSectionData<StayListing>(
            status: ExploreSectionStatus.loaded,
            items: featuredItems,
            isFromCache: result.isFromCache,
            cachedAt: result.cachedAt,
          ),
          topRated: ExploreSectionData<StayListing>(
            status: ExploreSectionStatus.loaded,
            items: topRatedItems,
            isFromCache: result.isFromCache,
            cachedAt: result.cachedAt,
          ),
          categoryStays: ExploreSectionData<StayListing>(
            status: ExploreSectionStatus.loaded,
            items: result.items,
            isFromCache: result.isFromCache,
            cachedAt: result.cachedAt,
          ),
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
