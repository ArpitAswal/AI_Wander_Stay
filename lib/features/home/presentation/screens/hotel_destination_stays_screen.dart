import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/features/home/presentation/cubit/hotel_stays_cubit.dart';
import 'package:wander_stay/core/constants/app_dimens.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/extensions/app_strings.dart';
import '../../../../core/extensions/inbuilt_widget_extension.dart';
import '../../../../core/extensions/media_query_extension.dart';
import '../../../../shared/models/image_view_model.dart';
import '../../../../shared/widgets/image_view.dart';
import '../cubit/hotel_stays_state.dart';
import '../widgets/hotel_stay_card.dart';

/// Screen that displays a list of available hotels (stays) for a chosen destination.
class HotelDestinationStaysScreen extends StatefulWidget {
  final String destId;
  final String searchType;

  const HotelDestinationStaysScreen({
    super.key,
    required this.destId,
    required this.searchType,
  });

  @override
  State<HotelDestinationStaysScreen> createState() =>
      _HotelDestinationStaysScreenState();
}

class _HotelDestinationStaysScreenState
    extends State<HotelDestinationStaysScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch hotels on screen load
    context.read<HotelStaysCubit>().loadStay(
      destId: widget.destId,
      searchType: widget.searchType,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Available Stays'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            }
          },
        ),
      ),
      body: BlocBuilder<HotelStaysCubit, HotelStaysState>(
        builder: (context, state) {
          if (state is HotelStaysInitial || state is HotelStaysLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is HotelStaysFailure) {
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
                      onPressed: () {
                        context.read<HotelStaysCubit>().loadStay(
                          destId: widget.destId,
                          searchType: widget.searchType,
                        );
                      },
                      width: context.screenWidth * 0.3,
                      icon: Icons.travel_explore_outlined,
                    ),
                    const SizedBox(height: AppDimens.paddingSmall),
                    Text(
                      context.strings[state.failureMsg] ?? state.failureMsg,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          } else if (state is HotelStaysLoaded) {
            if (state.hotels.isEmpty) {
              return Center(
                child: Text(
                  'No stays found.',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(AppDimens.paddingMedium),
              itemCount: state.hotels.length,
              itemBuilder: (context, index) {
                return HotelStayCard(hotel: state.hotels[index]);
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
