import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wander_stay/features/splash/presentation/bloc/splash_event.dart';
import 'package:wander_stay/features/splash/presentation/bloc/splash_state.dart';

import '../../../../core/services/storage_service.dart';
import '../../../auth/domain/repositories/auth_repository.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  final LocalStorageService _storageService;
  final AuthRepository _authRepository;

  SplashBloc({
    required LocalStorageService storageService,
    required AuthRepository authRepository,
  }) : _storageService = storageService,
       _authRepository = authRepository,
       super(SplashInitial()) {
    on<SplashInitiated>(_onSplashInitiated);
  }

  Future<void> _onSplashInitiated(
    SplashInitiated event,
    Emitter<SplashState> emit,
  ) async {
    emit(SplashLoading());

    try {
      // 1. Handle iOS/Android Reinstall Quirk
      if (_storageService.isFirstRun) {
        try {
          await _authRepository.forceSignOut();
          await _storageService.setFirstRunCompleted();
        } catch (storageError) {
          // Non-blocking log: If this fails, log to Crashlytics but try to continue
          // to prevent trapping the user because of a locked Keychain enclave.
          debugPrint('Non-blocking init warning: $storageError');
          // Fall back to a safe default. Forcing the user to login allows the app
          // to attempt a fresh recreation of local auth tokens.
          emit(SplashUnauthenticated());
        }
      }

      // 2. Check Onboarding Status
      if (!_storageService.hasSeenOnboarding) {
        emit(SplashNeedsOnboarding());
        return;
      }

      // 3. Validate Firebase Session
      final isSessionValid = await _authRepository.verifySessionValidity();

      if (isSessionValid) {
        if (_authRepository.isEmailVerified()) {
          emit(SplashAuthenticated());
        } else {
          emit(SplashEmailVerificationRequired());
        }
      } else {
        emit(SplashUnauthenticated());
      }
    } catch (globalInitError) {
      // CATASTROPHIC FALLBACK: Log error to Sentry/Crashlytics here
      debugPrint('Catastrophic init failure: $globalInitError');

      // Fall back to a safe default. Forcing the user to login allows the app
      // to attempt a fresh recreation of local auth tokens.
      emit(SplashUnauthenticated());
    }
  }
}
