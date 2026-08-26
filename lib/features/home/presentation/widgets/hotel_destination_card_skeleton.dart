import 'package:flutter/material.dart';
import 'package:wander_stay/core/constants/app_dimens.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';

/// A skeleton widget that mimics the layout, sizing, and styling of [HotelOfferCard].

/// The internal skeleton layout block representing the content of [HotelOfferCard].
///
/// Used directly by the [CustomShimmer] list with a static Card item wrapper.
class HotelDestinationCardSkeletonContent extends StatelessWidget {
  const HotelDestinationCardSkeletonContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Image Banner placeholder
        Container(height: context.screenHeight * 0.24, color: Colors.white),

        // Information Plate placeholder
        Padding(
          padding: const EdgeInsets.all(AppDimens.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Hotel/Destination name block
                  Expanded(
                    flex: 3,
                    child: Container(
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const Spacer(flex: 1),
                  // Hotel count badge block
                  Container(
                    height: 20,
                    width: 80,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.paddingSmall),

              // Address block line 1
              Container(
                height: 14,
                width: context.screenWidth * 0.8,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 12),

              // Bottom tags row (Country and Lat/Long tag)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Country indicator block
                  Container(
                    height: 14,
                    width: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  // Coordinate badge block
                  Container(
                    height: 18,
                    width: 110,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
