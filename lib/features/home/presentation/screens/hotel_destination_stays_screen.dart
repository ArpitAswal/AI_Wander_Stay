import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/constants/app_assets.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';
import 'package:wander_stay/features/home/domain/models/stay_filters_model.dart';
import 'package:wander_stay/shared/models/image_view_model.dart';
import 'package:wander_stay/shared/widgets/image_view.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/extensions/app_strings.dart';
import '../../../../core/extensions/inbuilt_widget_extension.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/utils/loading_overlay.dart';
import '../../../../core/utils/status_message.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/custom_shimmer.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../domain/entities/hotel_search_entity.dart';
import '../cubit/hotel_stays_cubit.dart';
import '../cubit/hotel_stays_state.dart';
import '../widgets/hotel_stay_card.dart';
import '../widgets/hotel_stay_card_skeleton.dart';
import '../widgets/filter_bottom_sheet.dart';

/// Screen that displays a list of available hotels (stays) for a chosen destination.
class HotelDestinationStaysScreen extends StatefulWidget {
  final String destId;
  final String searchType;
  final String? arrivalDate;
  final String? departureDate;

  const HotelDestinationStaysScreen({
    super.key,
    required this.destId,
    required this.searchType,
    this.arrivalDate,
    this.departureDate,
  });

  @override
  State<HotelDestinationStaysScreen> createState() =>
      _HotelDestinationStaysScreenState();
}

class _HotelDestinationStaysScreenState
    extends State<HotelDestinationStaysScreen> {
  /// Reactive filter state — managed without setState via ValueNotifier.
  late final ValueNotifier<StayFiltersModel> _filtersNotifier;
  List<HotelSearchItemEntity>? hotelStays;

  @override
  void initState() {
    super.initState();
    _filtersNotifier = ValueNotifier(
      StayFiltersModel(
        arrivalDate: widget.arrivalDate,
        departureDate: widget.departureDate,
      ),
    );
    hotelStays = [];
    _loadStays();
  }

  @override
  void dispose() {
    _filtersNotifier.dispose();
    super.dispose();
  }

  /// Resolves the current locale code from the active [FlutterLocalization] instance.
  String get _currentLocaleCode =>
      FlutterLocalization.instance.currentLocale?.languageCode ?? 'en';

  void _loadStays() {
    context.read<HotelStaysCubit>().loadStay(
      destId: widget.destId,
      searchType: widget.searchType,
      localeCode: _currentLocaleCode,
      filters: _filtersNotifier.value,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HotelStaysCubit, HotelStaysState>(
      listener: (context, state) {
        if (state is HotelStaysLoading &&
            (hotelStays != null && hotelStays!.isNotEmpty)) {
          context.showLoading(message: context.strings.updatingStays);
        } else if (state is HotelStaysFailure &&
            (hotelStays != null && hotelStays!.isNotEmpty)) {
          context.hideLoading();
          context.showError(
            state.failureMsg,
            actionLabel: context.strings.retry,
            onAction: () {
              context.read<HotelStaysCubit>().loadStay(
                destId: widget.destId,
                searchType: widget.searchType,
                localeCode: _currentLocaleCode,
                filters: _filtersNotifier.value,
              );
            },
          );
        } else if (state is HotelStaysLoaded) {
          context.hideLoading();
          hotelStays = state.hotels;
        } else {
          context.hideLoading();
        }
      },
      child: Scaffold(
        body: AppBackground(
          showAmbientGlows: false,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.paddingMedium,
                AppDimens.paddingMedium,
                AppDimens.paddingMedium,
                0,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header Row ──────────────────────────────────────────
                  Row(
                    children: [
                      InkWell(
                        onTap: () {
                          if (context.canPop()) context.pop();
                        },
                        child: Icon(
                          Icons.arrow_back,
                          size: context.textTheme.headlineMedium?.fontSize,
                          color: context.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: AppDimens.spacingSmall),
                      Expanded(
                        child: Text(
                          AppLocale.availableStays.getString(context),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ),
                      // Filter icon — badge when any filter is active
                      ValueListenableBuilder<StayFiltersModel>(
                        valueListenable: _filtersNotifier,
                        builder: (context, filters, _) {
                          return IconButton(
                            icon: Badge(
                              isLabelVisible: filters.hasActiveFilter,
                              smallSize: context.textTheme.bodySmall?.fontSize,
                              backgroundColor:
                                  context.colorScheme.primaryContainer,
                              child: Icon(
                                Icons.tune_rounded,
                                color: context.colorScheme.primary,
                              ),
                            ),
                            onPressed: () async {
                              final localeCode = _currentLocaleCode;
                              final localeConfig = LocaleApiConfig.fromLocale(
                                localeCode,
                              );

                              final result =
                                  await showModalBottomSheet<StayFiltersModel>(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (_) => Padding(
                                      padding: EdgeInsets.only(
                                        bottom: MediaQuery.of(
                                          context,
                                        ).viewInsets.bottom,
                                      ),
                                      child: FilterBottomSheet(
                                        initialFilters: filters,
                                        localeConfig: localeConfig,
                                      ),
                                    ),
                                  );

                              if (result != null &&
                                  _filtersNotifier.value != result) {
                                _filtersNotifier.value = result;
                                _loadStays();
                              }
                            },
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.spacingSmall),

                  // ── Content ─────────────────────────────────────────────
                  Expanded(
                    child: Center(
                      child: BlocBuilder<HotelStaysCubit, HotelStaysState>(
                        builder: (context, state) {
                          if (state is HotelStaysInitial ||
                              (state is HotelStaysLoading &&
                                  (hotelStays == null ||
                                      hotelStays!.isEmpty))) {
                            return CustomShimmer(
                              itemCount: 4,
                              physics: const AlwaysScrollableScrollPhysics(),
                              itemWrapper: (context, shimmerChild) =>
                                  HotelStayCardSkeleton(child: shimmerChild),
                              child: const HotelStayCardSkeletonContent(),
                            );
                          }

                          if (state is HotelStaysFailure) {
                            return _StaysErrorView(
                              message: state.failureMsg,
                              onRetry: _loadStays,
                            );
                          }

                          if (hotelStays != null) {
                            if (hotelStays!.isEmpty) {
                              return _StaysEmptyView(
                                onResetFilters: () {
                                  _filtersNotifier.value =
                                      StayFiltersModel.defaultFilters();
                                  _loadStays();
                                },
                              );
                            }
                            return _StaysListView(
                              hotels: hotelStays!,
                              dest: widget.destId,
                              search: widget.searchType,
                              localeCode: _currentLocaleCode,
                              filters: _filtersNotifier.value,
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A private stateless widget to render the error state cleanly.
class _StaysErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _StaysErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingMedium),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ImageView(
            image: ImageViewData.asset(AppAssets.placeholder),
            width: context.screenWidth * 0.4,
            height: context.screenWidth * 0.4,
            fit: BoxFit.contain,
            alignment: AlignmentGeometry.center,
            color: context.colorScheme.primary,
          ),
          context.themedDangerButton(
            label: context.strings.retry,
            onPressed: onRetry,
            width: context.screenWidth * 0.3,
            icon: Icons.travel_explore_outlined,
          ),
          const SizedBox(height: AppDimens.paddingSmall),
          Text(
            context.strings[message] ?? message,
            style: context.textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// A private stateless widget to render the animated empty state.
class _StaysEmptyView extends StatelessWidget {
  final VoidCallback onResetFilters;

  const _StaysEmptyView({required this.onResetFilters});

  @override
  Widget build(BuildContext context) {
    return EmptyStateView(
      title: AppLocale.noStaysAvailableTitle.getString(context),
      subtitle: AppLocale.noStaysAvailableSubtitle.getString(context),
      primaryButtonLabel: AppLocale.resetFilters.getString(context),
      primaryButtonIcon: Icons.filter_alt_off_rounded,
      onPrimaryAction: onResetFilters,
      iconChild: ImageView(
        image: ImageViewData.asset(AppAssets.placeholder),
        color: Theme.of(context).colorScheme.primary,
        fit: BoxFit.contain,
      ),
    );
  }
}

/// A private stateless widget to render the loaded list of hotels.
class _StaysListView extends StatelessWidget {
  final List<HotelSearchItemEntity> hotels;
  final String dest;
  final String search;
  final String localeCode;
  final StayFiltersModel filters;

  const _StaysListView({
    required this.hotels,
    required this.dest,
    required this.search,
    required this.localeCode,
    required this.filters,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<HotelStaysCubit>().loadStay(
          destId: dest,
          searchType: search,
          localeCode: localeCode,
          filters: filters,
        );
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: hotels.length,
        separatorBuilder: (_, _) =>
            const SizedBox(height: AppDimens.paddingSmall),
        itemBuilder: (context, index) => HotelStayCard(hotel: hotels[index]),
      ),
    );
  }
}
