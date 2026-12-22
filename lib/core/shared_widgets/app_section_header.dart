import 'package:flutter/material.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';

/// Shared section heading row with an optional trailing action button
/// (`"See all"`, `"Show all (N)"`, `"Show less"`, etc.).
class AppSectionHeader extends StatelessWidget {
  /// Creates an [AppSectionHeader].
  const AppSectionHeader({
    required this.title,
    this.actionLabel,
    this.onActionTap,
    this.padding = EdgeInsets.zero,
    this.titleStyle,
    this.maxTitleLines = 2,
    this.shrinkWrapAction = true,
    super.key,
  });

  /// Section title text.
  final String title;

  /// Optional trailing text button label; button is hidden when `null` or
  /// [onActionTap] is `null`.
  final String? actionLabel;

  /// Callback invoked when the trailing action button is pressed.
  final VoidCallback? onActionTap;

  /// Outer padding around the header row.
  final EdgeInsetsGeometry padding;

  /// Optional custom [TextStyle] for [title].
  final TextStyle? titleStyle;

  /// Maximum lines allowed for [title].
  final int maxTitleLines;

  /// When `true`, uses `MaterialTapTargetSize.shrinkWrap` so inline headers
  /// align tightly with surrounding section dividers.
  final bool shrinkWrapAction;

  @override
  Widget build(BuildContext context) {
    final bool showAction = actionLabel != null && onActionTap != null;
    final ButtonStyle? actionStyle = shrinkWrapAction
        ? context.theme.textButtonTheme.style?.copyWith(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          )
        : null;

    return Padding(
      padding: padding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              maxLines: maxTitleLines,
              overflow: TextOverflow.ellipsis,
              style: titleStyle ??
                  context.textTheme.titleLarge?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          if (showAction)
            context.themedTextButton(
              label: actionLabel,
              style: actionStyle,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: const Size(48, 32),
              onPressed: onActionTap,
            ),
        ],
      ),
    );
  }
}
