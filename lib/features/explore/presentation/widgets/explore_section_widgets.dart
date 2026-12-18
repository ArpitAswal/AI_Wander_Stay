import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/explore/presentation/widgets/stay_listing_card.dart';

/// Shared section header with title and optional `"See all"` text action.
class ExploreSectionHeader extends StatelessWidget {
  /// Creates an [ExploreSectionHeader].
  const ExploreSectionHeader({
    required this.title,
    this.onSeeAllTap,
    super.key,
  });

  /// Localized section heading text.
  final String title;

  /// Optional `"See all"` callback opening Search with this section's context.
  final VoidCallback? onSeeAllTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.sectionSpacing,
      ),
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
    required this.isSaved,
    required this.onStayTap,
    required this.onToggleSave,
    super.key,
  });

  /// Loaded stays for the horizontal rail.
  final List<StayListing> stays;

  /// Predicate returning `true` when a listing ID is saved locally.
  final bool Function(String stayId) isSaved;

  /// Opens listing detail stub.
  final ValueChanged<StayListing> onStayTap;

  /// Toggles saved status in `SavedStaysCubit`.
  final ValueChanged<StayListing> onToggleSave;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: StayListingCard.calculateCardHeight(context),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.sectionSpacing,
        ),
        itemCount: stays.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (BuildContext context, int index) {
          final StayListing stay = stays[index];
          return StayListingCard(
            width: 258,
            listing: stay,
            isSaved: isSaved(stay.id),
            onTap: () => onStayTap(stay),
            onToggleSave: () => onToggleSave(stay),
          );
        },
      ),
    );
  }
}

/// Adaptive 2-column (Medium) or 3-column (Expanded+) grid for `"Featured stays"`
/// on tablet viewports.
class ExploreFeaturedGrid extends StatelessWidget {
  /// Creates an [ExploreFeaturedGrid].
  const ExploreFeaturedGrid({
    required this.stays,
    required this.columns,
    required this.isSaved,
    required this.onStayTap,
    required this.onToggleSave,
    super.key,
  });

  /// Loaded featured stays.
  final List<StayListing> stays;

  /// Responsive grid column count (`2` for Medium, `3` for Expanded+).
  final int columns;

  /// Predicate returning `true` when a listing ID is saved locally.
  final bool Function(String stayId) isSaved;

  /// Opens listing detail stub.
  final ValueChanged<StayListing> onStayTap;

  /// Toggles saved status in `SavedStaysCubit`.
  final ValueChanged<StayListing> onToggleSave;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.sectionSpacing,
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: stays.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          mainAxisExtent: StayListingCard.calculateCardHeight(context),
        ),
        itemBuilder: (BuildContext context, int index) {
          final StayListing stay = stays[index];
          return StayListingCard(
            listing: stay,
            isSaved: isSaved(stay.id),
            onTap: () => onStayTap(stay),
            onToggleSave: () => onToggleSave(stay),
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
    this.gridColumns = 2,
    super.key,
  });

  /// Matches compact destination card proportions when `true`.
  final bool isDestination;

  /// Uses a multi-column skeleton grid when `true` (tablets Featured stays).
  final bool isGrid;

  /// Column count when [isGrid] is `true`.
  final int gridColumns;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;

    if (isGrid) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.sectionSpacing,
        ),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: gridColumns,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: gridColumns,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: 260,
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
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.sectionSpacing,
        ),
        itemCount: 3,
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
    super.key,
  });

  /// Localized failure summary.
  final String message;

  /// Dispatches `ExploreSectionRetried` (`useCache: false`).
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.sectionSpacing,
      ),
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
    super.key,
  });

  /// Localized empty-state copy.
  final String message;

  /// Leading icon shown inside a subtle tinted badge.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.sectionSpacing,
      ),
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
