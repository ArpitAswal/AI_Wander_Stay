import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/shared_widgets/app_network_image.dart';
import 'package:wanderstay/core/shared_widgets/stay_photo_hero.dart';
import 'package:wanderstay/core/utils/price_formatter.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/saved/domain/entities/saved_stay.dart';
import 'package:wanderstay/features/saved/presentation/widgets/saved_heart_button.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';

/// Horizontal stay card rendered on the Saved tab with muted `"Last seen"`
/// cached pricing and a scoped [SavedHeartButton] using instant Undo removal.
class SavedStayCard extends StatelessWidget {
  /// Creates a [SavedStayCard].
  const SavedStayCard({
    required this.entry,
    required this.onTap,
    this.savedStaysCubit,
    this.heroTag,
    super.key,
  });

  /// Timestamped stay snapshot from local SQLite / Firestore.
  final SavedStay entry;

  /// Opens `ListingDetailScreen` using current default dates if saved dates passed.
  final VoidCallback onTap;

  /// Optional explicit cubit override for isolated widget tests.
  final SavedStaysCubit? savedStaysCubit;

  /// Optional [Hero] tag animating the cover photo into Stay Detail.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final StayListing listing = entry.listing;
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final String formattedPrice = PriceFormatter.formatPrice(
      context,
      amount: listing.nightlyPrice,
      sourceCurrency: listing.currencyCode,
    );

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
              StayPhotoHero(
                heroTag: heroTag,
                child: SizedBox(
                  width: AppConstants.searchResultImageWidth,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 132),
                    child: AppNetworkImage(
                      url: listing.coverPhotoUrl,
                      fit: BoxFit.cover,
                      errorIconSize: 32,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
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
                            child: SavedHeartButton(
                              listing: listing,
                              cubit: savedStaysCubit,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.cardGapSmall),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 36),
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
                      Row(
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
                              ),
                            ),
                            if (listing.reviewCount > 0) ...<Widget>[
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  l10n.exploreReviewsCount(listing.reviewCount),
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
                      const SizedBox(height: AppConstants.cardGapMedium),
                      Text(
                        l10n.savedLastSeenPrice(formattedPrice),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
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
