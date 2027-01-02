import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderstay/core/network/dio_client.dart';
import 'package:wanderstay/core/router/app_navigator.dart';
import 'package:wanderstay/core/router/app_router.dart';
import 'package:wanderstay/core/router/deep_link_coordinator.dart';
import 'package:wanderstay/core/router/go_router_app_navigator.dart';
import 'package:wanderstay/core/services/biometric_auth_service.dart';
import 'package:wanderstay/core/services/location_service.dart';
import 'package:wanderstay/core/services/share_service.dart';
import 'package:wanderstay/core/settings/app_settings_cubit.dart';
import 'package:wanderstay/core/storage/biometric_credential_store.dart';
import 'package:wanderstay/core/storage/json_cache_service.dart';
import 'package:wanderstay/core/storage/local_database_service.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/core/storage/secure_storage_service.dart';
import 'package:wanderstay/features/auth/data/datasources/firestore_user_dao.dart';
import 'package:wanderstay/features/auth/data/datasources/google_sign_in_client.dart';
import 'package:wanderstay/features/auth/data/repositories/firebase_auth_repository_impl.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/email_verification_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/forgot_password_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_in_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_up_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_cubit.dart';
import 'package:wanderstay/features/booking/data/datasources/firestore_booking_dao.dart';
import 'package:wanderstay/features/booking/data/datasources/local_pending_booking_dao.dart';
import 'package:wanderstay/features/booking/data/datasources/payment_backend_datasource.dart';
import 'package:wanderstay/features/booking/data/repositories/booking_repository_impl.dart';
import 'package:wanderstay/features/booking/data/services/razorpay_payment_service_impl.dart';
import 'package:wanderstay/features/booking/data/services/upi_app_detector_service.dart';
import 'package:wanderstay/features/booking/domain/repositories/booking_repository.dart';
import 'package:wanderstay/features/booking/domain/services/payment_service.dart';
import 'package:wanderstay/features/booking/presentation/viewmodels/trips_cubit.dart';
import 'package:wanderstay/features/cart/data/datasources/firestore_cart_dao.dart';
import 'package:wanderstay/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:wanderstay/features/cart/domain/repositories/cart_repository.dart';
import 'package:wanderstay/features/cart/presentation/viewmodels/cart_cubit.dart';
import 'package:wanderstay/features/checkin_profile/data/datasources/firestore_checkin_profile_dao.dart';
import 'package:wanderstay/features/checkin_profile/data/datasources/local_checkin_profile_dao.dart';
import 'package:wanderstay/features/checkin_profile/data/repositories/checkin_profile_repository_impl.dart';
import 'package:wanderstay/features/checkin_profile/domain/repositories/checkin_profile_repository.dart';
import 'package:wanderstay/features/checkin_profile/presentation/viewmodels/checkin_profile_cubit.dart';
import 'package:wanderstay/features/explore/data/datasources/booking_remote_datasource.dart';
import 'package:wanderstay/features/explore/data/datasources/explore_cache_datasource.dart';
import 'package:wanderstay/features/explore/data/repositories/explore_repository_impl.dart';
import 'package:wanderstay/features/explore/domain/repositories/explore_repository.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_bloc.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_search_bloc.dart';
import 'package:wanderstay/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:wanderstay/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:wanderstay/features/onboarding/presentation/viewmodels/onboarding_cubit.dart';
import 'package:wanderstay/features/profile/data/datasources/local_user_dao.dart';
import 'package:wanderstay/features/profile/data/repositories/user_profile_repository_impl.dart';
import 'package:wanderstay/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:wanderstay/features/profile/presentation/viewmodels/user_profile_cubit.dart';
import 'package:wanderstay/features/saved/data/datasources/firestore_saved_stays_dao.dart';
import 'package:wanderstay/features/saved/data/datasources/local_saved_stays_dao.dart';
import 'package:wanderstay/features/saved/data/repositories/saved_stays_repository_impl.dart';
import 'package:wanderstay/features/saved/domain/repositories/saved_stays_repository.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';
import 'package:wanderstay/features/stay_detail/data/repositories/stay_detail_repository_impl.dart';
import 'package:wanderstay/features/stay_detail/domain/repositories/stay_detail_repository.dart';
import 'package:wanderstay/features/stay_detail/presentation/bloc/stay_detail_bloc.dart';

/// Central service locator setup backed by [GetIt].
///
/// Registers core singletons (storage, messenger key, auth session, router,
/// typed navigator) and feature factories during app bootstrap before `runApp`.
abstract final class Injection {
  /// Shared [GetIt] container used across the application.
  static final GetIt getIt = GetIt.instance;

  /// Initializes and registers core application services and feature graphs.
  ///
  /// Optional [authRepository] and [userProfileRepository] allow widget tests to
  /// inject mocks without requiring native Firebase initialization.
  static Future<void> init({
    AuthRepository? authRepository,
    UserProfileRepository? userProfileRepository,
    ExploreRepository? exploreRepository,
    StayDetailRepository? stayDetailRepository,
    SavedStaysRepository? savedStaysRepository,
    LocationService? locationService,
    ShareService? shareService,
  }) async {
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

    if (!getIt.isRegistered<BiometricAuthService>()) {
      getIt.registerLazySingleton<BiometricAuthService>(
        NativeBiometricAuthService.new,
      );
    }

    if (!getIt.isRegistered<BiometricCredentialStore>()) {
      getIt.registerLazySingleton<BiometricCredentialStore>(
        () => BiometricCredentialStore(getIt<SecureStorageService>()),
      );
    }

    if (!getIt.isRegistered<LocalDatabaseService>()) {
      getIt.registerLazySingleton<LocalDatabaseService>(
        LocalDatabaseService.new,
      );
    }

    if (!getIt.isRegistered<AppSettingsCubit>()) {
      getIt.registerSingleton<AppSettingsCubit>(
        AppSettingsCubit(getIt<PreferencesService>()),
      );
    }

    _registerAuth(
      authRepository: authRepository,
      userProfileRepository: userProfileRepository,
    );
    if (authRepository == null || userProfileRepository != null) {
      _registerProfile();
    }

    _registerExploreAndSaved(
      authRepository: authRepository,
      exploreRepository: exploreRepository,
      stayDetailRepository: stayDetailRepository,
      savedStaysRepository: savedStaysRepository,
      locationService: locationService,
    );

    if (!getIt.isRegistered<ShareService>()) {
      getIt.registerLazySingleton<ShareService>(
        () => shareService ?? SharePlusServiceImpl(),
      );
    }

    if (!getIt.isRegistered<DeepLinkCoordinator>()) {
      getIt.registerSingleton<DeepLinkCoordinator>(DeepLinkCoordinator());
    }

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
          deepLinkCoordinator: getIt<DeepLinkCoordinator>(),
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
    UserProfileRepository? userProfileRepository,
  }) {
    if (!getIt.isRegistered<FirestoreUserDao>()) {
      getIt.registerFactory<FirestoreUserDao>(
        () => userDao ?? FirestoreUserDao(FirebaseFirestore.instance),
      );
    }

    if (!getIt.isRegistered<LocalUserDao>()) {
      getIt.registerLazySingleton<LocalUserDao>(
        () => LocalUserDao(getIt<LocalDatabaseService>()),
      );
    }

    if (!getIt.isRegistered<UserProfileRepository>()) {
      getIt.registerLazySingleton<UserProfileRepository>(
        () =>
            userProfileRepository ??
            UserProfileRepositoryImpl(
              firestoreUserDao: getIt<FirestoreUserDao>(),
              localUserDao: getIt<LocalUserDao>(),
            ),
      );
    }

    if (!getIt.isRegistered<GoogleSignInClient>()) {
      const String googleWebClientId =
          String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
      getIt.registerLazySingleton<GoogleSignInClient>(
        () => GoogleSignInClientImpl(serverClientId: googleWebClientId),
      );
    }

    if (!getIt.isRegistered<AuthRepository>()) {
      getIt.registerLazySingleton<AuthRepository>(
        () =>
            authRepository ??
            FirebaseAuthRepositoryImpl(
              FirebaseAuth.instance,
              userDao: getIt<FirestoreUserDao>(),
              userProfileRepository: getIt<UserProfileRepository>(),
              googleSignInClient: getIt<GoogleSignInClient>(),
            ),
      );
    }

    if (!getIt.isRegistered<SessionCubit>()) {
      final bool hasProfileRepo =
          authRepository == null || userProfileRepository != null;
      getIt.registerSingleton<SessionCubit>(
        SessionCubit(
          getIt<AuthRepository>(),
          getIt<PreferencesService>(),
          secureStorageService: getIt<SecureStorageService>(),
          biometricCredentialStore: getIt<BiometricCredentialStore>(),
          onSignOutCleanup: () async {
            Future<void> runSafe(
              String label,
              Future<void> Function() step,
            ) async {
              try {
                await step().timeout(const Duration(seconds: 2));
              } catch (err) {
                if (kDebugMode) {
                  debugPrint(
                    '[SessionCubit] Sign-out cleanup ($label) warning: $err',
                  );
                }
              }
            }

            final List<Future<void>> tasks = <Future<void>>[
              if (getIt.isRegistered<SavedStaysCubit>())
                runSafe('saved', getIt<SavedStaysCubit>().handleSignOut),
              if (getIt.isRegistered<CartCubit>())
                runSafe('cart', getIt<CartCubit>().handleSignOut),
              if (getIt.isRegistered<CheckinProfileCubit>())
                runSafe(
                  'checkin_profile',
                  getIt<CheckinProfileCubit>().handleSignOut,
                ),
              if (getIt.isRegistered<TripsCubit>())
                runSafe('trips', getIt<TripsCubit>().handleSignOut),
              if (hasProfileRepo)
                runSafe(
                  'user_profile',
                  getIt<UserProfileRepository>().clearLocalProfile,
                ),
            ];
            await Future.wait<void>(tasks);
          },
          onAccountDeleteCleanup: (String uid) async {
            Future<void> runSafe(
              String label,
              Future<void> Function() step,
            ) async {
              try {
                await step().timeout(const Duration(seconds: 4));
              } catch (err) {
                if (kDebugMode) {
                  debugPrint(
                    '[SessionCubit] Account-delete cleanup ($label) warning: $err',
                  );
                }
              }
            }

            // Delete user-owned Firestore & local records (wishlist, cart,
            // Booking Profiles) before FirebaseAuth deletes the user.
            // Confirmed `bookings` in Firestore are intentionally retained
            // (must be anonymised server-side for tax/dispute compliance).
            final List<Future<void>> tasks = <Future<void>>[
              if (getIt.isRegistered<SavedStaysCubit>())
                runSafe(
                  'saved',
                  getIt<SavedStaysCubit>().deleteAllForAccountDeletion,
                ),
              if (getIt.isRegistered<CartCubit>())
                runSafe('cart', getIt<CartCubit>().clearCart),
              if (getIt.isRegistered<CheckinProfileCubit>())
                runSafe(
                  'checkin_profile',
                  getIt<CheckinProfileCubit>()
                      .deleteAllProfilesForAccountDeletion,
                ),
              if (getIt.isRegistered<TripsCubit>())
                runSafe('trips', getIt<TripsCubit>().handleSignOut),
            ];
            await Future.wait<void>(tasks);
          },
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
          biometricAuthService: getIt<BiometricAuthService>(),
          biometricCredentialStore: getIt<BiometricCredentialStore>(),
        ),
      );
    }

    if (!getIt.isRegistered<SignUpCubit>()) {
      getIt.registerFactory<SignUpCubit>(
        () => SignUpCubit(
          getIt<AuthRepository>(),
          getIt<SessionCubit>(),
          biometricCredentialStore: getIt<BiometricCredentialStore>(),
        ),
      );
    }

    if (!getIt.isRegistered<SocialAuthCubit>()) {
      getIt.registerFactory<SocialAuthCubit>(
        () => SocialAuthCubit(
          getIt<AuthRepository>(),
          getIt<SessionCubit>(),
          biometricCredentialStore: getIt<BiometricCredentialStore>(),
        ),
      );
    }
  }

  static void _registerProfile() {
    if (!getIt.isRegistered<UserProfileCubit>()) {
      getIt.registerSingleton<UserProfileCubit>(
        UserProfileCubit(
          getIt<UserProfileRepository>(),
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

  /// Registers Explore & Saved-stays dependencies following project constraints:
  /// - Network (`DioClient`), JSON file cache (`JsonCacheService`), OS location
  ///   (`LocationService`), DAOs, and app-wide `SavedStaysCubit` live at app scope.
  /// - Repositories (`ExploreRepository`, `SavedStaysRepository`) and `ExploreBloc`
  ///   are non-singleton factories (`registerFactory`).
  static void _registerExploreAndSaved({
    AuthRepository? authRepository,
    ExploreRepository? exploreRepository,
    StayDetailRepository? stayDetailRepository,
    SavedStaysRepository? savedStaysRepository,
    LocationService? locationService,
  }) {
    if (!getIt.isRegistered<DioClient>()) {
      getIt.registerLazySingleton<DioClient>(DioClient.new);
    }

    if (!getIt.isRegistered<JsonCacheService>()) {
      getIt.registerLazySingleton<JsonCacheService>(JsonCacheService.new);
    }

    if (!getIt.isRegistered<LocationService>()) {
      getIt.registerLazySingleton<LocationService>(
        () => locationService ?? GeolocatorLocationService(),
      );
    }

    if (!getIt.isRegistered<BookingRemoteDataSource>()) {
      getIt.registerLazySingleton<BookingRemoteDataSource>(
        () => BookingRemoteDataSource(getIt<DioClient>()),
      );
    }

    if (!getIt.isRegistered<ExploreCacheDataSource>()) {
      getIt.registerLazySingleton<ExploreCacheDataSource>(
        () => ExploreCacheDataSource(getIt<JsonCacheService>()),
      );
    }

    if (!getIt.isRegistered<ExploreRepository>()) {
      getIt.registerFactory<ExploreRepository>(
        () =>
            exploreRepository ??
            ExploreRepositoryImpl(
              remoteDataSource: getIt<BookingRemoteDataSource>(),
              cacheDataSource: getIt<ExploreCacheDataSource>(),
            ),
      );
    }

    if (!getIt.isRegistered<ExploreBloc>()) {
      getIt.registerFactory<ExploreBloc>(
        () => ExploreBloc(
          exploreRepository: getIt<ExploreRepository>(),
          locationService: getIt<LocationService>(),
        ),
      );
    }

    if (!getIt.isRegistered<ExploreSearchBloc>()) {
      getIt.registerFactory<ExploreSearchBloc>(
        () => ExploreSearchBloc(
          exploreRepository: getIt<ExploreRepository>(),
          locationService: getIt<LocationService>(),
          preferencesService: getIt<PreferencesService>(),
        ),
      );
    }

    if (!getIt.isRegistered<StayDetailRepository>()) {
      getIt.registerFactory<StayDetailRepository>(
        () =>
            stayDetailRepository ??
            StayDetailRepositoryImpl(
              remoteDataSource: getIt<BookingRemoteDataSource>(),
              cacheDataSource: getIt<ExploreCacheDataSource>(),
            ),
      );
    }

    if (!getIt.isRegistered<StayDetailBloc>()) {
      getIt.registerFactory<StayDetailBloc>(
        () => StayDetailBloc(
          stayDetailRepository: getIt<StayDetailRepository>(),
        ),
      );
    }

    if (!getIt.isRegistered<LocalSavedStaysDao>()) {
      getIt.registerLazySingleton<LocalSavedStaysDao>(
        () => LocalSavedStaysDao(getIt<LocalDatabaseService>()),
      );
    }

    if (authRepository == null &&
        !getIt.isRegistered<FirestoreSavedStaysDao>()) {
      getIt.registerLazySingleton<FirestoreSavedStaysDao>(
        () => FirestoreSavedStaysDao(FirebaseFirestore.instance),
      );
    }

    if (!getIt.isRegistered<SavedStaysRepository>()) {
      getIt.registerFactory<SavedStaysRepository>(
        () =>
            savedStaysRepository ??
            SavedStaysRepositoryImpl(
              getIt<LocalSavedStaysDao>(),
              remoteDao: getIt.isRegistered<FirestoreSavedStaysDao>()
                  ? getIt<FirestoreSavedStaysDao>()
                  : null,
            ),
      );
    }

    if ((authRepository == null || savedStaysRepository != null) &&
        !getIt.isRegistered<SavedStaysCubit>()) {
      getIt.registerSingleton<SavedStaysCubit>(
        SavedStaysCubit(
          getIt<SavedStaysRepository>(),
          sessionCubit:
              getIt.isRegistered<SessionCubit>() ? getIt<SessionCubit>() : null,
        ),
      );
    }

    if (authRepository == null && !getIt.isRegistered<FirestoreCartDao>()) {
      getIt.registerLazySingleton<FirestoreCartDao>(
        () => FirestoreCartDao(FirebaseFirestore.instance),
      );
    }

    if (!getIt.isRegistered<CartRepository>()) {
      getIt.registerFactory<CartRepository>(
        () => CartRepositoryImpl(
          remoteDao: getIt.isRegistered<FirestoreCartDao>()
              ? getIt<FirestoreCartDao>()
              : null,
        ),
      );
    }

    if (authRepository == null && !getIt.isRegistered<CartCubit>()) {
      getIt.registerSingleton<CartCubit>(
        CartCubit(
          getIt<CartRepository>(),
          sessionCubit:
              getIt.isRegistered<SessionCubit>() ? getIt<SessionCubit>() : null,
        ),
      );
    }

    if (!getIt.isRegistered<LocalCheckinProfileDao>()) {
      getIt.registerLazySingleton<LocalCheckinProfileDao>(
        () => LocalCheckinProfileDao(getIt<LocalDatabaseService>()),
      );
    }

    if (authRepository == null &&
        !getIt.isRegistered<FirestoreCheckinProfileDao>()) {
      getIt.registerLazySingleton<FirestoreCheckinProfileDao>(
        () => FirestoreCheckinProfileDao(FirebaseFirestore.instance),
      );
    }

    if (!getIt.isRegistered<CheckinProfileRepository>()) {
      getIt.registerFactory<CheckinProfileRepository>(
        () => CheckinProfileRepositoryImpl(
          localDao: getIt<LocalCheckinProfileDao>(),
          secureStorage: getIt<SecureStorageService>(),
          remoteDao: getIt.isRegistered<FirestoreCheckinProfileDao>()
              ? getIt<FirestoreCheckinProfileDao>()
              : null,
        ),
      );
    }

    if (authRepository == null && !getIt.isRegistered<CheckinProfileCubit>()) {
      getIt.registerSingleton<CheckinProfileCubit>(
        CheckinProfileCubit(
          getIt<CheckinProfileRepository>(),
          sessionCubit:
              getIt.isRegistered<SessionCubit>() ? getIt<SessionCubit>() : null,
        ),
      );
    }

    if (!getIt.isRegistered<UpiAppDetectorService>()) {
      getIt.registerLazySingleton<UpiAppDetectorService>(
        UpiAppDetectorService.new,
      );
    }

    if (!getIt.isRegistered<PaymentBackendDataSource>()) {
      getIt.registerLazySingleton<PaymentBackendDataSource>(
        PaymentBackendDataSource.new,
      );
    }

    if (!getIt.isRegistered<PaymentService>()) {
      getIt.registerLazySingleton<PaymentService>(
        () => RazorpayPaymentServiceImpl(
          backendDataSource: getIt<PaymentBackendDataSource>(),
        ),
      );
    }

    if (!getIt.isRegistered<LocalPendingBookingDao>()) {
      getIt.registerLazySingleton<LocalPendingBookingDao>(
        () => LocalPendingBookingDao(getIt<LocalDatabaseService>()),
      );
    }

    if (authRepository == null && !getIt.isRegistered<FirestoreBookingDao>()) {
      getIt.registerLazySingleton<FirestoreBookingDao>(
        () => FirestoreBookingDao(FirebaseFirestore.instance),
      );
    }

    if (!getIt.isRegistered<BookingRepository>()) {
      getIt.registerFactory<BookingRepository>(
        () => BookingRepositoryImpl(
          localPendingDao: getIt<LocalPendingBookingDao>(),
          remoteDao: getIt.isRegistered<FirestoreBookingDao>()
              ? getIt<FirestoreBookingDao>()
              : null,
        ),
      );
    }

    if (authRepository == null && !getIt.isRegistered<TripsCubit>()) {
      getIt.registerSingleton<TripsCubit>(
        TripsCubit(
          getIt<BookingRepository>(),
          sessionCubit:
              getIt.isRegistered<SessionCubit>() ? getIt<SessionCubit>() : null,
        ),
      );
    }
  }
}
