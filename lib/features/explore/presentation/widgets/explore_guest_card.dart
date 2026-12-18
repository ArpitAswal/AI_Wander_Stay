import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';

/// Guest-only call-to-action card shown at the bottom of Explore encouraging
/// sign-in while preserving full guest browsing & local heart bookmarks.
class ExploreGuestCard extends StatelessWidget {
  /// Creates an [ExploreGuestCard].
  const ExploreGuestCard({
    required this.onLoginTap,
    super.key,
  });

  /// Navigates to `/auth?from=/explore`.
  final VoidCallback onLoginTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    return Card(
      margin: EdgeInsets.zero,
      color: scheme.secondaryContainer.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.bookmark_added_outlined,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: AppConstants.sectionSpacing),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.exploreGuestCardTitle,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.exploreGuestCardBody,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.sectionSpacing),
            SizedBox(
              width: double.infinity,
              child: context.themedElevatedButton(
                onPressed: onLoginTap,
                label: l10n.exploreGuestCardAction,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
