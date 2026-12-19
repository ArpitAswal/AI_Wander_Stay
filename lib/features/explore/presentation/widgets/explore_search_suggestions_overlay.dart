import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';

/// Floating dropdown overlay anchored under the Search field showing recent
/// searches (at most 5 items).
///
/// Expands to fit all items without scrolling on standard viewports; falls back
/// to scrollable on short landscape viewports (`height <= 550`) to avoid overflow.
class ExploreSearchSuggestionsOverlay extends StatelessWidget {
  /// Creates an [ExploreSearchSuggestionsOverlay].
  const ExploreSearchSuggestionsOverlay({
    required this.isTypingNewQuery,
    required this.isLoading,
    required this.items,
    required this.onSelect,
    this.maxHeight,
    super.key,
  });

  final bool isTypingNewQuery;
  final bool isLoading;
  final List<DestinationItem> items;
  final ValueChanged<DestinationItem> onSelect;
  final double? maxHeight;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final String heading =
        isTypingNewQuery ? l10n.searchSuggestionsTitle : l10n.searchRecentTitle;
    final double? heightCap = maxHeight;

    final Widget list = ListView.separated(
      shrinkWrap: true,
      physics: heightCap == null
          ? const NeverScrollableScrollPhysics()
          : const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      itemCount: items.length,
      separatorBuilder: (_, __) => Divider(
        height: AppConstants.dividerSpace,
        thickness: AppConstants.dividerThickness,
        indent: 56,
        endIndent: 12,
        color: scheme.outlineVariant.withValues(alpha: 0.4),
      ),
      itemBuilder: (BuildContext context, int index) {
        final DestinationItem item = items[index];
        final String subtitle = item.subtitleLabel.trim();
        final bool showSubtitle = subtitle.isNotEmpty &&
            subtitle.toLowerCase() != item.name.trim().toLowerCase();

        return InkWell(
          borderRadius: BorderRadius.circular(AppConstants.inputRadius),
          onTap: () => onSelect(item),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isTypingNewQuery
                        ? Icons.location_on_outlined
                        : Icons.history_rounded,
                    color: scheme.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (showSubtitle) ...<Widget>[
                        const SizedBox(height: 1),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.north_west_rounded,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        );
      },
    );

    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.schedule_rounded,
                size: 14,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                heading,
                style: textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
        if (isLoading) const LinearProgressIndicator(minHeight: 2),
        if (items.isNotEmpty) heightCap == null ? list : Flexible(child: list),
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.sectionSpacing,
      ),
      child: Material(
        elevation: 8,
        shadowColor: scheme.shadow.withValues(alpha: 0.16),
        color: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.8),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: heightCap == null
            ? content
            : ConstrainedBox(
                constraints: BoxConstraints(maxHeight: heightCap),
                child: content,
              ),
      ),
    );
  }
}
