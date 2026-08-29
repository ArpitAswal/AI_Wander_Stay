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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Header Image Carousel with Overlay Labels ──
          Stack(
            children: [
              CarouselSlider(
                imageUrls: hotel.photoUrls,
                height: context.screenHeight * 0.24,
                activeIndicatorColor: colorScheme.primaryContainer,
                inactiveIndicatorColor: colorScheme.surface.withValues(
                  alpha: 0.8,
                ),
              ),
              if (hotel.reviewScoreWord.isNotEmpty || hotel.rating > 0)
                Positioned(
                  top: AppDimens.paddingMedium,
                  right: AppDimens.paddingMedium,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      context.screenWidth * 0.06,
                    ),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.paddingSmall,
                          vertical: AppDimens.paddingSmall / 2,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surface.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(
                            context.screenWidth * 0.06,
                          ),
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
                                size: context.textTheme.headlineSmall?.fontSize,
                                color: colorScheme.primaryContainer,
                              ),
                              const SizedBox(width: 4),
                            ],
                            Text(
                              '${hotel.rating > 0 ? '${hotel.rating / 2} ' : ''}${hotel.reviewScoreWord}',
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

          // ── Main Card Information Plate ──
          Padding(
            padding: const EdgeInsets.all(AppDimens.paddingMedium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hotel Name and Expand Toggle Row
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
                    const SizedBox(width: AppDimens.spacingSmall),
                    // Expand/Collapse Icon Button via ValueListenableBuilder (No setState)
                    ValueListenableBuilder<bool>(
                      valueListenable: _isExpandedNotifier,
                      builder: (context, isExpanded, child) {
                        return GestureDetector(
                          child: Icon(
                            isExpanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            size: context.textTheme.headlineLarge?.fontSize,
                          ),
                          onTap: () {
                            _isExpandedNotifier.value = !isExpanded;
                          },
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.spacingSmall),

                // Pricing and Taxes Section (Always visible)
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (hotel.strikethroughPrice != null &&
                        hotel.strikethroughPrice! > hotel.price) ...[
                      Text(
                        hotel.strikethroughPrice!.toStringAsFixed(2),
                        style: textTheme.labelSmall?.copyWith(
                          decoration: TextDecoration.lineThrough,
                          color: colorScheme.outline,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Text(
                        "${hotel.price.toStringAsFixed(2)} ${hotel.currency}",
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: colorScheme.primary,
                        ),
                        maxLines: 2,
                        softWrap: true,
                        textAlign: TextAlign.start,
                      ),
                    ),

                    // Review Count
                    if (hotel.reviewCount > 0) ...[
                      const SizedBox(width: 6),
                      Text(
                        '${hotel.reviewCount} ${AppLocale.reviews.getString(context)}',
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppDimens.spacingSmall / 2),
                Text(
                  AppLocale.taxesAndChargesIncluded.getString(context),
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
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
                                    color: colorScheme.outlineVariant
                                        .withValues(alpha: 0.4),
                                    height: 1,
                                  ),
                                ),

                                // Location & Accessibility Info
                                if (hotel.accessibilityLabel.isNotEmpty)
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.location_on_rounded,
                                        size: context
                                            .textTheme
                                            .titleMedium
                                            ?.fontSize,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          hotel.accessibilityLabel,
                                          style: textTheme.bodyLarge?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                const SizedBox(height: AppDimens.spacingSmall),

                                // Check-in Timing with AM/PM & Timezone
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.login_rounded,
                                      size: context
                                          .textTheme
                                          .titleSmall
                                          ?.fontSize,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        '${AppLocale.checkIn.getString(context)}: ${DateTimeFormatter.formatStayTiming(fromTime: hotel.checkinFrom, untilTime: hotel.checkinUntil, countryCode: hotel.countryCode, date: hotel.checkinDate)}',
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppDimens.spacingSmall),

                                // Check-out Timing with AM/PM & Timezone
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.logout_rounded,
                                      size: context
                                          .textTheme
                                          .titleSmall
                                          ?.fontSize,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        '${AppLocale.checkOut.getString(context)}: ${DateTimeFormatter.formatStayTiming(fromTime: hotel.checkoutFrom, untilTime: hotel.checkoutUntil, countryCode: hotel.countryCode, date: hotel.checkoutDate)}',
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                          fontWeight: FontWeight.w600,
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
