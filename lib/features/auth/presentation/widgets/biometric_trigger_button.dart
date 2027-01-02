import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';

/// Compact centered biometric quick sign-in action displaying only the
/// fingerprint icon and action label in a horizontal row.
class BiometricTriggerButton extends StatelessWidget {
  /// Creates a [BiometricTriggerButton].
  const BiometricTriggerButton({
    required this.label,
    required this.enabled,
    required this.onPressed,
    super.key,
  });

  /// Localized trigger label (e.g. `USE FINGERPRINT`).
  final String label;

  /// Whether user interaction is currently enabled.
  final bool enabled;

  /// Invoked when the user taps the biometric row.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final Color foreground =
        enabled ? scheme.primary : scheme.onSurface.withValues(alpha: 0.38);

    return Center(
      child: context.themedTextButton(
        onPressed: enabled ? onPressed : null,
        icon: Icon(
          Icons.fingerprint_rounded,
          size: AppConstants.defaultIconSize,
          color: foreground,
        ),
        label: label,
        foregroundColor: foreground,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.sectionSpacing,
          vertical: AppConstants.itemSpacing,
        ),
        labelStyle: context.textTheme.labelLarge?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
