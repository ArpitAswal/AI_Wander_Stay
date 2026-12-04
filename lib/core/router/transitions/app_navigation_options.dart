import 'package:go_router/go_router.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';

/// Per-navigation metadata carried via `GoRouter`'s `extra` field.
///
/// Packs an optional [transition] override and an optional typed [payload]
/// without polluting URL query parameters.
final class AppNavigationOptions {
  /// Creates navigation options for a single `AppNavigator` call.
  const AppNavigationOptions({this.transition, this.payload});

  /// Transition requested by the caller, or `null` to use the route default.
  final AppTransition? transition;

  /// Arbitrary object passed to the destination screen (read via [payloadOf]).
  final Object? payload;

  /// Returns the [AppNavigationOptions] attached to [state], or `null` for deep
  /// links, redirects, and cold restores where `extra` is absent.
  static AppNavigationOptions? maybeOf(GoRouterState state) {
    final Object? extra = state.extra;
    return extra is AppNavigationOptions ? extra : null;
  }

  /// Extracts a typed payload [T] from [state], returning `null` if absent or
  /// of a different runtime type.
  static T? payloadOf<T extends Object>(GoRouterState state) {
    final Object? payload = maybeOf(state)?.payload;
    return payload is T ? payload : null;
  }
}
