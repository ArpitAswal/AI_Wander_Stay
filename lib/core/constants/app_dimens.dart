import 'package:flutter/cupertino.dart';

/// Centralized dimensions and layout sizing constants for WanderStay.
///
/// Consolidating dimensions here prevents hardcoding values inside screens
/// and ensures consistent margins, padding, and component sizes across the app,
/// fully complying with the behavioral rules in agents.md.
class AppDimens {
  /// Private constructor to prevent instantiation.
  AppDimens._();

  // ── Padding & Margins ──────────────────────────────────────────────────────

  /// Small padding element (8.0) used for tight items.
  static const double paddingSmall = 8.0;

  /// Standard screen padding element (16.0) used for margins and containers.
  static const double paddingMedium = 16.0;

  /// Large padding element (24.0) used for CTA sections.
  static const double paddingLarge = 24.0;

  /// Extra large padding element (32.0) used for empty states.
  static const double paddingExtraLarge = 32.0;

  /// Extra large spacing (32.0) between page sections.
  static const double spacingExtraLarge = 32.0;

  /// Medium spacing (24.0) between items.
  static const double spacingMedium = 24.0;

  /// Small spacing (8.0) between text layers.
  static const double spacingSmall = 8.0;

  /// Header spacing (16.0) between sections.
  static const double spacingHeader = 16.0;

  // ── Component Sizing ───────────────────────────────────────────────────────

  /// Radius size (50.0) for standard profile circle avatars.
  static const double avatarRadius = 50.0;

  /// Height size (48.0) for visual divider separators.
  static const double dividerHeight = 48.0;

  /// Large icon size (48.0) used in banners.
  static const double iconSizeLarge = 48.0;

  /// Extra large icon size (64.0) used in empty states.
  static const double iconSizeXLarge = 64.0;

  /// Large placeholder icon size (80.0) used in coming soon screen stubs.
  static const double iconSizePlaceholder = 80.0;

  /// Avatar placeholder icon size (50.0).
  static const double iconSizeAvatar = 50.0;

  /// Standard Container padding (16, 12).
  static const EdgeInsetsGeometry containerPadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 12,
  );

  /// Standard TextField content padding
  static const EdgeInsets fieldPadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 12,
  );
}
