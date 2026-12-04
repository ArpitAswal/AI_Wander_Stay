import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderstay/core/router/transitions/app_navigation_options.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';

/// Builds [CustomTransitionPage] instances honoring per-call [AppTransition]
/// overrides supplied via [AppNavigationOptions], falling back to
/// [defaultTransition].
abstract final class AppTransitionPageBuilder {
  /// Wraps [child] in a [CustomTransitionPage] configured from [state].
  ///
  /// [name] acts as a fallback when `state.name` is `null` (such as a
  /// `StatefulShellRoute`) so `AppNavigationObserver` always logs a readable name.
  static CustomTransitionPage<T> build<T>({
    required GoRouterState state,
    required Widget child,
    String? name,
    AppTransition defaultTransition = AppTransition.defaultPush,
  }) {
    final AppTransition transition =
        AppNavigationOptions.maybeOf(state)?.transition ?? defaultTransition;

    return CustomTransitionPage<T>(
      key: state.pageKey,
      name: state.name ?? name,
      arguments: <String, String>{
        ...state.pathParameters,
        ...state.uri.queryParameters,
      },
      restorationId: state.pageKey.value,
      transitionDuration: transition.duration,
      reverseTransitionDuration: transition.duration,
      child: child,
      transitionsBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
        Widget child,
      ) =>
          _buildTransition(transition, animation, child),
    );
  }

  static Widget _buildTransition(
    AppTransition transition,
    Animation<double> animation,
    Widget child,
  ) {
    final CurveTween curve = CurveTween(curve: transition.curve);

    return switch (transition) {
      AppFadeTransition() => FadeTransition(
          opacity: animation.drive(curve),
          child: child,
        ),
      AppSlideTransition(:final direction) => SlideTransition(
          position: animation.drive(
            Tween<Offset>(begin: direction.beginOffset, end: Offset.zero)
                .chain(curve),
          ),
          child: child,
        ),
      AppScaleTransition(:final beginScale) => FadeTransition(
          opacity: animation.drive(curve),
          child: ScaleTransition(
            scale: animation.drive(
              Tween<double>(begin: beginScale, end: 1).chain(curve),
            ),
            child: child,
          ),
        ),
      AppNoTransition() => child,
    };
  }
}
