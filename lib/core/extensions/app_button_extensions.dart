import 'package:flutter/material.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';

/// Reusable themed Material 3 button builders on [BuildContext].
///
/// Each helper delegates to the active `ThemeData` button theme (`AppTheme`)
/// by default and merges any optional [style] override cleanly on top.
extension AppButtonExtensions on BuildContext {
  /// Builds an [ElevatedButton] styled by `ThemeData.elevatedButtonTheme` with
  /// an optional [style] override and optional leading [icon].
  Widget themedElevatedButton({
    required VoidCallback? onPressed,
    String? label,
    Widget? child,
    Widget? icon,
    ButtonStyle? style,
  }) {
    assert(label != null || child != null, 'Provide either label or child.');
    final Widget content = child ?? Text(label!);

    if (icon != null) {
      return ElevatedButton.icon(
        onPressed: onPressed,
        style: style,
        icon: icon,
        label: content,
      );
    }

    return ElevatedButton(
      onPressed: onPressed,
      style: style,
      child: content,
    );
  }

  /// Builds an [OutlinedButton] styled by `ThemeData.outlinedButtonTheme` with
  /// an optional [style] override and optional leading [icon].
  Widget themedOutlinedButton({
    required VoidCallback? onPressed,
    String? label,
    Widget? child,
    Widget? icon,
    ButtonStyle? style,
  }) {
    assert(label != null || child != null, 'Provide either label or child.');
    final Widget content = child ?? Text(label!);

    if (icon != null) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        style: style,
        icon: icon,
        label: content,
      );
    }

    return OutlinedButton(
      onPressed: onPressed,
      style: style,
      child: content,
    );
  }

  /// Builds a [TextButton] styled by `ThemeData.textButtonTheme` with an
  /// optional [style] override and optional leading [icon].
  Widget themedTextButton({
    required VoidCallback? onPressed,
    String? label,
    Widget? child,
    Widget? icon,
    ButtonStyle? style,
    TextStyle? labelStyle,
  }) {
    assert(label != null || child != null, 'Provide either label or child.');
    final Widget content = child ??
        Text(
          label!,
          style: labelStyle ??
              textTheme.bodyMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
        );

    if (icon != null) {
      return TextButton.icon(
        onPressed: onPressed,
        style: style,
        icon: icon,
        label: content,
      );
    }

    return TextButton(
      onPressed: onPressed,
      style: style,
      child: content,
    );
  }
}
