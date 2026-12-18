import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';

/// Phase 5 destination & filter search placeholder route pushed from Explore
/// (`Where to?` search pill, destination cards, type chips, and `See all`).
class ExploreSearchScreen extends StatelessWidget {
  /// Creates an [ExploreSearchScreen] carrying optional initial [args].
  const ExploreSearchScreen({
    this.args,
    super.key,
  });

  /// Initial destination, category, date range, and heading context from Explore.
  final ExploreSearchArgs? args;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final StayCategory activeCategory = args?.category ?? StayCategory.all;
    final String? destinationLabel = args?.destination?.subtitleLabel;
    final String categoryLabel =
        AppLocalization.resolveStayCategory(l10n, activeCategory);

    return Scaffold(
      appBar: AppBar(
        title: Text(args?.sectionTitle ?? l10n.exploreSearchStubTitle),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.pagePadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.search_rounded,
                    size: 32,
                    color: scheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: AppConstants.sectionSpacing),
                Text(
                  l10n.exploreSearchStubTitle,
                  style: textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppConstants.itemSpacing),
                Wrap(
                  spacing: AppConstants.itemSpacing,
                  runSpacing: AppConstants.itemSpacing,
                  alignment: WrapAlignment.center,
                  children: <Widget>[
                    if (destinationLabel != null)
                      Chip(
                        avatar:
                            const Icon(Icons.location_on_outlined, size: 16),
                        label: Text(destinationLabel),
                      ),
                    Chip(
                      avatar: const Icon(Icons.tune_rounded, size: 16),
                      label: Text(categoryLabel),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.sectionSpacing),
                Text(
                  l10n.exploreSearchStubComingSoon,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
