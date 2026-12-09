import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderstay/core/router/app_navigator.dart';
import 'package:wanderstay/core/router/app_router.dart';
import 'package:wanderstay/core/router/go_router_app_navigator.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/core/storage/secure_storage_service.dart';
import 'package:wanderstay/features/auth/data/datasources/firestore_user_dao.dart';
import 'package:wanderstay/features/auth/data/repositories/firebase_auth_repository_impl.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/email_verification_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/forgot_password_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_in_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_up_cubit.dart';
import 'package:wanderstay/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:wanderstay/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:wanderstay/features/onboarding/presentation/viewmodels/onboarding_cubit.dart';

/// Central service locator setup backed by [GetIt].
///
/// Registers core singletons (storage, messenger key, auth session, router,
/// typed navigator) and feature factories during app bootstrap before `runApp`.
abstract final class Injection {
  /// Shared [GetIt] container used across the application.
  static final GetIt getIt = GetIt.instance;

  /// Initializes and registers core application services and feature graphs.
  ///
  /// Optional [authRepository] allows widget tests to inject a mock without
  /// requiring native Firebase initialization.
  static Future<void> init({AuthRepository? authRepository}) async {
    if (!getIt.isRegistered<PreferencesService>()) {
      final PreferencesService preferencesService =
          await PreferencesService.init();
      getIt.registerSingleton<PreferencesService>(preferencesService);
    }

    if (!getIt.isRegistered<SecureStorageService>()) {
      getIt.registerLazySingleton<SecureStorageService>(
        SecureStorageService.new,
      );
    }

    _registerAuth(authRepository: authRepository);

    if (!getIt.isRegistered<GlobalKey<NavigatorState>>()) {
      getIt.registerSingleton<GlobalKey<NavigatorState>>(
        GlobalKey<NavigatorState>(debugLabel: 'rootNavigator'),
      );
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
          sessionCubit: getIt<SessionCubit>(),
          navigatorKey: getIt<GlobalKey<NavigatorState>>(),
          scaffoldMessengerKey: getIt<GlobalKey<ScaffoldMessengerState>>(),
        ),
      );
    }

    if (!getIt.isRegistered<AppNavigator>()) {
      getIt.registerLazySingleton<AppNavigator>(
        () => GoRouterAppNavigator(getIt<GoRouter>()),
      );
    }

    _registerOnboarding();
  }

  static void _registerAuth({
    AuthRepository? authRepository,
    FirestoreUserDao? userDao,
  }) {
    if (!getIt.isRegistered<FirestoreUserDao>()) {
      getIt.registerFactory<FirestoreUserDao>(
        () => userDao ?? FirestoreUserDao(FirebaseFirestore.instance),
      );
    }

    if (!getIt.isRegistered<AuthRepository>()) {
      getIt.registerLazySingleton<AuthRepository>(
        () =>
            authRepository ??
            FirebaseAuthRepositoryImpl(
              FirebaseAuth.instance,
              userDao: getIt<FirestoreUserDao>(),
            ),
      );
    }

    if (!getIt.isRegistered<SessionCubit>()) {
      getIt.registerSingleton<SessionCubit>(
        SessionCubit(
          getIt<AuthRepository>(),
          getIt<PreferencesService>(),
          secureStorageService: getIt<SecureStorageService>(),
        ),
      );
    }

    if (!getIt.isRegistered<EmailVerificationCubit>()) {
      getIt.registerFactory<EmailVerificationCubit>(
        () => EmailVerificationCubit(
          getIt<AuthRepository>(),
          getIt<SessionCubit>(),
        ),
      );
    }

    if (!getIt.isRegistered<ForgotPasswordCubit>()) {
      getIt.registerFactory<ForgotPasswordCubit>(
        () => ForgotPasswordCubit(getIt<AuthRepository>()),
      );
    }

    if (!getIt.isRegistered<SignInCubit>()) {
      getIt.registerFactory<SignInCubit>(
        () => SignInCubit(
          getIt<AuthRepository>(),
          getIt<SessionCubit>(),
          preferencesService: getIt<PreferencesService>(),
          secureStorageService: getIt<SecureStorageService>(),
        ),
      );
    }

    if (!getIt.isRegistered<SignUpCubit>()) {
      getIt.registerFactory<SignUpCubit>(
        () => SignUpCubit(
          getIt<AuthRepository>(),
          getIt<SessionCubit>(),
        ),
      );
    }
  }

  static void _registerOnboarding() {
    if (!getIt.isRegistered<OnboardingRepository>()) {
      getIt.registerFactory<OnboardingRepository>(
        () => OnboardingRepositoryImpl(getIt<PreferencesService>()),
      );
    }

    if (!getIt.isRegistered<OnboardingCubit>()) {
      getIt.registerFactory<OnboardingCubit>(
        () => OnboardingCubit(getIt<OnboardingRepository>()),
      );
    }
  }
}
