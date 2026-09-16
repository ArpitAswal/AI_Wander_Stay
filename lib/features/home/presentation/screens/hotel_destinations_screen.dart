import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:geolocator/geolocator.dart';

import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/constants/app_assets.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';
import 'package:wander_stay/core/utils/loading_overlay.dart';
import 'package:wander_stay/shared/models/image_view_model.dart';
import 'package:wander_stay/shared/widgets/image_view.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/extensions/app_strings.dart';
import '../../../../core/extensions/inbuilt_widget_extension.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/routing/app_routes/route_config.dart';
import '../../../../core/utils/status_message.dart';
import '../../domain/entities/hotel_destination_entity.dart';
import 'package:wander_stay/shared/widgets/custom_shimmer.dart';
import '../../../../shared/widgets/app_background.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../cubit/destination_cubit.dart';
import '../widgets/hotel_destination_card.dart';
import '../widgets/hotel_destination_card_skeleton.dart';

/// Screen widget for the primary application Home view.
///
/// In compliance with Clean Architecture and the routing restructure of Phase 4,
/// this screen is a pure presentation component. It relies on the global session state
/// managed at the app level. Authentication actions (like sign out) are owned exclusively
/// by the Profile section, keeping the Home codebase decoupled.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final AppLifecycleListener _listener;
  bool _didOpenSettings = false;
  final TextEditingController _searchController = TextEditingController();
  List<HotelDestinationItemEntity>? showPlaces;

  @override
  void initState() {
    super.initState();
    // Initialize the listener with explicit callbacks
    _listener = AppLifecycleListener(
      onResume: () => developer.log('App returned to the foreground'),
      onPause: () => developer.log('App is paused in the background'),
      onHide: () => developer.log('App is hidden from view'),
      onInactive: () =>
          developer.log('App lost focus but is partially visible'),
      onDetach: () => developer.log('App is detached from the engine'),
      onRestart: () => developer.log('App is restarting'),
      onShow: () => developer.log('App is showing'),
      onStateChange: (AppLifecycleState state) {
        checkPermission(state);
      },
    );
    showPlaces = [];
  }

  Future<void> checkPermission(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed && _didOpenSettings) {
      _didOpenSettings = false;
      final cubit = context.read<HomeDestinationCubit>();
      final permission = await cubit.getPermission();
      if (!mounted) return;
      if (LocationPermission.always == permission ||
          LocationPermission.whileInUse == permission) {
        cubit.proceedWithLocation();
      }
    }
  }

  @override
  void dispose() {
    _listener.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HomeDestinationCubit, HomeDestinationState>(
      // listenWhen: (previous, current) => current is HomeLocationRequested || current is HomeLocationDenied || current is HomeLoading,
      listener: (context, state) {
        if (state is HomeLocationRequested) {
          context.showRationaleDialog(
            title: context.strings.locationDenied,
            content: context.strings.locationExplanation,
            confirmLabel: context.strings.gotoSettings,
            cancelLabel: context.strings.cancelLabel,
            titleAlign: Alignment.center,
            onConfirm: () {
              _didOpenSettings = true;
              context.read<HomeDestinationCubit>().openSetting();
            },
            onCancel: () {
              if (context.canPop()) {
                context.pop();
              }
            },
          );
        } else if (state is HomeLocationDenied) {
          context.showCustomBottomSheet(
            context: context,
            action: () {
              context.read<HomeDestinationCubit>().proceedWithLocation();
              if (context.canPop()) {
                context.pop();
              }
            },
            title: context.strings.locationPermissionOff,
            subtitle: context.strings.enableLocationRationale,
            btnLabel: context.strings.enableLabel,
            cancelLabel: context.strings.cancelLabel,
            cancelAction: () {
              context.read<HomeDestinationCubit>().searchWithQuery('');
              if (context.canPop()) {
                context.pop();
              }
            },
          );
        } else if (state is HomeLoading &&
            (showPlaces != null && showPlaces!.isNotEmpty)) {
          // Full screen loading
          context.showLoading(message: context.strings.updatingStays);
        } else if (state is HomeFailure &&
            (showPlaces != null && showPlaces!.isNotEmpty)) {
          context.hideLoading();
          context.showError(
            state.message,
            actionLabel: context.strings.retry,
            onAction: () {
              context.read<HomeDestinationCubit>().searchWithQuery(state.query);
            },
          );
        } else if (state is HomeLoaded) {
          context.hideLoading();
          showPlaces = state.offers;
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          context.strings.welcomeMessage,
                          textAlign: TextAlign.start,
                          style:
                              context.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: context.theme.colorScheme.primary,
                              ) ??
                              const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      const SizedBox(width: AppDimens.paddingSmall),
                      ImageView(
                        image: ImageViewData.asset(AppAssets.placeholder),
                        width: context.textTheme.headlineMedium?.fontSize,
                        height: context.textTheme.headlineMedium?.fontSize,
                        alignment: Alignment.center,
                      ),
                    ],
                  ),
                  _SearchBar(controller: _searchController),
                  Expanded(
                    child: Center(
                      child: BlocBuilder<HomeDestinationCubit, HomeDestinationState>(
                        builder: (context, state) {
                          if (state is HomeFailure &&
                              (showPlaces == null || showPlaces!.isEmpty)) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(
                                  AppDimens.paddingMedium,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    // Look up the dynamic error translation key (e.g. 'network_error') in the localization map
                                    ImageView(
                                      image: ImageViewData.asset(
                                        AppAssets.placeholder,
                                      ),
                                      width: context.screenWidth * 0.3,
                                      height: context.screenWidth * 0.3,
                                    ),
                                    const SizedBox(
                                      height: AppDimens.paddingSmall,
                                    ),
                                    context.themedDangerButton(
                                      label: context.strings.retry,
                                      onPressed: () {
                                        context
                                            .read<HomeDestinationCubit>()
                                            .searchWithQuery(state.query);
                                      },
                                      width: context.screenWidth * 0.3,
                                      icon: Icons.travel_explore_outlined,
                                    ),
                                    const SizedBox(
                                      height: AppDimens.paddingSmall,
                                    ),
                                    Text(
                                      context.strings[state.message] ??
                                          state.message,
                                      style: context.textTheme.labelSmall
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.error,
                                          ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          } else if ((state is HomeInitial ||
                                  state is HomeLoading) &&
                              (showPlaces == null || showPlaces!.isEmpty)) {
                            return CustomShimmer(
                              itemCount: 4,
                              physics: const AlwaysScrollableScrollPhysics(),
                              itemWrapper: (context, shimmerChild) => Card(
                                margin: const EdgeInsets.symmetric(
                                  vertical: AppDimens.paddingSmall,
                                ),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    context.screenWidth * 0.06,
                                  ),
                                  side: BorderSide(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .outlineVariant
                                        .withValues(alpha: 0.5),
                                    width: 1,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: shimmerChild,
                              ),
                              child:
                                  const HotelDestinationCardSkeletonContent(),
                            );
                          }

                          if (showPlaces != null) {
                            if (showPlaces!.isEmpty) {
                              return EmptyStateView(
                                iconChild: Icon(
                                  Icons.travel_explore_rounded,
                                  size: context.screenWidth * 0.11,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                title: AppLocale.noDestinationsFoundTitle
                                    .getString(context),
                                subtitle: AppLocale.noDestinationsFoundSubtitle
                                    .getString(context),
                                primaryButtonLabel: AppLocale.clearSearch
                                    .getString(context),
                                primaryButtonIcon: Icons.clear_rounded,
                                onPrimaryAction: () {
                                  _searchController.clear();
                                  context
                                      .read<HomeDestinationCubit>()
                                      .searchWithQuery('');
                                },
                              );
                            }

                            return RefreshIndicator(
                              onRefresh: () async {
                                // Re-runs the active Booking.com search without the user retyping the destination.
                                await context
                                    .read<HomeDestinationCubit>()
                                    .searchWithQuery(_searchController.text);
                              },
                              child: ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                itemCount: showPlaces!.length,
                                separatorBuilder: (_, _) => const SizedBox(
                                  height: AppDimens.paddingSmall,
                                ),
                                itemBuilder: (context, index) => InkWell(
                                  onTap: () {
                                    context.pushNamed(
                                      hotelDestinationRouteName,
                                      queryParameters: {
                                        'dest_id':
                                            showPlaces![index].destinationId,
                                        'search_type':
                                            showPlaces![index].searchType,
                                      },
                                    );
                                  },
                                  child: HotelOfferCard(
                                    offer: showPlaces![index],
                                  ),
                                ),
                              ),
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

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  const _SearchBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    return Container(
      width: context.screenWidth,
      margin: EdgeInsets.symmetric(vertical: AppDimens.paddingMedium),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28.0),
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.black.withValues(alpha: 0.2)
                : Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, child) {
          return context.themedTextField(
            controller: controller,
            hint: context.strings.enterCityCode,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: value.text.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      controller.clear();
                    },
                    icon: const Icon(Icons.clear),
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(28.0),
              borderSide: BorderSide.none, // Hide border
            ),
            inputAction: TextInputAction.search,
            onSubmitted: (val) {
              if (val.isNotEmpty) {
                context.read<HomeDestinationCubit>().searchWithQuery(val);
              }
            },
          );
        },
      ),
    );
  }
}
