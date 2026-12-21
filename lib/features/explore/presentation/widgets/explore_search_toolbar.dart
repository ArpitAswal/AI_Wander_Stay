import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_search_models.dart';

/// Compact search results toolbar displaying available stay count, the Filter
/// bottom-sheet icon button (with active-filter badge), and `getSortBy` dropdown.
class ExploreSearchToolbar extends StatelessWidget {
  /// Creates an [ExploreSearchToolbar].
  const ExploreSearchToolbar({
    required this.totalCount,
    required this.activeFilterCount,
    required this.sortOptions,
    required this.selectedSort,
    required this.onFilterTap,
    required this.onSortChanged,
    this.status = ExploreSectionStatus.loaded,
    super.key,
  });

  final int totalCount;
  final int activeFilterCount;
  final List<ExploreSortOption> sortOptions;
  final ExploreSortOption? selectedSort;
  final VoidCallback onFilterTap;
  final ValueChanged<ExploreSortOption?> onSortChanged;
  final ExploreSectionStatus status;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    final (String label, Color? color, FontWeight weight) statusCopy =
        switch (status) {
      ExploreSectionStatus.loaded => (
          l10n.searchAvailableCount(totalCount),
          null,
          FontWeight.w700,
        ),
      ExploreSectionStatus.initial || ExploreSectionStatus.loading => (
          l10n.searchToolbarLoading,
          scheme.onSurfaceVariant,
          FontWeight.w500,
        ),
      ExploreSectionStatus.failure => (
          l10n.searchToolbarUnavailable,
          scheme.onSurfaceVariant,
          FontWeight.w500,
        ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.sectionSpacing,
        vertical: AppConstants.itemSpacing,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              statusCopy.$1,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleSmall?.copyWith(
                color: statusCopy.$2,
                fontWeight: statusCopy.$3,
              ),
            ),
          ),
          IconButton(
            onPressed: onFilterTap,
            tooltip: l10n.searchFilterTooltip,
            constraints: const BoxConstraints.tightFor(
              width: AppConstants.minTapTargetSize,
              height: AppConstants.minTapTargetSize,
            ),
            icon: Badge.count(
              count: activeFilterCount,
              isLabelVisible: activeFilterCount > 0,
              child: Icon(
                Icons.tune_rounded,
                color: activeFilterCount > 0
                    ? scheme.primary
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 190),
            child: PopupMenuButton<String?>(
              initialValue: selectedSort?.id,
              onSelected: (String? id) {
                if (id == null) {
                  onSortChanged(null);
                  return;
                }
                final ExploreSortOption? picked =
                    sortOptions.cast<ExploreSortOption?>().firstWhere(
                          (ExploreSortOption? o) => o?.id == id,
                          orElse: () => null,
                        );
                onSortChanged(picked);
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String?>>[
                PopupMenuItem<String?>(
                  value: null,
                  child: Text(
                    l10n.searchSortDefault,
                    style: textTheme.labelMedium,
                  ),
                ),
                ...sortOptions.map(
                  (ExploreSortOption opt) => PopupMenuItem<String?>(
                    value: opt.id,
                    child: Text(
                      opt.title,
                      style: textTheme.labelMedium,
                    ),
                  ),
                ),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppConstants.chipRadius),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        selectedSort?.title ?? l10n.searchSortDefault,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelMedium,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
