import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/extensions/app_strings.dart';
import '../cubit/home_cubit.dart';
import '../widgets/city_search.dart';
import '../widgets/hotel_card.dart';

/// Screen widget for the primary application Home view.
///
/// In compliance with Clean Architecture and the routing restructure of Phase 4,
/// this screen is a pure presentation component. It relies on the global session state
/// managed at the app level. Authentication actions (like sign out) are owned exclusively
/// by the Profile section, keeping the Home codebase decoupled.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName ?? user?.email ?? '';

    return BlocListener<HomeCubit, HomeState>(
      listenWhen: (previous, current) => current is HomeLocationRequested,
      listener: (context, state) {
        if (state is HomeLocationRequested) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (dialogContext) {
              return AlertDialog(
                title: const Text('Location Required'),
                content: const Text(
                  'We need your location to find precise hotel data near you. '
                  'Please allow location access on the next screen.',
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      context.read<HomeCubit>().proceedWithLocation();
                    },
                    child: const Text('Continue'),
                  ),
                ],
              );
            },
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
                              Text(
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
