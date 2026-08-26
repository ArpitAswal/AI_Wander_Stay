import 'package:flutter/material.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';

import '../../../../core/constants/app_dimens.dart';

import '../../../../shared/widgets/rating_badge.dart';
import '../../../../shared/widgets/carousel_slider.dart';
import '../../domain/entities/hotel_search_entity.dart';

/// A premium, responsive card displaying necessary hotel reservation information.
class HotelStayCard extends StatelessWidget {
  final HotelSearchItemEntity hotel;

  const HotelStayCard({super.key, required this.hotel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: AppDimens.paddingMedium),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.screenWidth * 0.04),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Image Carousel with Overlay Labels
          Stack(
            children: [
              CarouselSlider(
                imageUrls: hotel.photoUrls,
                height: context.screenWidth * (9 / 16),
                activeIndicatorColor: colorScheme.primary,
                inactiveIndicatorColor: colorScheme.surface.withValues(
                  alpha: 0.8,
                ),
              ),
              if (hotel.reviewScoreWord.isNotEmpty)
                Positioned(
                  top: AppDimens.paddingMedium,
                  right: AppDimens.paddingMedium,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.paddingMedium,
                      vertical: AppDimens.paddingSmall / 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      hotel.reviewScoreWord,
                      style: textTheme.labelMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(AppDimens.paddingMedium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name and Rating Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        hotel.name,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppDimens.spacingSmall),
                    if (hotel.rating > 0) RatingBadge(rawRating: hotel.rating),
                  ],
                ),

                const SizedBox(height: AppDimens.spacingSmall),

                // Review count
                if (hotel.reviewCount > 0)
                  Text(
                    '${hotel.reviewCount}',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.secondary,
                    ),
                  ),

                const SizedBox(height: AppDimens.spacingSmall),

                // Location info
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: colorScheme.secondary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        hotel.cityName,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.secondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppDimens.spacingSmall),
                Text(
                  hotel.accessibilityLabel,
                  maxLines: 3,
                  textAlign: TextAlign.start,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppDimens.spacingSmall),

                // Check-in / Check-out info
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 16,
                      color: colorScheme.secondary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Check-in: ${hotel.checkinFrom} - ${hotel.checkinUntil}\nCheck-out: ${hotel.checkoutFrom} - ${hotel.checkoutUntil}',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.secondary,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppDimens.spacingMedium),

                // Price and Reserve CTA Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Price Column
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (hotel.strikethroughPrice != null &&
                            hotel.strikethroughPrice! > hotel.price)
                          Text(
                            '${hotel.strikethroughPrice!.toStringAsFixed(2)} ${hotel.currency}',
                            style: textTheme.bodyMedium?.copyWith(
                              decoration: TextDecoration.lineThrough,
                              color: colorScheme.outline,
                            ),
                          ),
                        Text(
                          '${hotel.price.toStringAsFixed(2)} ${hotel.currency}',
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: colorScheme.primary,
                          ),
                        ),
                        Text(
                          '1DayNight. Includes taxes and charges',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.secondary,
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
