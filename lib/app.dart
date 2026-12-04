import 'package:flutter/material.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_router.dart';
import 'package:wanderstay/core/theme/app_theme.dart';

/// Root WanderStay application widget wiring Material 3 themes, English/Hindi
/// localization delegates, and declarative [AppRouter.router].
class WanderStayApp extends StatelessWidget {
  /// Creates the root [WanderStayApp] widget.
  const WanderStayApp({super.key});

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
      routerConfig: AppRouter.router,
    );
  }
}
