import 'dart:ui' show Offset;

/// Entry directions supported by `AppSlideTransition`.
///
/// Centralized in `lib/core/enums/` alongside other application enums so
/// screens and transition builders share a single source of truth.
enum AppSlideDirection {
  /// Slides in from the right edge (`Offset(1, 0)`), standard push direction.
  fromRight,

  /// Slides in from the left edge (`Offset(-1, 0)`).
  fromLeft,

  /// Slides up from the bottom edge (`Offset(0, 1)`), ideal for modal flows.
  fromBottom,

  /// Slides down from the top edge (`Offset(0, -1)`).
  fromTop;

  /// Starting [Offset] passed to `Tween<Offset>` for this direction.
  Offset get beginOffset => switch (this) {
        AppSlideDirection.fromRight => const Offset(1, 0),
        AppSlideDirection.fromLeft => const Offset(-1, 0),
        AppSlideDirection.fromBottom => const Offset(0, 1),
        AppSlideDirection.fromTop => const Offset(0, -1),
      };
}
