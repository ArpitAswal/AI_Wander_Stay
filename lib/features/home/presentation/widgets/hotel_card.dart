import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/extensions/app_strings.dart';
import '../../domain/entities/hotel_destination_entity.dart';

/// A card widget that displays details of a [HotelDestinationEntity].
///
/// Shows the hotel's image, name, pricing, rating, and available dates.
class HotelOfferCard extends StatelessWidget {
  final HotelDestinationItemEntity offer;
  const HotelOfferCard({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.symmetric(vertical: AppDimens.paddingSmall),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          // Displaying localized placeholder snackbar per agents.md
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.strings.detailsComingSoon)),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (offer.imageUrl != null)
              Image.network(
                offer.imageUrl!, 
                height: 150, 
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 150, 
                  color: theme.colorScheme.surfaceContainerHighest, 
                  child: const Icon(Icons.hotel, size: AppDimens.iconSizeAvatar)
                ),
              )
            else
              Container(
                height: 150, 
                color: theme.colorScheme.surfaceContainerHighest, 
                child: const Icon(Icons.image_not_supported, size: AppDimens.iconSizeAvatar)
              ),

            Padding(
              padding: const EdgeInsets.all(AppDimens.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    offer.cityName.isNotEmpty ? offer.cityName : offer.formattedAddress, 
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)
                  ),
                  const SizedBox(height: AppDimens.paddingSmall / 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          offer.formattedAddress,
                          style: theme.textTheme.bodyMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.paddingSmall),
                  Text(
                    '${offer.hotelCount} hotels available',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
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
