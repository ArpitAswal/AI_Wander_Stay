import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';

import 'core/di/app_dependencies.dart';
import 'core/di/app_scope.dart';
import 'core/extensions/app_strings.dart';
import 'core/localization/app_locale.dart';
import 'core/routing/app_routes/route_config.dart';
import 'core/theme/app_theme.dart';
import 'shared/cubits/localization/localization_cubit.dart';
import 'shared/cubits/localization/localization_state.dart';
import 'shared/cubits/theme/theme_cubit.dart';
import 'shared/cubits/theme/theme_state.dart';
import 'firebase_options.dart';

/// Main entry point for the WanderStay Flutter application.
void main() async {
  // 1. Bind framework widgets and lock native splash screen on screen
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  // Preserve native splash screen until critical dependencies initialize
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  try {
    // 2. Initialize Flutter Localization engine singleton before UI renders.
    // This ensures localized strings are ready for the very first frame.
    await FlutterLocalization.instance.ensureInitialized();

    // 3. Initialize Firebase services with current platform configuration.
    // Required before any Firebase-dependent repository is instantiated.
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // 4. Retrieve SharedPreferences instance asynchronously.
    // We do this BEFORE runApp because we need synchronous access to preferences
    // (like theme and language) to avoid a "flash" of the wrong UI state.
    final prefs = await SharedPreferences.getInstance();

    // 5. Build the root dependency graph in one dedicated place.
    final dependencies = AppDependenciesFactory.create(prefs: prefs);

    // 6. Read preferences synchronously BEFORE the first frame.
    // This allows MyApp to start immediately in the correct theme/language.
    final initialTheme = dependencies.localStorageService.getThemeMode();
    final initialLang = dependencies.localStorageService.getLanguageCode();

    // 7. Hand the composed dependencies to the app scope and keep `main`
    // focused on startup responsibilities only.
    runApp(
      AppScope(
        dependencies: dependencies,
        initialTheme: initialTheme,
        initialLang: initialLang,
        child: const MyApp(),
      ),
    );
  } catch (criticalPlatformInitializationError) {
    // Dismiss native splash screen on failure to render error UI
    FlutterNativeSplash.remove();

    // Launch standalone isolated fail-safe error screen
    runApp(
      MaterialApp(
        supportedLocales: AppLocale.supportedLocales.map((l) => l.locale),
        localizationsDelegates:
            FlutterLocalization.instance.localizationsDelegates,
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Error icon indicator
                      Icon(
                        Icons.error_outline,
                        color: context.colorScheme.error,
                        size: 64,
                      ),
                      const SizedBox(height: 16),
                      // Fallback title for initialization failure
                      Text(
                        context.strings.initializationError,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Fallback detail message for initialization failure
                      Text(
                        '${context.strings.criticalSubsystemError}\n\n-> $criticalPlatformInitializationError',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Root Widget representing the application configuration tree.
class MyApp extends StatelessWidget {
  /// Default constructor for MyApp.
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Configure system status bar overlay properties
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    // Rebuild MaterialApp whenever active localization locale state updates.
    return BlocBuilder<LocalizationCubit, LocalizationState>(
      builder: (context, locState) {
        // Retrieve cubit reference to bind supported locales and delegates.
        final cubit = context.read<LocalizationCubit>();

        // Nest BlocBuilder for ThemeCubit to reactively toggle light/dark theme modes.
        return BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, themeState) {
            return MaterialApp.router(
              debugShowCheckedModeBanner: false,
              locale: locState.currentLocale,
              supportedLocales: AppLocale.supportedLocales.map((l) => l.locale),
              localizationsDelegates: cubit.delegates,
              themeMode: themeState.themeMode,
              theme: AppTheme.getLightTheme(context),
              darkTheme: AppTheme.getDarkTheme(context),
              routerConfig: router,
            );
          },
        );
      },
    );
  }
}
