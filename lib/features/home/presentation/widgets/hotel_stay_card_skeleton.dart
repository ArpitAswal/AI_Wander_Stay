import 'package:flutter/material.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';

import '../../../../core/constants/app_dimens.dart';

/// Skeleton placeholder content that mirrors the initial collapsed layout of [HotelStayCard].
class HotelStayCardSkeletonContent extends StatelessWidget {
  const HotelStayCardSkeletonContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top Image Placeholder
        Container(
          height: context.screenHeight * 0.24,
          width: double.infinity,
          color: Colors.white,
        ),

        // Information Plate
        Padding(
          padding: const EdgeInsets.all(AppDimens.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title & Expand Icon Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Container(
                      height: 18,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimens.spacingSmall),
                  Container(
                    height: 20,
                    width: 60,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.spacingSmall),

              // Price Line
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    height: 20,
                    width: context.screenWidth * 0.3,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  Container(
                    height: 20,
                    width: context.screenWidth * 0.2,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.spacingSmall / 2),

              // Taxes Line
              Container(
                height: 18,
                width: context.screenWidth * 0.4,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Standalone skeleton card that precisely mirrors the borders, elevation,
/// rounded corners, and margins of [HotelStayCard].
class HotelStayCardSkeleton extends StatelessWidget {
  final Widget child;
  const HotelStayCardSkeleton({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      margin: const EdgeInsets.only(bottom: AppDimens.paddingMedium),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.screenWidth * 0.06),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: child,
    );
  }
}
