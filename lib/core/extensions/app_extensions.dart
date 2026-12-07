import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/enums/window_size_enums.dart';
import 'package:wanderstay/core/router/app_navigator.dart';

export 'package:wanderstay/core/enums/window_size_enums.dart';

/// Adaptive UI, Material 3 theme, orientation, and viewport helpers on
/// [BuildContext].
///
/// Centralizes `Theme.of(context)` and `MediaQuery.*Of(context)` lookups so
/// widgets only rebuild for the specific `MediaQuery` aspect they read.
extension BuildContextExtensions on BuildContext {
  // ---------------------------------------------------------------------------
  // Theme & Brightness — quick access to active M3 theme properties.
  // ---------------------------------------------------------------------------

  /// Nearest [ThemeData] from the widget tree.
  ThemeData get theme => Theme.of(this);

  /// Active Material 3 [ColorScheme] (`AppColors.lightColorScheme` / `darkColorScheme`).
  ColorScheme get colorScheme => theme.colorScheme;

  /// Active Material 3 [TextTheme] (`AppTextStyles.textTheme`).
  TextTheme get textTheme => theme.textTheme;

  /// Active theme [Brightness] (`Brightness.light` or `Brightness.dark`).
  Brightness get brightness => colorScheme.brightness;

  /// `true` when the active theme is dark mode (`Brightness.dark`).
  bool get isDark => brightness == Brightness.dark;

  /// `true` when the active theme is light mode (`Brightness.light`).
  bool get isLight => brightness == Brightness.light;

  // ---------------------------------------------------------------------------
  // Screen Geometry, Orientation & System Insets
  // ---------------------------------------------------------------------------

  /// Current viewport [Size] via `MediaQuery.sizeOf` (avoids unnecessary
  /// rebuilds when only keyboard insets or text scale change).
  Size get screenSize => MediaQuery.sizeOf(this);

  /// Current logical viewport width in `dp`.
  double get screenWidth => screenSize.width;

  /// Current logical viewport height in `dp`.
  double get screenHeight => screenSize.height;

  /// Current device [Orientation] via `MediaQuery.orientationOf`.
  Orientation get orientation => MediaQuery.orientationOf(this);

  /// `true` when viewport height is greater than or equal to width.
  bool get isPortrait => orientation == Orientation.portrait;

  /// `true` when viewport width is greater than height.
  bool get isLandscape => orientation == Orientation.landscape;

  /// Safe-area system padding (notches, status bar, gesture bar).
  EdgeInsets get viewPadding => MediaQuery.viewPaddingOf(this);

  /// System view insets (primarily on-screen keyboard height).
  EdgeInsets get viewInsets => MediaQuery.viewInsetsOf(this);

  /// `true` when the soft keyboard or bottom system inset is visible.
  bool get isKeyboardOpen => viewInsets.bottom > 0;

  /// Dismisses active text-field focus and closes the soft keyboard without
  /// leaving leaf fields retained in the route's focus scope.
  void unfocusKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

  /// Typed app-wide [AppNavigator] registered in `Injection` (`get_it`).
  AppNavigator get appNavigator => Injection.getIt<AppNavigator>();

  // ---------------------------------------------------------------------------
  // Material 3 Adaptive Window Size Classes
  // ---------------------------------------------------------------------------

  /// Classifies [screenWidth] into the 5 Material 3 [WindowSizeClass] tiers.
  WindowSizeClass get windowWidthClass {
    final double width = screenWidth;
    if (width < AppConstants.compactBreakpoint) {
      return WindowSizeClass.compact;
    }
    if (width < AppConstants.mediumBreakpoint) {
      return WindowSizeClass.medium;
    }
    if (width < AppConstants.expandedBreakpoint) {
      return WindowSizeClass.expanded;
    }
    if (width < AppConstants.largeBreakpoint) {
      return WindowSizeClass.large;
    }
    return WindowSizeClass.extraLarge;
  }

  /// Classifies [screenHeight] into the 3 Material 3 [WindowHeightClass] tiers.
  WindowHeightClass get windowHeightClass {
    final double height = screenHeight;
    if (height < AppConstants.compactHeightBreakpoint) {
      return WindowHeightClass.compact;
    }
    if (height < AppConstants.expandedHeightBreakpoint) {
      return WindowHeightClass.medium;
    }
    return WindowHeightClass.expanded;
  }

  /// `true` when horizontal width falls in M3 Compact (`width < 600`).
  bool get isCompact => windowWidthClass == WindowSizeClass.compact;

  /// `true` when horizontal width falls in M3 Medium (`600 <= width < 840`).
  bool get isMedium => windowWidthClass == WindowSizeClass.medium;

  /// `true` when horizontal width falls in M3 Expanded (`840 <= width < 1200`).
  bool get isExpanded => windowWidthClass == WindowSizeClass.expanded;

  /// `true` when horizontal width falls in M3 Large (`1200 <= width < 1600`).
  bool get isLarge => windowWidthClass == WindowSizeClass.large;

  /// `true` when horizontal width falls in M3 Extra-Large (`width >= 1600`).
  bool get isExtraLarge => windowWidthClass == WindowSizeClass.extraLarge;

  /// `true` on landscape phones or short split-screen windows
  /// (`screenHeight <= AppConstants.shortViewportHeight`).
  bool get isShortViewport => screenHeight <= AppConstants.shortViewportHeight;

  /// `true` when the layout must behave as a single-column Compact screen
  /// (either narrow width `< 600` OR short height `<= 550`).
  bool get isCompactLayout => isCompact || isShortViewport;

  /// `true` when the screen supports multi-column grids (`Medium` or wider
  /// without triggering [isShortViewport]).
  bool get isTabletOrLarger => !isCompactLayout && !isCompact;

  /// `true` when top-level navigation should switch from bottom `NavigationBar`
  /// to a persistent side `NavigationRail` (`!isCompactLayout` and `>= 600dp`).
  bool get usesNavigationRail => isTabletOrLarger;

  /// `true` when the viewport supports master-detail split panes
  /// (`Expanded`, `Large`, or `ExtraLarge` and not [isShortViewport]).
  bool get usesMasterDetail =>
      !isShortViewport && (isExpanded || isLarge || isExtraLarge);
}

/// Reusable formatting and validation helpers on [String].
extension StringExtensions on String {
  /// Returns this string with its first character uppercased, or unchanged if empty.
  String get capitalized {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Converts each whitespace-separated word to title case (e.g. city names).
  String get titleCase {
    final String trimmed = trim();
    if (trimmed.isEmpty) return '';
    return trimmed
        .split(RegExp(r'\s+'))
        .map((word) => word.toLowerCase().capitalized)
        .join(' ');
  }

  /// Trims surrounding whitespace and returns `null` if the result is empty.
  String? get trimmedOrNull {
    final String value = trim();
    return value.isEmpty ? null : value;
  }
}
