import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wander_stay/features/home/domain/repositories/hotel_search_repository.dart';

import '../../features/auth/domain/repositories/auth_repository.dart';
import 'package:wander_stay/features/home/domain/repositories/hotel_destination_repository.dart';
import 'package:wander_stay/core/services/device_location_service.dart';
import '../../features/splash/presentation/bloc/splash_bloc.dart';
import '../../shared/cubits/localization/localization_cubit.dart';
import '../../shared/cubits/theme/theme_cubit.dart';
import '../services/storage_service.dart';
import 'app_dependencies.dart';

/// Wraps the app with the root repository and bloc providers.
///
/// This keeps the widget tree clean and makes the bootstrap wiring reusable in
/// tests and future entry points.
class AppScope extends StatelessWidget {
  final AppDependencies dependencies;
  final ThemeMode initialTheme;
  final String initialLang;
  final Widget child;

  const AppScope({
    super.key,
    required this.dependencies,
    required this.initialTheme,
    required this.initialLang,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<LocalStorageService>.value(
          value: dependencies.localStorageService,
        ),
        RepositoryProvider<AuthRepository>.value(
          value: dependencies.authRepository,
        ),
        RepositoryProvider<HomeHotelDestinationRepository>.value(
          value: dependencies.homeRepository,
        ),
        RepositoryProvider<DeviceLocationService>.value(
          value: dependencies.deviceLocationService,
        ),
        RepositoryProvider<HotelSearchRepository>.value(
          value: dependencies.hotelSearchRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => LocalizationCubit(
              storageService: dependencies.localStorageService,
              initialLangCode: initialLang,
            ),
          ),
          BlocProvider(
            create: (_) => ThemeCubit(
              storageService: dependencies.localStorageService,
              initialMode: initialTheme,
            ),
          ),
          BlocProvider<SplashBloc>(
            create: (_) => SplashBloc(
              storageService: dependencies.localStorageService,
              authRepository: dependencies.authRepository,
            ),
          ),
        ],
        child: child,
      ),
    );
  }
}
