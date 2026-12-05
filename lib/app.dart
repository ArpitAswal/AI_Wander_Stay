import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/theme/app_theme.dart';
import 'package:wanderstay/core/utils/orientation_policy.dart';

/// Root WanderStay application widget wiring Material 3 themes, English/Hindi
/// localization delegates, declarative [GoRouter], and live [OrientationPolicy]
/// updates on display metric changes (e.g., foldables).
class WanderStayApp extends StatefulWidget {
  /// Creates the root [WanderStayApp] widget.
  ///
  /// Optional [router] and [scaffoldMessengerKey] parameters allow widget tests
  /// to inject isolated instances without relying on `get_it`.
  const WanderStayApp({
    this.router,
    this.scaffoldMessengerKey,
    super.key,
  });

  /// Optional router override for testing; defaults to `Injection.getIt<GoRouter>()`.
  final GoRouter? router;

  /// Optional messenger key override for testing; defaults to `Injection.getIt`.
  final GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey;

  @override
  State<WanderStayApp> createState() => _WanderStayAppState();
}

class _WanderStayAppState extends State<WanderStayApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    OrientationPolicy.apply(WidgetsBinding.instance);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'WanderStay',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      localizationsDelegates: AppLocalization.localizationsDelegates,
      supportedLocales: AppLocalization.supportedLocales,
      scaffoldMessengerKey: widget.scaffoldMessengerKey ??
          Injection.getIt<GlobalKey<ScaffoldMessengerState>>(),
      routerConfig: widget.router ?? Injection.getIt<GoRouter>(),
    );
  }
}
