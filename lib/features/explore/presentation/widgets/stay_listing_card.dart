import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/shared_widgets/app_network_image.dart';
import 'package:wanderstay/core/shared_widgets/stay_photo_hero.dart';
import 'package:wanderstay/core/utils/price_formatter.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';
import 'package:wanderstay/features/saved/presentation/widgets/saved_heart_button.dart';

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
    required this.onTap,
    this.savedStaysCubit,
    this.onLocationTap,
    this.width,
    this.photoHeight = AppConstants.stayCardPhotoHeight,
    this.inlineFooter = false,
    this.heroTag,
    super.key,
  });

  /// Stay data model hydrated from RapidAPI or local JSON cache.
  final StayListing listing;

  /// Opens `ListingDetailScreen`.
  final VoidCallback onTap;

  /// Optional explicit cubit passed to [SavedHeartButton] in widget tests.
  final SavedStaysCubit? savedStaysCubit;

  /// Optional map-pin callback when [listing] has coordinates.
  final VoidCallback? onLocationTap;

  /// Optional [Hero] tag animating the cover photo into `ListingDetailScreen`.
  final String? heroTag;

  /// Optional explicit card width for horizontal carousels (`null` inside grids).
  final double? width;

  /// Cover photo height (`AppConstants.stayCardPhotoHeight` by default).
  final double photoHeight;

  /// Places rating/review count left and nightly price right on a single footer
  /// row (used on wider tablet grid cards).
  final bool inlineFooter;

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
    bool inlineFooter = false,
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
    final double footerHeight = inlineFooter
        ? (ratingHeight > priceHeight ? ratingHeight : priceHeight)
        : (ratingHeight + AppConstants.cardGapMedium + priceHeight);

    return photoHeight +
        AppConstants.cardPadding +
        titleBoxHeight +
        AppConstants.cardGapSmall +
        locationHeight +
        AppConstants.cardGapMedium +
        footerHeight +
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

  Widget _buildRatingContent(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    return Row(
      children: <Widget>[
        const Icon(
          Icons.star_rounded,
          size: 16,
          color: Color(0xFFF59E0B),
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
    );
  }

  Widget _buildLocationPin(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;

    return PositionedDirectional(
      end: -14,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final bool hasCoords =
        listing.latitude != null && listing.longitude != null;

    final Widget priceText = Text(
      l10n.explorePricePerNight(
        formatNightlyPrice(context, listing),
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: inlineFooter ? TextAlign.end : TextAlign.start,
      style: textTheme.titleSmall?.copyWith(
        color: scheme.primary,
        fontWeight: FontWeight.w700,
        height: _lineHeightForLocale(context),
      ),
    );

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
                    child: SavedHeartButton(
                      listing: listing,
                      cubit: savedStaysCubit,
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
                      if (inlineFooter && hasCoords)
                        SizedBox(
                          width: double.infinity,
                          child: Stack(
                            clipBehavior: Clip.none,
                            alignment: AlignmentDirectional.centerStart,
                            children: <Widget>[
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 32,
                                ),
                                child: Text(
                                  listing.locationLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: _lineHeightForLocale(context),
                                  ),
                                ),
                              ),
                              _buildLocationPin(context),
                            ],
                          ),
                        )
                      else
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
                      if (inlineFooter)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Flexible(
                              child: _buildRatingContent(context),
                            ),
                            const SizedBox(width: 8),
                            Flexible(child: priceText),
                          ],
                        )
                      else ...<Widget>[
                        Stack(
                          clipBehavior: Clip.none,
                          alignment: AlignmentDirectional.centerStart,
                          children: <Widget>[
                            Padding(
                              padding: EdgeInsetsDirectional.only(
                                end: hasCoords ? 36 : 0,
                              ),
                              child: _buildRatingContent(context),
                            ),
                            if (hasCoords) _buildLocationPin(context),
                          ],
                        ),
                        const SizedBox(height: AppConstants.cardGapMedium),
                        priceText,
                      ],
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
