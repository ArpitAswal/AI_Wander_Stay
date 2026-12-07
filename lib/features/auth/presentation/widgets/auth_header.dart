import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';

/// Shared header for auth screens containing an optional back button,
/// screen [title], and supporting [subtitle].
class AuthHeader extends StatelessWidget {
  /// Creates an [AuthHeader].
  const AuthHeader({
    required this.title,
    required this.subtitle,
    this.onBack,
    super.key,
  });

  /// Primary heading (e.g. `"Create account"`).
  final String title;

  /// Supporting subtitle beneath [title].
  final String subtitle;

  /// Back button callback; defaults to popping via `context.appNavigator` when
  /// [showBack] is true.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IconButton(
          onPressed: onBack ??
              () {
                if (context.appNavigator.canPop) {
                  context.appNavigator.pop();
                }
              },
          icon: const Icon(Icons.arrow_back),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(
            minWidth: AppConstants.minTapTargetSize,
            minHeight: AppConstants.minTapTargetSize,
          ),
          alignment: AlignmentDirectional.centerStart,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        ),
        const SizedBox(height: AppConstants.itemSpacing),
        Text(title, style: context.textTheme.headlineSmall),
        const SizedBox(height: AppConstants.itemSpacing / 2),
        Text(
          subtitle,
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
