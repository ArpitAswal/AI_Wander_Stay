import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/extensions/app_glass_theme.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/explore/presentation/widgets/stay_listing_card.dart';

/// Horizontal result card for `ExploreSearchScreen`:
/// left cover thumbnail (with loading & neutral fallback states) and right
/// details (title, location + 48dp map pin, rating/reviews, price/night, and
/// 48dp wishlist toggle).
class ExploreSearchResultCard extends StatelessWidget {
  /// Creates an [ExploreSearchResultCard].
  const ExploreSearchResultCard({
    required this.listing,
    required this.isSaved,
    required this.onTap,
    required this.onToggleSave,
    this.onLocationTap,
    super.key,
  });

  final StayListing listing;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;
  final VoidCallback? onLocationTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final AppGlassTheme glass = context.glassTheme;

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                width: AppConstants.searchResultImageWidth,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 132),
                  child: listing.coverPhotoUrl.isNotEmpty
                      ? Image.network(
                          listing.coverPhotoUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (
                            BuildContext _,
                            Widget child,
                            ImageChunkEvent? progress,
                          ) {
                            if (progress == null) return child;
                            return _ResultPlaceholder(
                              scheme: scheme,
                              icon: Icons.image_outlined,
                            );
                          },
                          errorBuilder: (_, __, ___) =>
                              _ResultPlaceholder(scheme: scheme),
                        )
                      : _ResultPlaceholder(scheme: scheme),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppConstants.cardPadding,
                    AppConstants.cardPadding,
                    AppConstants.cardPadding,
                    AppConstants.cardPadding,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      // Title + isolated 48dp heart toggle
                      Stack(
                        clipBehavior: Clip.none,
                        alignment: AlignmentDirectional.centerStart,
                        children: <Widget>[
                          SizedBox(
                            width: double.infinity,
                            child: Padding(
                              padding:
                                  const EdgeInsetsDirectional.only(end: 40),
                              child: Text(
                                listing.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          PositionedDirectional(
                            end: -12,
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
                                        color: isSaved
                                            ? scheme.error
                                            : scheme.onSurface,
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
                      const SizedBox(height: AppConstants.cardGapSmall),
                      // Location
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 40),
                        child: Text(
                          listing.locationLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppConstants.cardGapMedium),
                      // Rating + reviews + isolated 48dp Show on map pin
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
                          StayListingCard.formatNightlyPrice(context, listing),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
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

class _ResultPlaceholder extends StatelessWidget {
  const _ResultPlaceholder({
    required this.scheme,
    this.icon = Icons.apartment_rounded,
  });

  final ColorScheme scheme;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          icon,
          size: 32,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
