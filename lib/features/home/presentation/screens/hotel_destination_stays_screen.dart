import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/constants/app_assets.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';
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
  late final ValueNotifier<Map<String, String?>> _filterNotifier;
  List<HotelSearchItemEntity>? hotelStays;

  @override
  void initState() {
    super.initState();
    _filterNotifier = ValueNotifier({
      'arrival': widget.arrivalDate,
      'departure': widget.departureDate,
    });
    hotelStays = [];
    _loadStays();
  }

  @override
  void dispose() {
    _filterNotifier.dispose();
    super.dispose();
  }

  void _loadStays() {
    context.read<HotelStaysCubit>().loadStay(
      destId: widget.destId,
      searchType: widget.searchType,
      arrivalDate: _filterNotifier.value['arrival'],
      departureDate: _filterNotifier.value['departure'],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HotelStaysCubit, HotelStaysState>(
      listener: (context, state) {
        if (state is HotelStaysLoading &&
            (hotelStays != null && hotelStays!.isNotEmpty)) {
          // Full screen loading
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
                arrivalDate: _filterNotifier.value['arrival'],
                departureDate: _filterNotifier.value['departure'],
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
        backgroundColor: Colors.transparent,
        body: AppBackground(
          child: SafeArea(
            bottom: false,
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
                  // Header Row
                  Row(
                    children: [
                      InkWell(
                        onTap: () {
                          if (context.canPop()) {
                            context.pop();
                          }
                        },
                        child: Icon(
                          Icons.arrow_back,
                          size: context.textTheme.headlineMedium?.fontSize,
                        ),
                      ),
                      const SizedBox(width: AppDimens.spacingSmall),
                      Expanded(
                        child: Text(
                          AppLocale.availableStays.getString(context),
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      // Filter Button wrapped in ValueListenableBuilder instead of setState
                      ValueListenableBuilder<Map<String, String?>>(
                        valueListenable: _filterNotifier,
                        builder: (context, filterState, child) {
                          final hasActiveFilter =
                              filterState['arrival'] != null;
                          return IconButton(
                            icon: Badge(
                              isLabelVisible: hasActiveFilter,
                              smallSize: context.textTheme.bodySmall?.fontSize,
                              child: const Icon(Icons.tune_rounded),
                            ),
                            onPressed: () async {
                              final result =
                                  await showModalBottomSheet<
                                    Map<String, dynamic>
                                  >(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (bottomSheetContext) =>
                                        FilterBottomSheet(
                                          destId: widget.destId,
                                          searchType: widget.searchType,
                                          initialArrivalDate:
                                              filterState['arrival'],
                                          initialDepartureDate:
                                              filterState['departure'],
                                        ),
                                  );

                              if (result != null) {
                                if (result['clear'] == true) {
                                  _filterNotifier.value = {
                                    'arrival': null,
                                    'departure': null,
                                  };
                                } else {
                                  _filterNotifier.value = {
                                    'arrival': result['arrival'] as String?,
                                    'departure': result['departure'] as String?,
                                  };
                                }
                                _loadStays();
                              }
                            },
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.spacingSmall),
                  Expanded(
                    child: BlocBuilder<HotelStaysCubit, HotelStaysState>(
                      builder: (context, state) {
                        if (state is HotelStaysInitial ||
                            (state is HotelStaysLoading &&
                                (hotelStays == null || hotelStays!.isEmpty))) {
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
                                _filterNotifier.value = {
                                  'arrival': null,
                                  'departure': null,
                                };
                                _loadStays();
                              },
                            );
                          }
                          return _StaysListView(
                            hotels: hotelStays!,
                            dest: widget.destId,
                            search: widget.searchType,
                            arrival: _filterNotifier.value['arrival'],
                            departure: _filterNotifier.value['departure'],
                          );
                        }
                        return const SizedBox.shrink();
                      },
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingMedium),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Look up the dynamic error translation key (e.g. 'network_error') in the localization map
            ImageView(
              image: ImageViewData.asset(AppAssets.placeholder),
              width: context.screenWidth * 0.3,
              height: context.screenWidth * 0.3,
            ),
            const SizedBox(height: AppDimens.paddingSmall),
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
      iconChild: ImageView(image: ImageViewData.asset(AppAssets.placeholder)),
    );
  }
}

/// A private stateless widget to render the loaded list of hotels.
class _StaysListView extends StatelessWidget {
  final List<HotelSearchItemEntity> hotels;
  final String dest;
  final String search;
  final String? arrival;
  final String? departure;

  const _StaysListView({
    required this.hotels,
    required this.dest,
    required this.search,
    this.arrival,
    this.departure,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        // Future refactoring can trigger a cubit reload here if needed.
        context.read<HotelStaysCubit>().loadStay(
          destId: dest,
          searchType: search,
          arrivalDate: arrival,
          departureDate: departure,
        );
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: hotels.length,
        separatorBuilder: (_, _) =>
            const SizedBox(height: AppDimens.paddingSmall),
        itemBuilder: (context, index) {
          return HotelStayCard(hotel: hotels[index]);
        },
      ),
    );
  }
}
