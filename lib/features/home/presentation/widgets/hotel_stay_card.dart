import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/utils/date_time_formatter.dart';
import '../../../../shared/widgets/carousel_slider.dart';
import '../../domain/entities/hotel_search_entity.dart';

/// A premium, expandable card displaying hotel reservation information.
///
/// Initially displays only product images, name, pricing, and taxes info.
/// Tapping the expand icon expands the card to display accessibility details,
/// check-in/check-out timing formatted with 12-hour AM/PM and continent timezone,
/// and review counts.
class HotelStayCard extends StatefulWidget {
  final HotelSearchItemEntity hotel;

  const HotelStayCard({super.key, required this.hotel});

  @override
  State<HotelStayCard> createState() => _HotelStayCardState();
}

class _HotelStayCardState extends State<HotelStayCard> {
  late final ValueNotifier<bool> _isExpandedNotifier;

  @override
  void initState() {
    super.initState();
    _isExpandedNotifier = ValueNotifier<bool>(false);
  }

  @override
  void dispose() {
    _isExpandedNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final hotel = widget.hotel;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: AppDimens.paddingSmall),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.screenWidth * 0.06),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Header Image Carousel with Overlay Labels ──
          Stack(
            children: [
              CarouselSlider(
                imageUrls: hotel.photoUrls,
                height: context.screenHeight * 0.25,
                activeIndicatorColor: colorScheme.primaryContainer,
                inactiveIndicatorColor: colorScheme.surface,
              ),
              if (hotel.reviewScoreWord.isNotEmpty || hotel.rating > 0)
                Positioned(
                  top: AppDimens.paddingMedium,
                  right: AppDimens.paddingMedium,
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
                      border: (hotel.photoUrls.isEmpty)
                          ? Border.all(color: context.colorScheme.onSurface)
                          : null,
                    ),
                    alignment: AlignmentGeometry.center,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (hotel.rating > 0) ...[
                          Icon(
                            Icons.star_rounded,
                            size: context.textTheme.titleSmall?.fontSize,
                            color: colorScheme.primaryContainer,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          '${hotel.rating > 0 ? '${hotel.rating / 2} ' : ''}${hotel.reviewScoreWord}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          // ── Main Card Information Plate ──
          Padding(
            padding: const EdgeInsets.all(AppDimens.paddingMedium),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hotel Name and Expand Toggle Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Flexible(
                      child: Text(
                        hotel.name,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppDimens.paddingSmall / 2),
                    ValueListenableBuilder<bool>(
                      valueListenable: _isExpandedNotifier,
                      builder: (context, isExpanded, child) {
                        return GestureDetector(
                          child: Icon(
                            isExpanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            size: context.textTheme.titleLarge?.fontSize,
                          ),
                          onTap: () {
                            _isExpandedNotifier.value = !isExpanded;
                          },
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.spacingSmall / 2),

                // Pricing and Taxes Section (Always visible)
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (hotel.strikethroughPrice != null &&
                              hotel.strikethroughPrice! > hotel.price) ...[
                            Text(
                              hotel.strikethroughPrice!.toStringAsFixed(0),
                              style: textTheme.labelMedium?.copyWith(
                                decoration: TextDecoration.lineThrough,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: AppDimens.spacingSmall),
                          ],
                          Text(
                            "${hotel.price.toStringAsFixed(0)} ${hotel.currency}",
                            style: textTheme.labelLarge?.copyWith(
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      // Review Count
                      if (hotel.reviewCount > 0)
                        Text(
                          '${hotel.reviewCount} ${AppLocale.reviews.getString(context)}',
                          style: textTheme.labelLarge?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimens.spacingSmall / 2),
                Text(
                  AppLocale.taxesAndChargesIncluded.getString(context),
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                ),

                // ── Expandable Details Section ──
                ValueListenableBuilder<bool>(
                  valueListenable: _isExpandedNotifier,
                  builder: (context, isExpanded, child) {
                    return AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: isExpanded
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppDimens.spacingSmall,
                                  ),
                                  child: Divider(
                                    color: colorScheme.outline,
                                    height: 1,
                                  ),
                                ),

                                // Location & Accessibility Info
                                if (hotel.accessibilityLabel.isNotEmpty)
                                  Row(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.location_on_rounded,
                                        size: context
                                            .textTheme
                                            .labelMedium
                                            ?.fontSize,
                                      ),
                                      const SizedBox(
                                        width: AppDimens.spacingSmall,
                                      ),
                                      Expanded(
                                        child: Text(
                                          hotel.accessibilityLabel,
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          softWrap: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                const SizedBox(height: AppDimens.spacingSmall),

                                // Check-in Timing with AM/PM & Timezone
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.login_rounded,
                                      size: context
                                          .textTheme
                                          .labelMedium
                                          ?.fontSize,
                                    ),
                                    const SizedBox(
                                      width: AppDimens.spacingSmall,
                                    ),
                                    Expanded(
                                      child: Text(
                                        '${AppLocale.checkIn.getString(context)}: ${DateTimeFormatter.formatStayTiming(fromTime: hotel.checkinFrom, untilTime: hotel.checkinUntil, countryCode: hotel.countryCode, date: hotel.checkinDate)}',
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppDimens.spacingSmall),

                                // Check-out Timing with AM/PM & Timezone
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.logout_rounded,
                                      size: context
                                          .textTheme
                                          .labelMedium
                                          ?.fontSize,
                                    ),
                                    const SizedBox(
                                      width: AppDimens.spacingSmall,
                                    ),
                                    Expanded(
                                      child: Text(
                                        '${AppLocale.checkOut.getString(context)}: ${DateTimeFormatter.formatStayTiming(fromTime: hotel.checkoutFrom, untilTime: hotel.checkoutUntil, countryCode: hotel.countryCode, date: hotel.checkoutDate)}',
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            )
                          : const SizedBox.shrink(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
