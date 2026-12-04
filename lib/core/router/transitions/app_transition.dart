import 'package:flutter/animation.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/navigation_enums.dart';

/// Declarative route transition types used with `AppNavigator` and
/// `AppTransitionPageBuilder`.
///
/// Sealed so `AppTransitionPageBuilder` exhaustively handles every transition
/// variant without fallback branches.
sealed class AppTransition {
  /// Creates a transition with optional [duration] and [curve] overrides.
  const AppTransition({
    this.duration = defaultDuration,
    this.curve = Curves.easeOutCubic,
  });

  /// Default transition duration (`300ms` from `AppConstants`).
  static const Duration defaultDuration =
      Duration(milliseconds: AppConstants.defaultTransitionDurationMs);

  /// Fallback transition used when a navigation call does not specify one.
  static const AppTransition defaultPush =
      AppSlideTransition(AppSlideDirection.fromRight);

  /// Forward and reverse animation duration for the route page.
  final Duration duration;

  /// Easing curve applied to the page transition tween.
  final Curve curve;
}

/// Smooth opacity fade transition (ideal for Splash -> Onboarding/Explore).
final class AppFadeTransition extends AppTransition {
  /// Creates a fade transition.
  const AppFadeTransition({super.duration, super.curve});
}

/// Directional slide transition driven by [direction].
final class AppSlideTransition extends AppTransition {
  /// Creates a slide transition entering from [direction].
  const AppSlideTransition(
    this.direction, {
    super.duration,
    super.curve,
  });

  /// Edge from which the incoming page slides into view.
  final AppSlideDirection direction;
}

/// Combined fade + subtle scale-in transition for modal/detail emphasis.
final class AppScaleTransition extends AppTransition {
  /// Creates a scale-and-fade transition starting at [beginScale].
  const AppScaleTransition({
    this.beginScale = AppConstants.defaultScaleBegin,
    super.duration,
    super.curve,
  });

  /// Initial scale factor (`0.0..1.0`) before animating to `1.0`.
  final double beginScale;
}

/// Instant transition with `Duration.zero` (used for shell roots and tab frames).
final class AppNoTransition extends AppTransition {
  /// Creates an immediate transition with zero animation duration.
  const AppNoTransition() : super(duration: Duration.zero);
}
