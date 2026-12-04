import 'package:get_it/get_it.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';

/// Central service locator setup backed by [GetIt].
///
/// Registers core singletons (storage, networking, repositories) during app
/// bootstrap before `runApp` so router guards and screens can resolve
/// dependencies synchronously.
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
  }
}
