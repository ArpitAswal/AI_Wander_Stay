import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/shared_widgets/app_network_image.dart';
import 'package:wanderstay/core/utils/date_range_formatter.dart';
import 'package:wanderstay/core/utils/price_formatter.dart';
import 'package:wanderstay/features/booking/domain/entities/checkout_models.dart';
import 'package:wanderstay/features/cart/domain/entities/cart_item.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';

/// Read-only stay card rendered on `CheckoutScreen` showing cover photo,
/// 2-line stay title, location, formatted dates + nights, room/bed/guest count,
/// and the active price + tax line.
class CheckoutStaySummaryCard extends StatelessWidget {
  /// Creates a [CheckoutStaySummaryCard].
  const CheckoutStaySummaryCard({
    required this.summary,
    super.key,
  });

  /// Stay snapshot paired with optional refreshed pre-payment pricing.
  final CheckoutStaySummary summary;

  @override
  Widget build(BuildContext context) {
    final CartItem item = summary.item;
    final StayListing listing = item.listing;
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final bool isCompact = context.isCompactLayout;
    final double photoSize = isCompact ? 72.0 : 84.0;

    final String dateRange = DateRangeFormatter.format(
      context,
      l10n,
      arrivalDate: item.arrivalDate,
      departureDate: item.departureDate,
    );
    final List<String> roomDetails = <String>[
      if (item.bedSummary.trim().isNotEmpty) item.bedSummary.trim(),
      l10n.detailMaxGuests(item.totalGuestsForRooms),
      l10n.detailRoomCountBadge(item.roomQty),
    ];

    final String formattedTotal = PriceFormatter.formatPrice(
      context,
      amount: summary.effectiveTotal,
      sourceCurrency: summary.currencyCode,
    );
    final String? formattedTaxes = summary.effectiveTaxes > 0
        ? PriceFormatter.formatPrice(
            context,
            amount: summary.effectiveTaxes,
            sourceCurrency: summary.currencyCode,
          )
        : null;

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: AppNetworkImage(
                        url: listing.coverPhotoUrl,
                        width: photoSize,
                        height: photoSize,
                        fit: BoxFit.cover,
                        errorIconSize: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            listing.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            listing.locationLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          if (listing.hasRating ||
                              listing.reviewCount > 0) ...<Widget>[
                            const SizedBox(height: 4),
                            Row(
                              children: <Widget>[
                                if (listing.hasRating) ...<Widget>[
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 16,
                                    color: Color(0xFFF59E0B),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    listing.ratingOutOfFive.toStringAsFixed(1),
                                    style: textTheme.labelLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (listing.reviewCount > 0)
                                    const SizedBox(width: 4),
                                ],
                                if (listing.reviewCount > 0)
                                  Flexible(
                                    child: Text(
                                      l10n.exploreReviewsCount(
                                        listing.reviewCount,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 15,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.cartDateWithNights(
                          dateRange,
                          item.effectiveNights,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.bed_outlined,
                      size: 15,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        roomDetails.join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            color: scheme.surfaceContainer,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                return Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.cartStayTotalNights(item.effectiveNights),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth * 0.62,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            formattedTotal,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleLarge?.copyWith(
                              fontSize: 18,
                              height: 1.2,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          if (formattedTaxes != null) ...<Widget>[
                            const SizedBox(height: 1),
                            Text(
                              l10n.cartInclTaxes(formattedTaxes),
                              textAlign: TextAlign.end,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontFeatures: const <FontFeature>[
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
