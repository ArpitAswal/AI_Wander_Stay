import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Image
          AspectRatio(
            aspectRatio: 16 / 9,
            child: hotel.photoUrls.isNotEmpty
                ? Image.network(
                    hotel.photoUrls.first,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        _buildImagePlaceholder(colorScheme),
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return _buildImagePlaceholder(colorScheme);
                    },
                  )
                : _buildImagePlaceholder(colorScheme),
          ),

          // Hotel Details Body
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
                    if (hotel.rating > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 4.0,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              hotel.rating.toString(),
                              style: textTheme.titleSmall?.copyWith(
                                color: colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.star,
                              size: 14,
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: AppDimens.spacingSmall),

                // Review word & count
                if (hotel.reviewScoreWord.isNotEmpty)
                  Text(
                    '${hotel.reviewScoreWord} • ${hotel.reviewCount} reviews',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.secondary,
                    ),
                  ),

                const SizedBox(height: AppDimens.spacingSmall),

                // Location / Check-in info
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
                            '${hotel.strikethroughPrice!.toStringAsFixed(0)} ${hotel.currency}',
                            style: textTheme.bodyMedium?.copyWith(
                              decoration: TextDecoration.lineThrough,
                              color: colorScheme.outline,
                            ),
                          ),
                        Text(
                          '${hotel.price.toStringAsFixed(0)} ${hotel.currency}',
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                        Text(
                          'per night',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),

                    // Reserve Button
                    FilledButton(
                      onPressed: () {
                        // TODO: Navigate to hotel details / reservation flow
                      },
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.paddingLarge,
                          vertical: AppDimens.paddingSmall,
                        ),
                      ),
                      child: const Text('Reserve'),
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

  /// Builds a fallback placeholder when an image is loading or fails.
  Widget _buildImagePlaceholder(ColorScheme colorScheme) {
    return Container(
      color: colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.hotel,
          size: AppDimens.iconSizeXLarge,
          color: colorScheme.outlineVariant,
        ),
      ),
    );
  }
}
