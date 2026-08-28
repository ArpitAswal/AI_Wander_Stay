import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../shared/widgets/carousel_slider.dart';
import '../../domain/entities/hotel_search_entity.dart';

/// A premium, responsive card displaying necessary hotel reservation information
/// patterned after modern Stitch design systems.
class HotelStayCard extends StatelessWidget {
  final HotelSearchItemEntity hotel;

  const HotelStayCard({super.key, required this.hotel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Card(
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      margin: const EdgeInsets.only(bottom: AppDimens.paddingLarge),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Image Carousel with Overlay Labels
          Stack(
            children: [
              CarouselSlider(
                imageUrls: hotel.photoUrls,
                height: 200.0, // Fixed optimal height for premium look
                activeIndicatorColor: colorScheme.primary,
                inactiveIndicatorColor: colorScheme.surface.withValues(
                  alpha: 0.8,
                ),
              ),
              if (hotel.reviewScoreWord.isNotEmpty || hotel.rating > 0)
                Positioned(
                  top: AppDimens.paddingMedium,
                  right: AppDimens.paddingMedium,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.0),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.paddingMedium,
                          vertical: AppDimens.paddingSmall,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surface.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border.all(
                            color: colorScheme.surface.withValues(alpha: 0.45),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (hotel.rating > 0) ...[
                              Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 4),
                            ],
                            Text(
                              '${hotel.rating > 0 ? '${hotel.rating} ' : ''}${hotel.reviewScoreWord}',
                              style: textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),

          // Information Plate
          Padding(
            padding: const EdgeInsets.all(AppDimens.paddingLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name and Reviews
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        hotel.name,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppDimens.spacingMedium),
                    if (hotel.reviewCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 2.0),
                        child: Text(
                          '${hotel.reviewCount} reviews',
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppDimens.spacingMedium),

                // Location info
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        hotel.accessibilityLabel.isNotEmpty
                            ? hotel.accessibilityLabel
                            : hotel.cityName,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.spacingSmall),

                // Timings info
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Check-in: ${hotel.checkinFrom} | Check-out: ${hotel.checkoutUntil}',
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.spacingMedium),

                // Pricing Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (hotel.strikethroughPrice != null &&
                            hotel.strikethroughPrice! > hotel.price)
                          Text(
                            '${hotel.strikethroughPrice!.toStringAsFixed(0)} ${hotel.currency}',
                            style: textTheme.bodyMedium?.copyWith(
                              decoration: TextDecoration.lineThrough,
                              color: colorScheme.outline,
                            ),
                          ),
                        Text(
                          '${hotel.price.toStringAsFixed(0)} ${hotel.currency}',
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: colorScheme.primary,
                          ),
                        ),
                        Text(
                          '1 night, taxes & charges included',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
