import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/shared_widgets/app_network_image.dart';
import 'package:wanderstay/core/shared_widgets/app_quantity_stepper.dart';
import 'package:wanderstay/core/shared_widgets/stay_photo_hero.dart';
import 'package:wanderstay/core/utils/price_formatter.dart';
import 'package:wanderstay/features/cart/domain/entities/cart_item.dart';
import 'package:wanderstay/features/cart/presentation/widgets/cart_policy_sheet.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';

/// Card representing one stay in the user's Cart with formatted dates,
/// room & bed summary, scaled guest capacity, rating/reviews, 2-line
/// cancellation preview (`More` sheet), room stepper (decrementing at 1
/// triggers removal confirmation), and localized nightly/total pricing.
class CartItemCard extends StatelessWidget {
  /// Creates a [CartItemCard].
  const CartItemCard({
    required this.item,
    required this.onTap,
    required this.onRemoveTap,
    required this.onRoomQtyChanged,
    this.heroTag,
    super.key,
  });

  /// Cart entry stored in Firestore (`users/{uid}/cart/{hotelId}`).
  final CartItem item;

  /// Opens `ListingDetailScreen` for this stay.
  final VoidCallback onTap;

  /// Prompts removal confirmation dialog when decrementing from `1`.
  final VoidCallback onRemoveTap;

  /// Updates `roomQty` optimistically in `CartCubit`.
  final ValueChanged<int> onRoomQtyChanged;

  /// Optional [Hero] tag animating the cover photo into Stay Detail.
  final String? heroTag;

  String _formatDateRange(BuildContext context, AppLocalizations l10n) {
    final DateTime? start = DateTime.tryParse(item.arrivalDate);
    final DateTime? end = DateTime.tryParse(item.departureDate);
    if (start == null || end == null) {
      return '${item.arrivalDate} – ${item.departureDate}';
    }

    final String locale = Localizations.localeOf(context).toLanguageTag();
    final DateFormat monthFormat = DateFormat('MMM', locale);
    final String startMonth = monthFormat.format(start);
    final String endMonth = monthFormat.format(end);

    if (start.year == end.year && start.month == end.month) {
      return l10n.cartDateRangeSameMonth(
        start.day,
        end.day,
        startMonth,
        start.year,
      );
    }

    return l10n.cartDateRangeCrossMonth(
      start.day,
      startMonth,
      start.year,
      end.day,
      endMonth,
      end.year,
    );
  }

  @override
  Widget build(BuildContext context) {
    final StayListing listing = item.listing;
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    final int effectiveNights = item.effectiveNights;
    final String formattedTotal = PriceFormatter.formatPrice(
      context,
      amount: item.totalWithTaxesForSelectedRooms,
      sourceCurrency: item.currencyCode,
    );
    final double? taxes = item.excludedChargesForSelectedRooms;
    final String? formattedTaxes = (taxes != null && taxes > 0)
        ? PriceFormatter.formatPrice(
            context,
            amount: taxes,
            sourceCurrency: item.currencyCode,
          )
        : null;
    final String dateRangeLabel = _formatDateRange(context, l10n);
    final String bedGuestSummary = item.bedSummary.isNotEmpty
        ? '${item.bedSummary} · ${l10n.detailMaxGuests(item.totalGuestsForRooms)}'
        : l10n.detailMaxGuests(item.totalGuestsForRooms);
    final bool hasPolicies = item.cancellationSummary.trim().isNotEmpty ||
        item.policyNotes.isNotEmpty;

    final bool isCompact = context.isCompactLayout;
    final double photoSize = isCompact ? 90.0 : 96.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isCompact ? 4.0 : 0.0),
      child: Material(
        color: Theme.of(context).scaffoldBackgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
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
                    // ── Header: Photo + 2-line Name + Location + Rating ──────
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        StayPhotoHero(
                          heroTag: heroTag,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: AppNetworkImage(
                              url: listing.coverPhotoUrl,
                              width: photoSize,
                              height: photoSize,
                              fit: BoxFit.cover,
                              errorIconSize: 26,
                            ),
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
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                if (listing.hasRating ||
                                    listing.reviewCount > 0 ||
                                    hasPolicies) ...<Widget>[
                                  const SizedBox(height: 4),
                                  SizedBox(
                                    width: double.infinity,
                                    child: Wrap(
                                      alignment: WrapAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      spacing: 8,
                                      runSpacing: 2,
                                      children: <Widget>[
                                        if (listing.hasRating ||
                                            listing.reviewCount > 0)
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: <Widget>[
                                              if (listing
                                                  .hasRating) ...<Widget>[
                                                const Icon(
                                                  Icons.star_rounded,
                                                  size: 16,
                                                  color: Color(0xFFF59E0B),
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  listing.ratingOutOfFive
                                                      .toStringAsFixed(1),
                                                  style: textTheme.labelLarge
                                                      ?.copyWith(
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
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: textTheme.bodySmall
                                                        ?.copyWith(
                                                      color: scheme
                                                          .onSurfaceVariant,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          )
                                        else
                                          const SizedBox.shrink(),
                                        if (hasPolicies)
                                          InkWell(
                                            onTap: () => CartPolicySheet.show(
                                              context,
                                              item,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 2,
                                                vertical: 1,
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: <Widget>[
                                                  Icon(
                                                    Icons.info_outline_rounded,
                                                    size: 15,
                                                    color: scheme.primary,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    l10n.cartPolicyMore,
                                                    style: textTheme.labelMedium
                                                        ?.copyWith(
                                                      color: scheme.primary,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // ── Room Stepper (0 triggers confirm removal) ────────────
                    AppQuantityStepper(
                      label: l10n.cartRoomsLabel,
                      value: item.roomQty,
                      minValue: 0,
                      maxValue: item.maxSelectableRooms,
                      displayValue: '${item.roomQty}',
                      useTonalCard: false,
                      compactPill: true,
                      valueMinWidth: 28.0,
                      padding: EdgeInsets.zero,
                      onChanged: (int nextQty) {
                        if (nextQty < 1) {
                          onRemoveTap();
                          return;
                        }
                        onRoomQtyChanged(nextQty);
                      },
                    ),

                    const SizedBox(height: 6),

                    // ── Stay Details: Date, Beds & Guests, Policy ────────────
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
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
                              dateRangeLabel,
                              effectiveNights,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.bed_outlined,
                          size: 15,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            bedGuestSummary,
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
              // ── Tonal Price Footer Strip ───────────────────────────────────
              Container(
                color: scheme.surfaceContainer,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            l10n.cartStayTotalNights(effectiveNights),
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
                                  fontSize: 19,
                                  height: 1.2,
                                  color: scheme.onSurface,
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
                                    fontWeight: FontWeight.w500,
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
        ),
      ),
    );
  }
}
