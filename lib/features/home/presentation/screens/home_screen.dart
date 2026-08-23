import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import '../../../../core/utils/status_message.dart';
import '../../domain/entities/hotel_destination_entity.dart';
import '../cubit/home_cubit.dart';
import '../widgets/hotel_card.dart';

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
  }

  Future<void> checkPermission(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed && _didOpenSettings) {
      _didOpenSettings = false;
      final cubit = context.read<HomeCubit>();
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
    return BlocListener<HomeCubit, HomeState>(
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
              context.read<HomeCubit>().openSetting();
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
              context.read<HomeCubit>().proceedWithLocation();
              if (context.canPop()) {
                context.pop();
              }
            },
            title: context.strings.locationPermissionOff,
            subtitle: context.strings.enableLocationRationale,
            btnLabel: context.strings.enableLabel,
            btnTextStyle: context.textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          );
        } else if (state is HomeFailure && state.oldOffers != null) {
          // Transient error: data exists, just show a snackbar
          context.hideLoading();
        } else if (state is HomeLoading) {
          // Full screen loading
          return context.showLoading(message: context.strings.updatingStays);
        } else {
          context.hideLoading();
        }
      },
      child: Scaffold(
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        context.strings.welcomeMessage,
                        textAlign: TextAlign.center,
                        style:
                            context.textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: context.theme.colorScheme.primary,
                            ) ??
                            const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    const SizedBox(width: AppDimens.paddingSmall),
                    ImageView(
                      image: ImageViewData.asset(AppAssets.placeholder),
                      width: context.textTheme.displaySmall?.fontSize,
                      height: context.textTheme.displaySmall?.fontSize,
                      alignment: AlignmentGeometry.center,
                    ),
                  ],
                ),
                _SearchBar(controller: _searchController),
                Expanded(
                  child: BlocBuilder<HomeCubit, HomeState>(
                    builder: (context, state) {
                      List<HotelDestinationItemEntity>? offersToShow;
                      if (state is HomeLoaded) {
                        offersToShow = state.offers;
                      } else if (state is HomeLoading &&
                          state.oldOffers != null) {
                        offersToShow = state.oldOffers;
                      } else if (state is HomeFailure &&
                          state.oldOffers != null) {
                        offersToShow = state.oldOffers;
                        final errorMsg =
                            context.strings[state.message] as String? ?? state.message;
                        debugPrint("errorMsg -> $errorMsg");
                        MessageConfig(message: errorMsg, type: MessageType.error);
                      } else if (state is HomeFailure &&
                          state.oldOffers == null) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(
                              AppDimens.paddingMedium,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.travel_explore_outlined,
                                  size: 48,
                                  color: Theme.of(context).colorScheme.error,
                                ),
                                const SizedBox(height: AppDimens.paddingSmall),
                                // Look up the dynamic error translation key (e.g. 'network_error') in the localization map
                                Text(
                                  // Fix dead code warning here
                                  context.strings[state.message] as String? ??
                                      state.message,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: AppDimens.paddingSmall),
                                Text(
                                  '${context.strings.searchAgainFor} ${state.query}',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      if (offersToShow != null) {
                        return RefreshIndicator(
                          onRefresh: () async {
                            // Re-runs the active Booking.com search without the user retyping the destination.
                            await context.read<HomeCubit>().searchWithQuery(
                              _searchController.text,
                            );
                          },
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: offersToShow.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppDimens.paddingSmall),
                            itemBuilder: (context, index) =>
                                HotelOfferCard(offer: offersToShow![index]),
                          ),
                        );
                      }

                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ],
            ),
          ),
        ), // Close SafeArea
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
                context.read<HomeCubit>().searchWithQuery(val);
              }
            },
          );
        },
      ),
    );
  }
}
