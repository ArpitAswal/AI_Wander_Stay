import 'dart:developer' as developer;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/extensions/app_strings.dart';
import '../../../../core/extensions/inbuilt_widget_extension.dart';
import '../cubit/home_cubit.dart';
import '../widgets/city_search.dart';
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName ?? user?.email ?? '';

    return BlocListener<HomeCubit, HomeState>(
      listenWhen: (previous, current) =>
          current is HomeLocationRequested || current is HomeLocationDenied,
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
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(context.strings.homeTitle)),
        body: Padding(
          padding: const EdgeInsets.all(AppDimens.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${context.strings.helloMessage} $displayName'.trim(),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppDimens.paddingMedium),
              const CitySearchBar(), // Search bar stays stateful so the controller can be disposed cleanly.
              const SizedBox(height: AppDimens.paddingMedium),
              Expanded(
                child: BlocBuilder<HomeCubit, HomeState>(
                  builder: (context, state) {
                    if (state is HomeLoading) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: AppDimens.paddingMedium),
                            Text(
                              '${context.strings.loadingStaysFor} ${state.query}',
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      );
                    } else if (state is HomeFailure) {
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
                                context.strings[state.message],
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
                    } else if (state is HomeLoaded) {
                      return RefreshIndicator(
                        onRefresh: () async {
                          // Re-runs the active Booking.com search without the user retyping the destination.
                          await context
                              .read<HomeCubit>()
                              .refreshCurrentSearch();
                        },
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: state.offers.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppDimens.paddingSmall),
                          itemBuilder: (context, index) =>
                              HotelOfferCard(offer: state.offers[index]),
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
      ),
    );
  }
}
