import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';

/// Single app-wide adaptive Material 3 confirmation dialog for WanderStay.
///
/// Inherits [ThemeData.dialogTheme], [TextTheme], and `AppButtonExtensions`
/// (`themedTextButton` + `themedElevatedButton`) by default while exposing
/// selective property overrides for both buttons and dialog geometry.
///
/// Always pass [routeName] to [show] so `AppNavigationObserver` logs a
/// human-readable route identifier instead of `<DialogRoute>`.
class AppConfirmDialog extends StatelessWidget {
  /// Creates an [AppConfirmDialog].
  const AppConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel,
    this.icon,
    this.maxWidth,
    this.backgroundColor,
    this.shape,
    this.titleStyle,
    this.messageStyle,
    this.confirmStyle,
    this.confirmBackgroundColor,
    this.confirmForegroundColor,
    this.confirmBorderRadius,
    this.confirmPadding,
    this.confirmSide,
    this.confirmLabelStyle,
    this.cancelStyle,
    this.cancelBackgroundColor,
    this.cancelForegroundColor,
    this.cancelBorderRadius,
    this.cancelPadding,
    this.cancelSide,
    this.cancelLabelStyle,
    super.key,
  });

  static const double _compactMaxWidth = 380.0;
  static const double _tabletMaxWidth = 460.0;

  /// Bold dialog headline.
  final String title;

  /// Explanatory body copy displayed below [title].
  final String message;

  /// Label for the primary confirmation CTA button.
  final String confirmLabel;

  /// Label for the secondary cancel CTA button (`MaterialLocalizations`
  /// `cancelButtonLabel` is used when omitted).
  final String? cancelLabel;

  /// Optional leading/top icon shown above [title].
  final Widget? icon;

  /// Optional maximum dialog width override across larger viewports.
  final double? maxWidth;

  /// Optional override for `DialogTheme.backgroundColor`.
  final Color? backgroundColor;

  /// Optional override for `DialogTheme.shape`.
  final ShapeBorder? shape;

  /// Optional override for the title text style.
  final TextStyle? titleStyle;

  /// Optional override for the body message text style.
  final TextStyle? messageStyle;

  /// Full style override for the confirm button.
  final ButtonStyle? confirmStyle;

  /// Optional background color override for the confirm button.
  final Color? confirmBackgroundColor;

  /// Optional foreground color override for the confirm button.
  final Color? confirmForegroundColor;

  /// Optional corner radius override for the confirm button.
  final double? confirmBorderRadius;

  /// Optional padding override for the confirm button.
  final EdgeInsetsGeometry? confirmPadding;

  /// Optional border side override for the confirm button.
  final BorderSide? confirmSide;

  /// Optional text style override for the confirm button label.
  final TextStyle? confirmLabelStyle;

  /// Full style override for the cancel button.
  final ButtonStyle? cancelStyle;

  /// Optional background color override for the cancel button.
  final Color? cancelBackgroundColor;

  /// Optional foreground color override for the cancel button.
  final Color? cancelForegroundColor;

  /// Optional corner radius override for the cancel button.
  final double? cancelBorderRadius;

  /// Optional padding override for the cancel button.
  final EdgeInsetsGeometry? cancelPadding;

  /// Optional border side override for the cancel button.
  final BorderSide? cancelSide;

  /// Optional text style override for the cancel button label.
  final TextStyle? cancelLabelStyle;

  /// Displays an adaptive [AppConfirmDialog] using [routeName] for navigation
  /// logging (`RouteSettings(name: routeName)`).
  ///
  /// Returns `true` only when the user taps the confirm action; tapping Cancel,
  /// dismissing outside (`barrierDismissible == true`), or pressing system Back
  /// resolves to `false`.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    String? cancelLabel,
    String? routeName,
    bool barrierDismissible = true,
    Widget? icon,
    double? maxWidth,
    Color? backgroundColor,
    ShapeBorder? shape,
    TextStyle? titleStyle,
    TextStyle? messageStyle,
    ButtonStyle? confirmStyle,
    Color? confirmBackgroundColor,
    Color? confirmForegroundColor,
    double? confirmBorderRadius,
    EdgeInsetsGeometry? confirmPadding,
    BorderSide? confirmSide,
    TextStyle? confirmLabelStyle,
    ButtonStyle? cancelStyle,
    Color? cancelBackgroundColor,
    Color? cancelForegroundColor,
    double? cancelBorderRadius,
    EdgeInsetsGeometry? cancelPadding,
    BorderSide? cancelSide,
    TextStyle? cancelLabelStyle,
  }) async {
    final bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      routeSettings: (routeName != null && routeName.isNotEmpty)
          ? RouteSettings(name: routeName)
          : null,
      builder: (_) => AppConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        icon: icon,
        maxWidth: maxWidth,
        backgroundColor: backgroundColor,
        shape: shape,
        titleStyle: titleStyle,
        messageStyle: messageStyle,
        confirmStyle: confirmStyle,
        confirmBackgroundColor: confirmBackgroundColor,
        confirmForegroundColor: confirmForegroundColor,
        confirmBorderRadius: confirmBorderRadius,
        confirmPadding: confirmPadding,
        confirmSide: confirmSide,
        confirmLabelStyle: confirmLabelStyle,
        cancelStyle: cancelStyle,
        cancelBackgroundColor: cancelBackgroundColor,
        cancelForegroundColor: cancelForegroundColor,
        cancelBorderRadius: cancelBorderRadius,
        cancelPadding: cancelPadding,
        cancelSide: cancelSide,
        cancelLabelStyle: cancelLabelStyle,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final bool isCompact = context.isCompact;
    final bool isShort = context.isShortViewport;
    final double resolvedMaxWidth =
        maxWidth ?? (isCompact ? _compactMaxWidth : _tabletMaxWidth);
    final double horizontalInset =
        isCompact ? AppConstants.pagePadding : AppConstants.pagePadding * 1.5;
    final double verticalInset =
        isShort ? AppConstants.sectionSpacing : AppConstants.pagePadding;

    final String effectiveCancelLabel =
        cancelLabel ?? MaterialLocalizations.of(context).cancelButtonLabel;

    return AlertDialog(
      icon: icon,
      backgroundColor: backgroundColor,
      shape: shape,
      insetPadding: EdgeInsets.symmetric(
        horizontal: horizontalInset,
        vertical: verticalInset,
      ),
      titlePadding: EdgeInsetsDirectional.fromSTEB(
        AppConstants.pagePadding,
        isShort ? AppConstants.sectionSpacing : AppConstants.pagePadding,
        AppConstants.pagePadding,
        AppConstants.itemSpacing,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppConstants.pagePadding,
        vertical: AppConstants.itemSpacing / 2,
      ),
      actionsPadding: EdgeInsetsDirectional.fromSTEB(
        AppConstants.sectionSpacing,
        AppConstants.itemSpacing * 1.5,
        AppConstants.pagePadding,
        isShort ? AppConstants.sectionSpacing : AppConstants.pagePadding,
      ),
      actionsOverflowButtonSpacing: AppConstants.itemSpacing,
      title: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: resolvedMaxWidth),
        child: Text(title, style: titleStyle),
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: resolvedMaxWidth),
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Text(message, style: messageStyle),
        ),
      ),
      actions: <Widget>[
        context.themedTextButton(
          onPressed: () => Navigator.of(context).pop(false),
          label: effectiveCancelLabel,
          style: cancelStyle,
          backgroundColor: cancelBackgroundColor,
          foregroundColor: cancelForegroundColor,
          borderRadius: cancelBorderRadius,
          padding: cancelPadding,
          side: cancelSide,
          labelStyle: cancelLabelStyle,
        ),
        context.themedElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          label: confirmLabel,
          style: confirmStyle,
          backgroundColor: confirmBackgroundColor,
          foregroundColor: confirmForegroundColor,
          borderRadius: confirmBorderRadius,
          padding: confirmPadding,
          side: confirmSide,
          labelStyle: confirmLabelStyle,
        ),
      ],
    );
  }
}
