import 'package:flutter/material.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';

/// ✨ NEW: Global loading overlay that blocks user interaction
///
/// Shows a centered loading indicator with a semi-transparent background
/// Usage:
/// ```dart
/// // Show loading
/// LoadingOverlay.show(context);
///
/// // Hide loading
/// LoadingOverlay.hide(context);
///
/// // Or wrap async operation
/// await LoadingOverlay.wrap(
///   context,
///   future: someAsyncOperation(),
/// );
/// ```
class LoadingOverlay {
  static bool _isShowing = false;
  static BuildContext? _dialogContext;

  /// Show the loading overlay
  ///
  /// [context] - BuildContext to show the dialog
  /// [message] - Optional loading message (default: "Loading...")
  static void show(BuildContext context, {String? message}) {
    // Prevent showing multiple overlays
    if (_isShowing) return;

    _isShowing = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (BuildContext ctx) {
        _dialogContext = ctx;
        if (!_isShowing) {
          final Route<dynamic>? route = ModalRoute.of(ctx);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            try {
              if (ctx.mounted &&
                  route != null &&
                  route.isActive &&
                  route.navigator != null) {
                route.navigator!.removeRoute(route);
              }
            } catch (_) {
              // Route may already be popping/removed.
            }
          });
        }
        return PopScope(
          // Prevent back button / swipe to close
          canPop: false,
          child: _LoadingOverlayWidget(message: message),
        );
      },
    ).then((_) {
      _isShowing = false;
      _dialogContext = null;
    });
  }

  /// Hide the loading overlay
  static void hide() {
    if (!_isShowing) return;

    final BuildContext? dialogCtx = _dialogContext;
    _isShowing = false;
    _dialogContext = null;

    if (dialogCtx == null || !dialogCtx.mounted) return;

    try {
      final Route<dynamic>? route = ModalRoute.of(dialogCtx);
      if (route != null && route.navigator != null) {
        route.navigator!.removeRoute(route);
        return;
      }
      final NavigatorState navigator =
          Navigator.of(dialogCtx, rootNavigator: true);
      if (navigator.canPop()) {
        navigator.pop();
      }
    } catch (_) {
      // ignore
    }
  }

  /// Wrap an async operation with loading overlay
  ///
  /// Automatically shows loading at start and hides when complete
  /// Returns the result of the future
  ///
  /// Example:
  /// ```dart
  /// final result = await LoadingOverlay.wrap(
  ///   context,
  ///   future: authProvider.login(email, password),
  ///   message: "Logging in...",
  /// );
  /// ```
  static Future<T> wrap<T>({
    required BuildContext context,
    required Future<T> future,
    String? message,
  }) async {
    try {
      show(context, message: message);
      final result = await future;
      return result;
    } finally {
      // Always hide loading, even if error occurs
      hide();
    }
  }

  /// Check if loading is currently showing
  static bool get isShowing => _isShowing;
}

/// Internal widget for the loading overlay UI
class _LoadingOverlayWidget extends StatelessWidget {
  final String? message;

  const _LoadingOverlayWidget({this.message});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isDark = context.isDark;
    final isTablet = context.isTabletOrLarger;

    final indicatorSize = isTablet ? 40.0 : 32.0;
    final strokeWidth = isTablet ? 3.5 : 3.0;

    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: isTablet ? 200.0 : 140.0,
            maxWidth: isTablet ? 260.0 : 200.0,
          ),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 28.0 : 18.0,
              vertical: isTablet ? 30.0 : 23.0,
            ),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(isTablet ? 20.0 : 16.0),
              border: Border.all(
                color: isDark
                    ? theme.colorScheme.outlineVariant.withValues(alpha: 0.2)
                    : theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.15),
                  blurRadius: 16.0,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Circular Progress Indicator
                SizedBox(
                  width: indicatorSize,
                  height: indicatorSize,
                  child: CircularProgressIndicator(
                    strokeWidth: strokeWidth,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      theme.colorScheme.primary,
                    ),
                  ),
                ),

                const SizedBox(height: 18.0),

                // Loading text
                Text(
                  message ?? 'Loading...',
                  style: (isTablet
                          ? theme.textTheme.titleSmall
                          : theme.textTheme.bodyMedium)
                      ?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Extension method to easily show/hide loading from context
extension LoadingOverlayExtension on BuildContext {
  /// Show loading overlay
  void showLoading({String? message}) {
    LoadingOverlay.show(this, message: message);
  }

  /// Hide loading overlay
  void hideLoading() {
    LoadingOverlay.hide();
  }

  /// Wrap future with loading
  Future<T> withLoading<T>({required Future<T> future, String? message}) {
    return LoadingOverlay.wrap(context: this, future: future, message: message);
  }
}
