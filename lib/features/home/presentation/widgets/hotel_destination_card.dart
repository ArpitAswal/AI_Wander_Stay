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
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Image Banner with Tags
          SizedBox(
            height:
                context.screenHeight *
                0.25, // Fixed height for consistent cards
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  color: theme.colorScheme.surfaceContainer,
                  child: (offer.imageUrl != null)
                      ? ImageView(
                          image: ImageViewData.network(offer.imageUrl!),
                          width: double.infinity,
                          filterQuality: FilterQuality.high,
                        )
                      : Icon(
                          Icons.image_not_supported,
                          size: context.screenWidth * 0.2,
                          color: theme.colorScheme.primaryContainer,
                        ),
                ),

                // Destination Type Badge (Top-Left)
                if (offer.destinationType.isNotEmpty)
                  Positioned(
                    top: AppDimens.paddingMedium,
                    left: AppDimens.paddingMedium,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.paddingMedium,
                        vertical: AppDimens.paddingMedium / 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor.withValues(
                          alpha: 0.7,
                        ),
                        borderRadius: BorderRadius.circular(
                          context.screenWidth * 0.06,
                        ),
                        border: (offer.imageUrl == null)
                            ? Border.all(color: context.colorScheme.onSurface)
                            : null,
                      ),
                      alignment: AlignmentGeometry.center,
                      child: Text(
                        offer.destinationType,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurface,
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
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Flexible(
                      child: Text(
                        offer.destinationName.isNotEmpty
                            ? offer.destinationName
                            : offer.cityName,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppDimens.paddingSmall / 2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.paddingMedium,
                        vertical: AppDimens.paddingMedium / 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(
                          context.screenWidth * 0.1,
                        ),
                      ),
                      child: Text(
                        '${offer.hotelCount} ${context.strings.hotelsLabel}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.secondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.paddingSmall / 2),
                Text(
                  offer.formattedAddress.isNotEmpty
                      ? offer.formattedAddress
                      : '${offer.cityName}, ${offer.regionName}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                ),
                const SizedBox(height: AppDimens.paddingSmall / 2),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (offer.countryName.isNotEmpty ||
                        offer.countryCode.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            _getCountryFlag(offer.countryCode),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            offer.countryName,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      )
                    else
                      const SizedBox.shrink(),

                    // Lat/Long Tag
                    Text(
                      '📍 ${offer.latitude.toStringAsFixed(1)}° N, ${offer.longitude.toStringAsFixed(1)}° E',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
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
