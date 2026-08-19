import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wander_stay/features/auth/data/repositoryImpl/auth_repository_impl.dart';
import 'package:wander_stay/shared/cubits/localization/localization_cubit.dart';
import 'package:wander_stay/shared/cubits/theme/theme_cubit.dart';
import 'package:wander_stay/shared/cubits/theme/theme_state.dart';

import 'core/extensions/app_strings.dart';
import 'core/localization/app_locale.dart';
import 'shared/cubits/localization/localization_state.dart';
import 'core/routing/app_routes/route_config.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/splash/presentation/bloc/splash_bloc.dart';
import 'features/user/data/datasources/user_remote_datasource_impl.dart';
import 'features/user/data/repositoryImpl/user_repository_impl.dart';
import 'features/user/domain/repositories/user_repository.dart';
import 'firebase_options.dart';

/// Main entry point for the WanderStay Flutter application.
void main() async {
  // 1. Bind framework widgets and lock native splash screen on screen
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  // Preserve native splash screen until critical dependencies initialize
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  try {
    // 2. Initialize Flutter Localization engine singleton
    await FlutterLocalization.instance.ensureInitialized();

    // 3. Initialize Firebase services with current platform configuration
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // 4. Retrieve SharedPreferences instance for local storage hydration
    final prefs = await SharedPreferences.getInstance();

    // 5. Instantiate concrete LocalStorageService dependency
    final localStorageService = LocalStorageService(prefs);

    // 6. Instantiate User Repository dependencies
    final userRemoteDataSource = UserRemoteDataSourceImpl();
    final userRepository = UserRepositoryImpl(userRemoteDataSource);

    // 7. Instantiate concrete AuthRepositoryImpl dependency
    final authRepository = AuthRepositoryImpl(userRepository);

    // Read preferences synchronously BEFORE first frame to avoid flashes[cite: 2]
    final initialTheme = localStorageService.getThemeMode();
    final initialLang = localStorageService.getLanguageCode();

    // 9. Inject dependencies into root MyApp widget tree and launch application
    runApp(
      MyApp(
        localStorageService: localStorageService,
        authRepository: authRepository,
        userRepository: userRepository,
        initialTheme: initialTheme,
        initialLang: initialLang,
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
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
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
  /// Local storage service dependency.
  final LocalStorageService localStorageService;

  /// Authentication repository implementation dependency.
  final AuthRepositoryImpl authRepository;

  /// User repository implementation dependency.
  final UserRepositoryImpl userRepository;

  final ThemeMode initialTheme;
  final String initialLang;

  /// Default constructor for MyApp passing required services.
  const MyApp({
    super.key,
    required this.localStorageService,
    required this.authRepository,
    required this.userRepository,
    required this.initialTheme,
    required this.initialLang,
  });

  @override
  Widget build(BuildContext context) {
    // Configure system status bar overlay properties
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    // Provide dependencies down the widget tree using MultiRepositoryProvider
    return MultiRepositoryProvider(
      providers: [
        // Provide LocalStorageService dependency
        RepositoryProvider<LocalStorageService>.value(
          value: localStorageService,
        ),
        // Provide AuthRepository dependency abstraction
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        // Provide UserRepository dependency abstraction
        RepositoryProvider<UserRepository>.value(value: userRepository),
      ],
      // Provide application level BLoC instances using MultiBlocProvider
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => LocalizationCubit(
              storageService: localStorageService,
              initialLangCode: initialLang,
            ),
          ),
          BlocProvider(
            create: (_) => ThemeCubit(
              storageService: localStorageService,
              initialMode: initialTheme,
            ),
          ),
          // Provide SplashBloc for managing app boot sequence
          BlocProvider<SplashBloc>(
            create: (context) => SplashBloc(
              storageService: localStorageService,
              authRepository: authRepository,
            ),
          ),
        ],
        // Rebuild MaterialApp whenever active localization locale state updates
        child: BlocBuilder<LocalizationCubit, LocalizationState>(
          builder: (context, locState) {
            // Retrieve cubit reference to bind supported locales and delegates
            final cubit = context.read<LocalizationCubit>();
            
            // Nest BlocBuilder for ThemeCubit to reactively toggle light/dark theme modes
            return BlocBuilder<ThemeCubit, ThemeState>(
              builder: (context, themeState) {
                return MaterialApp.router(
                  debugShowCheckedModeBanner: false,
                  locale: locState.currentLocale,
                  supportedLocales: AppLocale.supportedLocales.map((l) => l.locale),
                  localizationsDelegates: cubit.delegates,
                  themeMode: themeState.themeMode, // Set themeMode reactively from ThemeCubit state
                  theme: AppTheme.getLightTheme(context),
                  darkTheme: AppTheme.getDarkTheme(context),
                  routerConfig: router,
                );
              },
            );
          },
        ),
      ),
    );
  }
}
