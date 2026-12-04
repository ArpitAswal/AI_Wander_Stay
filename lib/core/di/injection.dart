import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderstay/core/router/app_navigator.dart';
import 'package:wanderstay/core/router/app_router.dart';
import 'package:wanderstay/core/router/go_router_app_navigator.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';

/// Central service locator setup backed by [GetIt].
///
/// Registers core singletons (storage, messenger key, router, typed navigator)
/// during app bootstrap before `runApp` so `SplashScreen`, route guards, and
/// `WanderStayApp` have immediate synchronous access without race conditions.
abstract final class Injection {
  /// Shared [GetIt] container used across the application.
  static final GetIt getIt = GetIt.instance;

  /// Initializes and registers core application services.
  ///
  /// Safe to call multiple times in tests (skips already-registered types).
  static Future<void> init() async {
    if (!getIt.isRegistered<PreferencesService>()) {
      final PreferencesService preferencesService =
          await PreferencesService.init();
      getIt.registerSingleton<PreferencesService>(preferencesService);
    }

    if (!getIt.isRegistered<GlobalKey<ScaffoldMessengerState>>()) {
      getIt.registerSingleton<GlobalKey<ScaffoldMessengerState>>(
        GlobalKey<ScaffoldMessengerState>(debugLabel: 'rootScaffoldMessenger'),
      );
    }

    if (!getIt.isRegistered<GoRouter>()) {
      getIt.registerSingleton<GoRouter>(
        AppRouter.create(
          preferencesService: getIt<PreferencesService>(),
          scaffoldMessengerKey: getIt<GlobalKey<ScaffoldMessengerState>>(),
        ),
      );
    }

    if (!getIt.isRegistered<AppNavigator>()) {
      getIt.registerLazySingleton<AppNavigator>(
        () => GoRouterAppNavigator(getIt<GoRouter>()),
      );
    }
  }
}
