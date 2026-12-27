import 'package:flutter/material.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';

/// Reusable themed Material 3 button builders on [BuildContext].
///
/// Each helper starts from `ThemeData`'s button theme (`AppTheme`) by default
/// and lets callers override common properties (such as [shape], [borderRadius],
/// [backgroundColor], [foregroundColor], [padding], [side], or full [style])
/// concisely via `copyWith`.
extension AppButtonExtensions on BuildContext {
  /// Builds an [ElevatedButton] styled by `ThemeData.elevatedButtonTheme` with
  /// optional property or [style] overrides and optional leading [icon].
  Widget themedElevatedButton({
    required VoidCallback? onPressed,
    String? label,
    Widget? child,
    Widget? icon,
    ButtonStyle? style,
    Color? backgroundColor,
    Color? foregroundColor,
    OutlinedBorder? shape,
    double? borderRadius,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    BorderSide? side,
    TextStyle? labelStyle,
  }) {
    assert(label != null || child != null, 'Provide either label or child.');
    final Widget content = child ??
        Text(label!,
            style: labelStyle ??
                textTheme.bodyMedium?.copyWith(
                  color: onPressed == null
                      ? colorScheme.onSurface.withValues(alpha: 0.38)
                      : colorScheme.onPrimary,
                  fontWeight: FontWeight.w600,
                ));
    final ButtonStyle? effectiveStyle = _mergeStyle(
      style ?? theme.elevatedButtonTheme.style,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      shape: shape,
      borderRadius: borderRadius,
      padding: padding,
      minimumSize: minimumSize,
      side: side,
    );

    if (icon != null) {
      return ElevatedButton.icon(
        onPressed: onPressed,
        style: effectiveStyle,
        icon: icon,
        label: content,
      );
    }

    return ElevatedButton(
      onPressed: onPressed,
      style: effectiveStyle,
      child: content,
    );
  }

  /// Builds an [OutlinedButton] styled by `ThemeData.outlinedButtonTheme` with
  /// optional property or [style] overrides and optional leading [icon].
  Widget themedOutlinedButton({
    required VoidCallback? onPressed,
    String? label,
    Widget? child,
    Widget? icon,
    ButtonStyle? style,
    Color? backgroundColor,
    Color? foregroundColor,
    OutlinedBorder? shape,
    double? borderRadius,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    BorderSide? side,
    TextStyle? labelStyle,
  }) {
    assert(label != null || child != null, 'Provide either label or child.');
    final Widget content = child ??
        Text(label!,
            style: labelStyle ??
                textTheme.bodyMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ));
    final ButtonStyle? effectiveStyle = _mergeStyle(
      style ?? theme.outlinedButtonTheme.style,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      shape: shape,
      borderRadius: borderRadius,
      padding: padding,
      minimumSize: minimumSize,
      side: side,
    );

    if (icon != null) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        style: effectiveStyle,
        icon: icon,
        label: content,
      );
    }

    return OutlinedButton(
      onPressed: onPressed,
      style: effectiveStyle,
      child: content,
    );
  }

  /// Builds a [TextButton] styled by `ThemeData.textButtonTheme` with
  /// optional property or [style] overrides and optional leading [icon].
  Widget themedTextButton({
    required VoidCallback? onPressed,
    String? label,
    Widget? child,
    Widget? icon,
    ButtonStyle? style,
    Color? backgroundColor,
    Color? foregroundColor,
    OutlinedBorder? shape,
    double? borderRadius,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    BorderSide? side,
    TextStyle? labelStyle,
  }) {
    assert(label != null || child != null, 'Provide either label or child.');
    final Widget content = child ??
        Text(
          label!,
          style: labelStyle ??
              textTheme.bodyMedium?.copyWith(
                color: foregroundColor ?? colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
        );
    final ButtonStyle? effectiveStyle = _mergeStyle(
      style ?? theme.textButtonTheme.style,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      shape: shape,
      borderRadius: borderRadius,
      padding: padding,
      minimumSize: minimumSize,
      side: side,
    );

    if (icon != null) {
      return TextButton.icon(
        onPressed: onPressed,
        style: effectiveStyle,
        icon: icon,
        label: content,
      );
    }

    return TextButton(
      onPressed: onPressed,
      style: effectiveStyle,
      child: content,
    );
  }

  ButtonStyle? _mergeStyle(
    ButtonStyle? base, {
    Color? backgroundColor,
    Color? foregroundColor,
    OutlinedBorder? shape,
    double? borderRadius,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    BorderSide? side,
  }) {
    final bool hasOverrides = backgroundColor != null ||
        foregroundColor != null ||
        shape != null ||
        borderRadius != null ||
        padding != null ||
        minimumSize != null ||
        side != null;

    if (!hasOverrides) return base;

    final OutlinedBorder? resolvedShape = shape ??
        (borderRadius != null
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              )
            : null);

    return (base ?? const ButtonStyle()).copyWith(
      backgroundColor: backgroundColor != null
          ? WidgetStatePropertyAll<Color>(backgroundColor)
          : null,
      foregroundColor: foregroundColor != null
          ? WidgetStatePropertyAll<Color>(foregroundColor)
          : null,
      shape: resolvedShape != null
          ? WidgetStatePropertyAll<OutlinedBorder>(resolvedShape)
          : null,
      padding: padding != null
          ? WidgetStatePropertyAll<EdgeInsetsGeometry>(padding)
          : null,
      minimumSize: minimumSize != null
          ? WidgetStatePropertyAll<Size>(minimumSize)
          : null,
      side: side != null ? WidgetStatePropertyAll<BorderSide>(side) : null,
    );
  }
}
