import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';

/// Translucent circular `48dp` back navigation button used outside auth glass cards.
class AuthBackButton extends StatelessWidget {
  /// Creates an [AuthBackButton].
  const AuthBackButton({required this.onPressed, super.key});

  /// Navigation callback triggered when tapped.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;

    return IconButton(
      onPressed: onPressed,
      icon: const Icon(Icons.arrow_back),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      constraints: const BoxConstraints(
        minWidth: AppConstants.minTapTargetSize,
        minHeight: AppConstants.minTapTargetSize,
      ),
      style: IconButton.styleFrom(
        backgroundColor: scheme.surfaceContainerLowest.withValues(alpha: 0.65),
        foregroundColor: scheme.onSurface,
      ),
    );
  }
}
