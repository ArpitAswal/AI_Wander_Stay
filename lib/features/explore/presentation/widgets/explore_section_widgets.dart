import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';
import 'package:wanderstay/features/explore/presentation/widgets/stay_listing_card.dart';

/// Shared section header with title and optional `"See all"` text action.
class ExploreSectionHeader extends StatelessWidget {
  /// Creates an [ExploreSectionHeader].
  const ExploreSectionHeader({
    required this.title,
    this.onSeeAllTap,
    this.horizontalPadding = AppConstants.sectionSpacing,
    super.key,
  });

  /// Localized section heading text.
  final String title;

  /// Optional `"See all"` callback opening Search with this section's context.
  final VoidCallback? onSeeAllTap;

  /// Horizontal inset aligned with phone (`16dp`) or tablet (`24dp`) layout.
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (onSeeAllTap != null)
            context.themedTextButton(
              onPressed: onSeeAllTap,
              label: l10n.exploreSeeAll,
            ),
        ],
      ),
    );
  }
}

/// Horizontal scrolling stay carousel used on phones and secondary sections.
class ExploreStayCarousel extends StatelessWidget {
  /// Creates an [ExploreStayCarousel].
  const ExploreStayCarousel({
    required this.stays,
    required this.onStayTap,
    this.savedStaysCubit,
    this.heroTagBuilder,
    this.horizontalPadding = AppConstants.sectionSpacing,
    super.key,
  });

  /// Loaded stays for the horizontal rail.
  final List<StayListing> stays;

  /// Optional explicit cubit passed to each card's `SavedHeartButton`.
  final SavedStaysCubit? savedStaysCubit;

  /// Opens listing detail.
  final ValueChanged<StayListing> onStayTap;

  /// Optional [Hero] tag builder scoped to the parent section.
  final String Function(String stayId)? heroTagBuilder;

  /// Horizontal inset aligned with phone (`16dp`) or tablet (`24dp`) layout.
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final bool isTablet = !context.isCompactLayout;
    final double cardWidth = isTablet ? 340.0 : 258.0;
    final double photoHeight =
        isTablet ? 160.0 : AppConstants.stayCardPhotoHeight;

    return SizedBox(
      height: StayListingCard.calculateCardHeight(
        context,
        photoHeight: photoHeight,
        inlineFooter: isTablet,
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        itemCount: stays.length,
        separatorBuilder: (_, __) => SizedBox(width: isTablet ? 16 : 12),
        itemBuilder: (BuildContext context, int index) {
          final StayListing stay = stays[index];
          return StayListingCard(
            width: cardWidth,
            photoHeight: photoHeight,
            inlineFooter: isTablet,
            listing: stay,
            heroTag: heroTagBuilder?.call(stay.id),
            savedStaysCubit: savedStaysCubit,
            onTap: () => onStayTap(stay),
          );
        },
      ),
    );
  }
}

/// Responsive stay-card grid sized by max tile extent on tablet viewports.
class ExploreFeaturedGrid extends StatelessWidget {
  /// Creates an [ExploreFeaturedGrid].
  const ExploreFeaturedGrid({
    required this.stays,
    required this.onStayTap,
    this.savedStaysCubit,
    this.heroTagBuilder,
    this.maxCrossAxisExtent = defaultMaxCrossAxisExtent,
    this.photoHeight = defaultTabletPhotoHeight,
    this.horizontalPadding = AppConstants.pagePadding,
    super.key,
  });

  /// Default max card width (`460dp`) rendering 2 wide cards at `1024px`
  /// landscape and scaling naturally to 3+ on wider desktop/tablet canvases.
  static const double defaultMaxCrossAxisExtent = 460.0;

  /// Cover photo height (`160dp`) matching Stitch tablet stay cards.
  static const double defaultTabletPhotoHeight = 160.0;

  /// Loaded featured stays.
  final List<StayListing> stays;

  /// Optional explicit cubit passed to each card's `SavedHeartButton`.
  final SavedStaysCubit? savedStaysCubit;

  /// Opens listing detail.
  final ValueChanged<StayListing> onStayTap;

  /// Optional [Hero] tag builder scoped to the parent section.
  final String Function(String stayId)? heroTagBuilder;

  /// Maximum tile width driving dynamic responsive column counts.
  final double maxCrossAxisExtent;

  /// Cover photo height passed to each [StayListingCard].
  final double photoHeight;

  /// Outer horizontal padding aligned with tablet section margins.
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: stays.length,
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: maxCrossAxisExtent,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          mainAxisExtent: StayListingCard.calculateCardHeight(
            context,
            photoHeight: photoHeight,
            inlineFooter: true,
          ),
        ),
        itemBuilder: (BuildContext context, int index) {
          final StayListing stay = stays[index];
          return StayListingCard(
            listing: stay,
            photoHeight: photoHeight,
            inlineFooter: true,
            heroTag: heroTagBuilder?.call(stay.id),
            savedStaysCubit: savedStaysCubit,
            onTap: () => onStayTap(stay),
          );
        },
      ),
    );
  }
}

/// Material 3 loading placeholder row/grid matching section layout geometry.
class ExploreSectionSkeleton extends StatelessWidget {
  /// Creates an [ExploreSectionSkeleton].
  const ExploreSectionSkeleton({
    this.isDestination = false,
    this.isGrid = false,
    this.horizontalPadding = AppConstants.sectionSpacing,
    super.key,
  });

  /// Matches compact destination card proportions when `true`.
  final bool isDestination;

  /// Uses a responsive max-extent skeleton grid when `true` (tablet viewports).
  final bool isGrid;

  /// Outer horizontal padding aligned with the active viewport layout.
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;

    if (isGrid) {
      final double maxExtent = isDestination ? 350.0 : 460.0;
      final double itemHeight = isDestination ? 214.0 : 254.0;
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: AppConstants.exploreSectionPreviewLimit,
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: maxExtent,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: itemHeight,
          ),
          itemBuilder: (_, __) => _SkeletonCard(scheme: scheme),
        ),
      );
    }

    final double height = isDestination ? 188 : 268;
    final double width = isDestination ? 168 : 258;

    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        itemCount: AppConstants.exploreSectionPreviewLimit,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, __) => SizedBox(
          width: width,
          child: _SkeletonCard(scheme: scheme),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            flex: 3,
            child: Container(color: scheme.surfaceContainerHigh),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  Container(
                    height: 14,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  Container(
                    height: 12,
                    width: 110,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Inline per-section failure tile keeping healthy Explore sections usable.
class ExploreSectionRetryTile extends StatelessWidget {
  /// Creates an [ExploreSectionRetryTile].
  const ExploreSectionRetryTile({
    required this.message,
    required this.onRetry,
    this.horizontalPadding = AppConstants.sectionSpacing,
    super.key,
  });

  /// Localized failure summary.
  final String message;

  /// Dispatches `ExploreSectionRetried` (`useCache: false`).
  final VoidCallback onRetry;

  /// Outer horizontal padding aligned with phone (`16dp`) or tablet (`24dp`).
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Container(
        padding: const EdgeInsets.all(AppConstants.sectionSpacing),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        ),
        child: Row(
          children: <Widget>[
            Icon(Icons.error_outline_rounded, color: scheme.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: scheme.onErrorContainer,
                ),
              ),
            ),
            const SizedBox(width: 8),
            context.themedTextButton(
              onPressed: onRetry,
              label: l10n.exploreRetry,
              foregroundColor: scheme.onErrorContainer,
            ),
          ],
        ),
      ),
    );
  }
}

/// Subtle M3 card displayed when an Explore query succeeds with zero listings.
class ExploreSectionEmptyTile extends StatelessWidget {
  /// Creates an [ExploreSectionEmptyTile].
  const ExploreSectionEmptyTile({
    required this.message,
    this.icon = Icons.search_off_rounded,
    this.horizontalPadding = AppConstants.sectionSpacing,
    super.key,
  });

  /// Localized empty-state copy.
  final String message;

  /// Leading icon shown inside a subtle tinted badge.
  final IconData icon;

  /// Outer horizontal padding aligned with phone (`16dp`) or tablet (`24dp`).
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppConstants.sectionSpacing),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Material 3 centered full-screen error state used by Search, Section stays,
/// and Destinations screens with a soft tonal icon anchor, concise copy, and
/// clear primary/secondary recovery actions.
class ExploreFullScreenErrorView extends StatelessWidget {
  /// Creates an [ExploreFullScreenErrorView].
  const ExploreFullScreenErrorView({
    required this.errorKey,
    required this.onRetry,
    this.retryAfterSeconds,
    this.secondaryLabel,
    this.onSecondaryTap,
    super.key,
  });

  /// Typed error classification determining the icon, headline, and message.
  final ExploreErrorKey errorKey;

  /// Primary recovery action (`Retry`).
  final VoidCallback onRetry;

  /// Optional `Retry-After` seconds for rate-limited responses.
  final int? retryAfterSeconds;

  /// Optional secondary escape action label (e.g., `"Choose another destination"`).
  final String? secondaryLabel;

  /// Optional callback paired with [secondaryLabel].
  final VoidCallback? onSecondaryTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final bool compact = context.isShortViewport;

    final ({IconData icon, String title, String body}) copy =
        switch (errorKey) {
      ExploreErrorKey.noConnection => (
          icon: Icons.wifi_off_rounded,
          title: l10n.exploreErrorTitleOffline,
          body: l10n.exploreErrorBodyOffline,
        ),
      ExploreErrorKey.timeout => (
          icon: Icons.schedule_rounded,
          title: l10n.exploreErrorTitleTimeout,
          body: l10n.exploreErrorBodyTimeout,
        ),
      ExploreErrorKey.rateLimited => (
          icon: Icons.hourglass_top_rounded,
          title: l10n.exploreErrorTitleRateLimited,
          body: (retryAfterSeconds != null && retryAfterSeconds! > 0)
              ? l10n.exploreErrorBodyRateLimitedWithRetry(retryAfterSeconds!)
              : l10n.exploreErrorBodyRateLimited,
        ),
      ExploreErrorKey.detailsUnavailable => (
          icon: Icons.hotel_class_outlined,
          title: l10n.detailNotAvailableTitle,
          body: l10n.detailNotAvailableBody,
        ),
      ExploreErrorKey.missingApiKey ||
      ExploreErrorKey.unauthorized ||
      ExploreErrorKey.serverError ||
      ExploreErrorKey.unknown =>
        (
          icon: Icons.cloud_off_rounded,
          title: l10n.exploreErrorTitleGeneric,
          body: l10n.exploreErrorBodyGeneric,
        ),
    };

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: AppConstants.pagePadding,
          vertical:
              compact ? AppConstants.sectionSpacing : AppConstants.pagePadding,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: compact ? 56 : 72,
                height: compact ? 56 : 72,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  copy.icon,
                  size: compact ? 28 : 34,
                  color: scheme.primary,
                ),
              ),
              SizedBox(
                height: compact
                    ? AppConstants.itemSpacing * 1.5
                    : AppConstants.sectionSpacing,
              ),
              Text(
                copy.title,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppConstants.itemSpacing),
              Text(
                copy.body,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              SizedBox(
                height: compact
                    ? AppConstants.sectionSpacing
                    : AppConstants.pagePadding,
              ),
              context.themedElevatedButton(
                label: l10n.exploreRetry,
                icon: const Icon(Icons.refresh_rounded),
                onPressed: onRetry,
              ),
              if (secondaryLabel != null && onSecondaryTap != null) ...<Widget>[
                const SizedBox(height: AppConstants.itemSpacing),
                context.themedTextButton(
                  label: secondaryLabel!,
                  onPressed: onSecondaryTap,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
