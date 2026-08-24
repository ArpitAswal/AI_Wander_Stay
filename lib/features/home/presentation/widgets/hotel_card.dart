import 'package:flutter/material.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';
import 'package:wander_stay/shared/models/image_view_model.dart';
import 'package:wander_stay/shared/widgets/image_view.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/extensions/app_strings.dart';
import '../../domain/entities/hotel_destination_entity.dart';

/// A card widget that displays details of a [HotelDestinationEntity].
///
/// Shows the hotel's image, name, pricing, rating, and available dates.
class HotelOfferCard extends StatelessWidget {
  final HotelDestinationItemEntity offer;

  const HotelOfferCard({super.key, required this.offer});

  String _getCountryFlag(String countryCode) {
    if (countryCode.isEmpty || countryCode.length != 2) return '';
    return countryCode.toUpperCase().split('').map((char) {
      return String.fromCharCode(char.codeUnitAt(0) - 0x41 + 0x1F1E6);
    }).join();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: AppDimens.paddingSmall),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.screenWidth * 0.06),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.strings.detailsComingSoon)),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image Banner with Tags
            SizedBox(
              height:
                  context.screenHeight *
                  0.24, // Fixed height for consistent cards
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (offer.imageUrl != null)
                    ImageView(
                      image: ImageViewData.network(offer.imageUrl!),
                      width: double.infinity,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.high,
                    )
                  else
                    Container(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: const Icon(
                        Icons.image_not_supported,
                        size: AppDimens.iconSizeAvatar,
                      ),
                    ),

                  // Destination Type Badge (Top-Left)
                  if (offer.destinationType.isNotEmpty)
                    Positioned(
                      top: AppDimens.paddingMedium,
                      left: AppDimens.paddingMedium,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.paddingSmall,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          offer.destinationType,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Information Plate
            Padding(
              padding: const EdgeInsets.all(AppDimens.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          offer.destinationName.isNotEmpty
                              ? offer.destinationName
                              : offer.cityName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppDimens.paddingSmall),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.paddingSmall,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${offer.hotelCount} ${context.strings.hotelsLabel}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.paddingSmall),

                  Text(
                    offer.formattedAddress.isNotEmpty
                        ? offer.formattedAddress
                        : '${offer.cityName}, ${offer.regionName}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppDimens.paddingSmall),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (offer.countryName.isNotEmpty ||
                          offer.countryCode.isNotEmpty)
                        Row(
                          children: [
                            Text(
                              _getCountryFlag(offer.countryCode),
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              offer.countryName,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        )
                      else
                        const SizedBox.shrink(),

                      // Lat/Long Tag
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '📍 ${offer.latitude.toStringAsFixed(1)}° N, ${offer.longitude.toStringAsFixed(1)}° E',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
