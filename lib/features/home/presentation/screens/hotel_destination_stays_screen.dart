import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../shared/widgets/custom_shimmer.dart';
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

  @override
  void initState() {
    super.initState();
    _filterNotifier = ValueNotifier({
      'arrival': widget.arrivalDate,
      'departure': widget.departureDate,
    });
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
    return Scaffold(
      body: SafeArea(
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
                    child: const Icon(Icons.arrow_back),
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
                      final hasActiveFilter = filterState['arrival'] != null;
                      return IconButton(
                        icon: Badge(
                          isLabelVisible: hasActiveFilter,
                          smallSize: 10,
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: const Icon(Icons.tune_rounded),
                        ),
                        onPressed: () async {
                          final result =
                              await showModalBottomSheet<Map<String, dynamic>>(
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
              Expanded(
                child: BlocBuilder<HotelStaysCubit, HotelStaysState>(
                  builder: (context, state) {
                    if (state is HotelStaysInitial ||
                        state is HotelStaysLoading) {
                      return const CustomShimmer(
                        itemCount: 4,
                        child: HotelStayCardSkeleton(),
                      );
                    }

                    if (state is HotelStaysFailure) {
                      return _StaysErrorView(
                        message: state.failureMsg,
                        onRetry: _loadStays,
                      );
                    }

                    if (state is HotelStaysLoaded) {
                      final hotels = state.hotels;
                      if (hotels.isEmpty) {
                        return const _StaysEmptyView();
                      }
                      return _StaysListView(hotels: hotels);
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: AppDimens.spacingMedium),
          ElevatedButton(
            onPressed: onRetry,
            child: Text(AppLocale.retry.getString(context)),
          ),
        ],
      ),
    );
  }
}

/// A private stateless widget to render the empty state cleanly.
class _StaysEmptyView extends StatelessWidget {
  const _StaysEmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(child: Text(AppLocale.noStaysFound.getString(context)));
  }
}

/// A private stateless widget to render the loaded list of hotels.
class _StaysListView extends StatelessWidget {
  final List<HotelSearchItemEntity> hotels;

  const _StaysListView({required this.hotels});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppDimens.paddingMedium),
      child: RefreshIndicator(
        onRefresh: () async {
          // Future refactoring can trigger a cubit reload here if needed.
          await Future.delayed(const Duration(seconds: 1));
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
      ),
    );
  }
}
