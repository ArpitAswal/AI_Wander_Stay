import 'package:go_router/go_router.dart';
import 'package:wanderstay/core/router/app_navigator.dart';
import 'package:wanderstay/core/router/transitions/app_navigation_options.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';

/// [AppNavigator] implementation backed by a [GoRouter] instance.
///
/// Requires no `BuildContext`, allowing both UI widgets (via
/// `context.appNavigator`) and view models/BLoCs to trigger typed navigation.
final class GoRouterAppNavigator implements AppNavigator {
  /// Creates a navigator backed by [_router].
  const GoRouterAppNavigator(this._router);

  final GoRouter _router;

  /// Packs [payload] and [transition] into `extra` only when needed.
  Object? _extra(Object? payload, AppTransition? transition) =>
      (payload == null && transition == null)
          ? null
          : AppNavigationOptions(transition: transition, payload: payload);

  @override
  void go(
    String routeName, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, dynamic> queryParameters = const <String, dynamic>{},
    Object? payload,
    AppTransition? transition,
  }) =>
      _router.goNamed(
        routeName,
        pathParameters: pathParameters,
        queryParameters: queryParameters,
        extra: _extra(payload, transition),
      );

  @override
  Future<T?> push<T extends Object?>(
    String routeName, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, dynamic> queryParameters = const <String, dynamic>{},
    Object? payload,
    AppTransition? transition,
  }) =>
      _router.pushNamed<T>(
        routeName,
        pathParameters: pathParameters,
        queryParameters: queryParameters,
        extra: _extra(payload, transition),
      );

  @override
  Future<T?> pushReplacement<T extends Object?>(
    String routeName, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, dynamic> queryParameters = const <String, dynamic>{},
    Object? payload,
    AppTransition? transition,
  }) =>
      _router.pushReplacementNamed<T>(
        routeName,
        pathParameters: pathParameters,
        queryParameters: queryParameters,
        extra: _extra(payload, transition),
      );

  @override
  Future<T?> replace<T extends Object?>(
    String routeName, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, dynamic> queryParameters = const <String, dynamic>{},
    Object? payload,
    AppTransition? transition,
  }) =>
      _router.replaceNamed<T>(
        routeName,
        pathParameters: pathParameters,
        queryParameters: queryParameters,
        extra: _extra(payload, transition),
      );

  @override
  void pop<T extends Object?>([T? result]) => _router.pop<T>(result);

  @override
  bool get canPop => _router.canPop();
}
