import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wander_stay/features/auth/data/repositoryImpl/auth_repository_impl.dart';
import 'package:wander_stay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wander_stay/features/home/data/repositoryImpl/home_repository_impl.dart';
import 'package:wander_stay/features/home/domain/repositories/home_repository.dart';
import 'package:wander_stay/core/services/device_location_service.dart';
import 'package:wander_stay/features/user/data/datasources/user_remote_datasource_impl.dart';
import 'package:wander_stay/features/user/data/repositoryImpl/user_repository_impl.dart';

import '../services/storage_service.dart';

/// Aggregates the app-wide dependencies built during bootstrap.
///
/// Keeping this object small and explicit makes `main.dart` a thin startup file
/// while preserving a clear picture of which shared services the app owns.
class AppDependencies {
  final LocalStorageService localStorageService;
  final AuthRepository authRepository;
  final HomeRepository homeRepository;
  final DeviceLocationService deviceLocationService;

  const AppDependencies({
    required this.localStorageService,
    required this.authRepository,
    required this.homeRepository,
    required this.deviceLocationService,
  });
}

/// Factory responsible for building the root dependency graph.
///
/// This is the single place where startup-time services and repositories are
/// assembled, which keeps `main.dart` focused on app initialization concerns.
abstract final class AppDependenciesFactory {
  AppDependenciesFactory._();

  static AppDependencies create({
    required SharedPreferences prefs,
  }) {
    final localStorageService = LocalStorageService(prefs);
    final userRemoteDataSource = UserRemoteDataSourceImpl();
    final userRepository = UserRepositoryImpl(userRemoteDataSource);
    final authRepository = AuthRepositoryImpl(userRepository);
    final dio = Dio();
    final homeRepository = HomeHotelRepository(dio);
    final deviceLocationService = DeviceLocationService();

    return AppDependencies(
      localStorageService: localStorageService,
      authRepository: authRepository,
      homeRepository: homeRepository,
      deviceLocationService: deviceLocationService,
    );
  }
}
