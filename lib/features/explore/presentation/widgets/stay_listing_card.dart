import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/extensions/app_glass_theme.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/shared_widgets/app_network_image.dart';
import 'package:wanderstay/core/shared_widgets/stay_photo_hero.dart';
import 'package:wanderstay/core/utils/price_formatter.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';

/// Adaptive Booking.com stay card used in both horizontal Explore carousels and
/// tablet `Featured stays` grids.
///
/// Displays the cover photo (`errorBuilder` protected for offline & test
/// environments), a `48dp` heart bookmark toggle wired to `SavedStaysCubit`,
/// normalized `0–5 ★` rating + review count, `"city, country"`, and localized
/// `"From <price> / night"`.
class StayListingCard extends StatelessWidget {
  /// Creates a [StayListingCard].
  const StayListingCard({
    required this.listing,
    required this.isSaved,
    required this.onTap,
    required this.onToggleSave,
    this.onLocationTap,
    this.width,
    this.photoHeight = AppConstants.stayCardPhotoHeight,
    this.heroTag,
    super.key,
  });

  /// Stay data model hydrated from RapidAPI or local JSON cache.
  final StayListing listing;

  /// Whether [listing.id] is currently bookmarked in `SavedStaysCubit`.
  final bool isSaved;

  /// Opens Phase 6 `ListingDetailScreen` stub.
  final VoidCallback onTap;

  /// Toggles the heart bookmark in `SavedStaysCubit`.
  final VoidCallback onToggleSave;

  /// Optional map-pin callback when [listing] has coordinates.
  final VoidCallback? onLocationTap;

  /// Optional [Hero] tag animating the cover photo into `ListingDetailScreen`.
  final String? heroTag;

  /// Optional explicit card width for horizontal carousels (`null` inside grids).
  final double? width;

  /// Cover photo height (`AppConstants.stayCardPhotoHeight` by default).
  final double photoHeight;

  /// Computes a responsive cover photo height for full-width section cards
  /// from [availableWidth] and viewport height while protecting short
  /// landscape viewports (`context.isShortViewport`).
  static double adaptiveSectionPhotoHeight(
    BuildContext context, {
    required double availableWidth,
  }) {
    final double screenHeight = context.screenHeight;
    final double aspectHeight = availableWidth * 0.56;
    if (context.isShortViewport) {
      return aspectHeight.clamp(AppConstants.stayCardPhotoHeight, 160.0);
    }
    final double heightCap = (screenHeight * 0.30).clamp(
      AppConstants.stayCardPhotoHeight,
      260.0,
    );
    return aspectHeight.clamp(AppConstants.stayCardPhotoHeight, heightCap);
  }

  static double _lineHeightForLocale(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return lang == 'hi' ? 1.4 : 1.3;
  }

  /// Calculates the exact card height from the photo height, spacing tokens,
  /// active locale line height (`1.4` Hindi / `1.3` Latin), and text scale so
  /// every card in a carousel/list/grid has identical height with zero
  /// leftover space or overflow.
  static double calculateCardHeight(
    BuildContext context, {
    double photoHeight = AppConstants.stayCardPhotoHeight,
  }) {
    final TextTheme textTheme = context.textTheme;
    final double scale = MediaQuery.textScalerOf(context).scale(1.0);
    final double lineHeight = _lineHeightForLocale(context);

    final double titleFontSize = textTheme.titleMedium?.fontSize ?? 16.0;
    final double locationFontSize = textTheme.bodySmall?.fontSize ?? 12.0;
    final double ratingFontSize = textTheme.labelLarge?.fontSize ?? 14.0;
    final double priceFontSize = textTheme.titleSmall?.fontSize ?? 14.0;

    final double titleBoxHeight = titleFontSize * lineHeight * scale;
    final double locationHeight = locationFontSize * lineHeight * scale;
    final double ratingHeight =
        (ratingFontSize * lineHeight * scale).clamp(16.0, double.infinity);
    final double priceHeight = priceFontSize * lineHeight * scale;

    return photoHeight +
        AppConstants.cardPadding +
        titleBoxHeight +
        AppConstants.cardGapSmall +
        locationHeight +
        AppConstants.cardGapMedium +
        ratingHeight +
        AppConstants.cardGapMedium +
        priceHeight +
        AppConstants.cardPadding +
        4.0; // 2dp border + subpixel rounding safety
  }

  /// Formats any monetary [amount] from [sourceCurrency] using the active
  /// `AppSettingsCubit` currency override (or Indian `INR` fallback).
  static String formatPrice(
    BuildContext context, {
    required double amount,
    required String sourceCurrency,
  }) =>
      PriceFormatter.formatPrice(
        context,
        amount: amount,
        sourceCurrency: sourceCurrency,
      );

  /// Formats [listing.nightlyPrice] using the active `AppSettingsCubit`
  /// currency override (or Indian `INR` fallback) and locale grouping.
  static String formatNightlyPrice(BuildContext context, StayListing listing) {
    return formatPrice(
      context,
      amount: listing.nightlyPrice,
      sourceCurrency: listing.currencyCode,
    );
  }

  Widget _wrapHero(Widget child) => StayPhotoHero(
        heroTag: heroTag,
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final AppGlassTheme glass = context.glassTheme;

    return SizedBox(
      width: width,
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Stack(
                children: <Widget>[
                  _wrapHero(
                    AppNetworkImage(
                      url: listing.coverPhotoUrl,
                      width: double.infinity,
                      height: photoHeight,
                      fit: BoxFit.cover,
                    ),
                  ),
                  PositionedDirectional(
                    top: 4,
                    end: 4,
                    child: Semantics(
                      button: true,
                      toggled: isSaved,
                      label: isSaved
                          ? l10n.exploreSaveSemanticRemove(listing.name)
                          : l10n.exploreSaveSemanticAdd(listing.name),
                      child: InkResponse(
                        onTap: onToggleSave,
                        radius: 24,
                        child: SizedBox(
                          width: AppConstants.minTapTargetSize,
                          height: AppConstants.minTapTargetSize,
                          child: Center(
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: glass.glassElevatedSurface,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isSaved
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color:
                                    isSaved ? scheme.error : scheme.onSurface,
                                size: 19,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        listing.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: _lineHeightForLocale(context),
                        ),
                      ),
                      const SizedBox(height: AppConstants.cardGapSmall),
                      Text(
                        listing.locationLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: _lineHeightForLocale(context),
                        ),
                      ),
                      const SizedBox(height: AppConstants.cardGapMedium),
                      Stack(
                        clipBehavior: Clip.none,
                        alignment: AlignmentDirectional.centerStart,
                        children: <Widget>[
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              end: (listing.latitude != null &&
                                      listing.longitude != null)
                                  ? 36
                                  : 0,
                            ),
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  Icons.star_rounded,
                                  size: 16,
                                  color: scheme.tertiary,
                                ),
                                const SizedBox(width: 4),
                                if (listing.hasRating) ...<Widget>[
                                  Text(
                                    listing.ratingOutOfFive.toStringAsFixed(1),
                                    style: textTheme.labelLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      height: _lineHeightForLocale(context),
                                    ),
                                  ),
                                  if (listing.reviewCount > 0) ...<Widget>[
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        l10n.exploreReviewsCount(
                                          listing.reviewCount,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                          height: _lineHeightForLocale(context),
                                        ),
                                      ),
                                    ),
                                  ],
                                ] else
                                  Text(
                                    l10n.exploreRatingNew,
                                    style: textTheme.labelMedium?.copyWith(
                                      color: scheme.tertiary,
                                      fontWeight: FontWeight.w700,
                                      height: _lineHeightForLocale(context),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (listing.latitude != null &&
                              listing.longitude != null)
                            PositionedDirectional(
                              end: -12,
                              child: Semantics(
                                button: true,
                                label: l10n.searchShowOnMap,
                                child: Tooltip(
                                  message: l10n.searchShowOnMap,
                                  child: InkResponse(
                                    onTap: onLocationTap ?? () {},
                                    radius: 24,
                                    child: SizedBox(
                                      width: AppConstants.minTapTargetSize,
                                      height: AppConstants.minTapTargetSize,
                                      child: Center(
                                        child: Icon(
                                          Icons.location_on_outlined,
                                          size: 20,
                                          color: scheme.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.cardGapMedium),
                      Text(
                        l10n.explorePricePerNight(
                          formatNightlyPrice(context, listing),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                          height: _lineHeightForLocale(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
