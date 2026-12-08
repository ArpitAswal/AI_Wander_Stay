import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';

/// Shared inline form error banner with an optional trailing action button
/// (such as `"Retry"` or `"Contact support"`).
class AuthErrorBanner extends StatelessWidget {
  /// Creates an [AuthErrorBanner].
  const AuthErrorBanner({
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  /// Human-readable error message displayed inside the banner.
  final String message;

  /// Optional action button label shown at the trailing edge.
  final String? actionLabel;

  /// Callback invoked when [actionLabel] is tapped.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.sectionSpacing,
        vertical: AppConstants.itemSpacing,
      ),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(AppConstants.snackBarRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.error_outline,
                  color: scheme.onErrorContainer,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppConstants.itemSpacing),
              Expanded(
                child: Text(
                  message,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
          if (actionLabel != null && onAction != null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: context.themedTextButton(
                onPressed: onAction,
                label: actionLabel!,
                foregroundColor: scheme.onErrorContainer,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.itemSpacing,
                  vertical: AppConstants.itemSpacing / 2,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
