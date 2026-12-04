import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Debug-only [NavigatorObserver] logging every route transition in WanderStay.
///
/// Attach one instance per navigator (`root` and each `StatefulShellBranch`)
/// with a distinct [scope] label. Tab switches inside an indexed stack are
/// logged explicitly via [logTabSwitch] from `AppShell`.
final class AppNavigationObserver extends NavigatorObserver {
  /// Creates a route observer tagged with [scope].
  AppNavigationObserver({this.scope = 'root'});

  /// Identifies which navigator emitted the log (`root`, `explore`, `saved`, `profile`).
  final String scope;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log('push', route, relation: 'from', other: previousRoute);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log('pop', route, relation: 'back to', other: previousRoute);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _log('replace', newRoute, relation: 'replaced', other: oldRoute);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log('remove', route, relation: 'below', other: previousRoute);

  /// Logs a bottom-navigation or rail tab switch (`StatefulShellRoute`
  /// `indexedStack` does not fire `NavigatorObserver` events on tab change).
  static void logTabSwitch(String tabName) => _emit('tabs', 'tab', tabName);

  void _log(
    String action,
    Route<dynamic>? route, {
    required String relation,
    Route<dynamic>? other,
  }) {
    final String suffix =
        other == null ? '' : '  ($relation: ${_nameOf(other)})';
    _emit(scope, action, '${_nameOf(route)}${_paramsOf(route)}$suffix');
  }

  static String _nameOf(Route<dynamic>? route) {
    final String? name = route?.settings.name;
    return (name != null && name.isNotEmpty) ? name : '<${route.runtimeType}>';
  }

  static String _paramsOf(Route<dynamic>? route) {
    final Object? arguments = route?.settings.arguments;
    return arguments is Map<dynamic, dynamic> && arguments.isNotEmpty
        ? ' $arguments'
        : '';
  }

  static void _emit(String scope, String action, String detail) {
    if (!kDebugMode) return;
    debugPrint('[NAV][$scope] ${action.padRight(7)} $detail');
  }
}
