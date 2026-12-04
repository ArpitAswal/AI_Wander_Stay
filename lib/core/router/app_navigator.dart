import 'package:wanderstay/core/router/transitions/app_transition.dart';

/// Typed navigation contract for WanderStay.
///
/// Screens and view models navigate via [AppNavigator] (using `AppRouteNames`)
/// instead of calling `context.go` / `context.push` directly, enabling
/// per-call [AppTransition] overrides and easy mocking in tests.
abstract interface class AppNavigator {
  /// Replaces the current route stack with [routeName].
  void go(
    String routeName, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, dynamic> queryParameters = const <String, dynamic>{},
    Object? payload,
    AppTransition? transition,
  });

  /// Pushes [routeName] on top of the current navigation stack.
  Future<T?> push<T extends Object?>(
    String routeName, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, dynamic> queryParameters = const <String, dynamic>{},
    Object? payload,
    AppTransition? transition,
  });

  /// Pushes [routeName] and removes the current top page.
  Future<T?> pushReplacement<T extends Object?>(
    String routeName, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, dynamic> queryParameters = const <String, dynamic>{},
    Object? payload,
    AppTransition? transition,
  });

  /// Replaces the current top page while preserving its page key.
  Future<T?> replace<T extends Object?>(
    String routeName, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, dynamic> queryParameters = const <String, dynamic>{},
    Object? payload,
    AppTransition? transition,
  });

  /// Pops the top page, optionally returning [result] to the caller of [push].
  void pop<T extends Object?>([T? result]);

  /// Whether there is at least one page on the stack to pop.
  bool get canPop;
}
