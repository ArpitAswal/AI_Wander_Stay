import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/services/biometric_auth_service.dart';
import 'package:wanderstay/core/storage/biometric_credential_store.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/core/storage/secure_storage_service.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_in_params.dart';
import 'package:wanderstay/features/auth/domain/entities/social_auth_types.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_in_state.dart';

/// Outcome returned by [SignInCubit.signInWithBiometrics].
enum BiometricSignInOutcome {
  /// Native biometric verification + Firebase authentication succeeded.
  success,

  /// User dismissed or cancelled the biometric prompt (stay on manual login).
  cancelled,

  /// Biometric hardware locked out due to too many failed attempts.
  lockedOut,

  /// Biometrics are unavailable or no longer enrolled on this device.
  unavailable,

  /// Stored credentials expired/invalid or Firebase sign-in failed.
  failed,
}

/// Route-scoped [Cubit] managing email/password authentication and
/// `"Remember me"` credential persistence on `SignInScreen`.
///
/// Stores the opt-in flag and email in [PreferencesService] and delegates
/// encrypted password storage exclusively to [SecureStorageService] (`Option B`),
/// wrapping [AuthRepository.signInWithEmail] inside [SessionCubit.runAtomicAuth].
class SignInCubit extends Cubit<SignInState> {
  /// Creates a [SignInCubit].
  SignInCubit(
    this._authRepository,
    this._sessionCubit, {
    PreferencesService? preferencesService,
    SecureStorageService? secureStorageService,
    BiometricAuthService? biometricAuthService,
    BiometricCredentialStore? biometricCredentialStore,
  })  : _preferencesService = preferencesService,
        _secureStorageService = secureStorageService,
        _biometricAuthService = biometricAuthService,
        _biometricCredentialStore = biometricCredentialStore,
        super(
          SignInState(
            rememberMe: preferencesService?.rememberMe ?? false,
            pendingLinkEmail: _authRepository.pendingLink?.email,
          ),
        );

  final AuthRepository _authRepository;
  final SessionCubit _sessionCubit;
  final PreferencesService? _preferencesService;
  final SecureStorageService? _secureStorageService;
  final BiometricAuthService? _biometricAuthService;
  final BiometricCredentialStore? _biometricCredentialStore;

  /// Loads the opted-in biometric quick sign-in account if device hardware is ready.
  Future<SavedBiometricAccount?> loadQuickBiometricAccount() async {
    final BiometricAuthService? bio = _biometricAuthService;
    final BiometricCredentialStore? store = _biometricCredentialStore;
    if (bio == null || store == null) return null;

    final SavedBiometricAccount? saved = await store.readSavedAccount();
    if (saved == null || !saved.canQuickSignIn) return null;

    final BiometricAvailability availability = await bio.canAuthenticate();
    if (availability != BiometricAvailability.available) return null;

    if (!isClosed) {
      emit(state.copyWith(savedBiometricAccount: saved));
    }
    return saved;
  }

  /// Triggers the native OS biometric prompt and signs into the saved user's
  /// account on success (`email` via Keystore/Keychain, `google` via Google Sign-In).
  Future<BiometricSignInOutcome> signInWithBiometrics({
    required String promptTitle,
    String? promptSubtitle,
    String cancelLabel = 'Cancel',
  }) async {
    final BiometricAuthService? bio = _biometricAuthService;
    final BiometricCredentialStore? store = _biometricCredentialStore;
    if (bio == null || store == null || state.isSubmitting) {
      return BiometricSignInOutcome.failed;
    }

    final SavedBiometricAccount? saved =
        state.savedBiometricAccount ?? await store.readSavedAccount();
    if (saved == null || !saved.canQuickSignIn) {
      return BiometricSignInOutcome.unavailable;
    }

    emit(
      state.copyWith(
        isBiometricAuthenticating: true,
        clearBannerMessage: true,
        clearEmailError: true,
        clearPasswordError: true,
      ),
    );

    try {
      final BiometricAuthResult bioResult = await bio.authenticate(
        title: promptTitle,
        subtitle: promptSubtitle,
        negativeButtonText: cancelLabel,
      );

      if (!bioResult.isSuccess) {
        if (!isClosed) {
          emit(state.copyWith(isBiometricAuthenticating: false));
        }
        return switch (bioResult.status) {
          BiometricPromptStatus.cancelled => BiometricSignInOutcome.cancelled,
          BiometricPromptStatus.lockedOut => BiometricSignInOutcome.lockedOut,
          BiometricPromptStatus.notEnrolled ||
          BiometricPromptStatus.unavailable =>
            BiometricSignInOutcome.unavailable,
          BiometricPromptStatus.failed ||
          BiometricPromptStatus.error ||
          BiometricPromptStatus.success =>
            BiometricSignInOutcome.failed,
        };
      }

      if (saved.provider == BiometricAuthProvider.email) {
        final String? savedPassword = await store.readSavedPassword();
        if (savedPassword == null || savedPassword.isEmpty) {
          await store.clearAll();
          if (!isClosed) {
            emit(
              state.copyWith(
                isBiometricAuthenticating: false,
                clearSavedBiometricAccount: true,
              ),
            );
          }
          return BiometricSignInOutcome.failed;
        }
        await _sessionCubit.runAtomicAuth(() async {
          final AuthUser user = await _authRepository.signInWithEmail(
            SignInParams(email: saved.email, password: savedPassword),
          );
          _sessionCubit.cacheSessionEmailPassword(savedPassword);
          return user;
        });
      } else {
        await _sessionCubit.runAtomicAuth(() async {
          final SocialSignInResult googleResult =
              await _authRepository.signInWithGoogle();
          await store.reconcileManualLogin(
            user: googleResult.user,
            provider: BiometricAuthProvider.google,
          );
          return googleResult.user;
        });
      }

      if (!isClosed) {
        emit(
          state.copyWith(
            status: SignInStatus.success,
            isBiometricAuthenticating: false,
          ),
        );
      }
      return BiometricSignInOutcome.success;
    } on CancelledAuthException {
      if (!isClosed) {
        emit(state.copyWith(isBiometricAuthenticating: false));
      }
      return BiometricSignInOutcome.cancelled;
    } on InvalidCredentialsAuthException {
      await store.clearAll();
      if (!isClosed) {
        emit(
          state.copyWith(
            status: SignInStatus.failure,
            bannerErrorKey: AuthErrorKey.invalidCredentials,
            isBiometricAuthenticating: false,
            clearSavedBiometricAccount: true,
          ),
        );
      }
      return BiometricSignInOutcome.failed;
    } on AuthException catch (error) {
      if (!isClosed) {
        emit(
          _mapFailureToState(error).copyWith(
            isBiometricAuthenticating: false,
          ),
        );
      }
      return BiometricSignInOutcome.failed;
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: SignInStatus.failure,
            bannerErrorKey: AuthErrorKey.unknown,
            isBiometricAuthenticating: false,
          ),
        );
      }
      return BiometricSignInOutcome.failed;
    }
  }

  /// Remembered email address when `"Remember me"` is enabled.
  String? get initialRememberedEmail =>
      state.rememberMe ? _preferencesService?.rememberedEmail : null;

  /// Reads the remembered encrypted password when `"Remember me"` is enabled.
  Future<String?> loadRememberedPassword() async {
    if (!state.rememberMe) return null;
    return _secureStorageService?.readRememberedPassword();
  }

  /// Updates `"Remember me"` selection in UI state; persistence and removal are
  /// committed only when the user completes a login action.
  void toggleRememberMe(bool value) {
    emit(state.copyWith(rememberMe: value));
  }

  /// Discards any held in-memory Google pending link credential.
  void cancelPendingLink() {
    _authRepository.cancelPendingLink();
    if (!isClosed && state.pendingLinkEmail != null) {
      emit(state.copyWith(clearPendingLink: true));
    }
  }

  /// Syncs an active pending link email (for instance after Google Sign-In on
  /// `SignInScreen` triggers `accountExists`) onto the form banner.
  void syncPendingLinkEmail(String? email) {
    emit(
      state.copyWith(
        pendingLinkEmail: email ?? _authRepository.pendingLink?.email,
        clearEmailError: true,
        clearPasswordError: true,
        clearBannerMessage: true,
        isRetryable: false,
        isAccountDisabled: false,
      ),
    );
  }

  /// Authenticates an existing account with [params], returning the submit
  /// outcome (whether login succeeded and whether a pending Google credential
  /// linked or produced a non-fatal warning).
  Future<({bool succeeded, bool didLinkGoogle, AuthErrorKey? linkWarningKey})>
      submit(
    SignInParams params,
  ) async {
    const ({
      bool succeeded,
      bool didLinkGoogle,
      AuthErrorKey? linkWarningKey,
    }) failedOutcome = (
      succeeded: false,
      didLinkGoogle: false,
      linkWarningKey: null,
    );
    if (state.isSubmitting) return failedOutcome;
    final String normalizedEmail = params.email.trim().toLowerCase();
    final String? pendingEmail = _authRepository.pendingLink?.email;
    final bool matchingPendingLink = pendingEmail != null &&
        pendingEmail.trim().toLowerCase() == normalizedEmail;

    emit(
      SignInState(
        status: SignInStatus.submitting,
        pendingLinkEmail: matchingPendingLink ? state.pendingLinkEmail : null,
        rememberMe: state.rememberMe,
      ),
    );

    try {
      await _sessionCubit.runAtomicAuth(() async {
        final AuthUser user = await _authRepository.signInWithEmail(params);
        _sessionCubit.cacheSessionEmailPassword(params.password);
        await _persistCredentialsPreference(params);
        await _biometricCredentialStore?.reconcileManualLogin(
          user: user,
          provider: BiometricAuthProvider.email,
          emailPassword: params.password,
        );
        return user;
      });
      final AuthErrorKey? linkWarning =
          _authRepository.consumeLastLinkWarning();
      final bool didLink = matchingPendingLink && linkWarning == null;
      if (!isClosed) {
        emit(
          SignInState(
            status: SignInStatus.success,
            lastLinkWarningKey: linkWarning,
            didLinkGoogle: didLink,
            rememberMe: state.rememberMe,
          ),
        );
      }
      return (
        succeeded: true,
        didLinkGoogle: didLink,
        linkWarningKey: linkWarning,
      );
    } on AuthException catch (error) {
      if (!isClosed) {
        emit(_mapFailureToState(error));
      }
      return failedOutcome;
    } catch (_) {
      if (!isClosed) {
        emit(
          SignInState(
            status: SignInStatus.failure,
            bannerErrorKey: AuthErrorKey.unknown,
            pendingLinkEmail: _authRepository.pendingLink?.email,
            rememberMe: state.rememberMe,
          ),
        );
      }
      return failedOutcome;
    }
  }

  Future<void> _persistCredentialsPreference(SignInParams params) async {
    if (state.rememberMe) {
      await _preferencesService?.setRememberMe(true);
      await _preferencesService?.setRememberedEmail(params.email);
      await _secureStorageService?.writeRememberedPassword(params.password);
    } else {
      await _preferencesService?.setRememberMe(false);
      await _clearRememberedCredentials();
    }
  }

  Future<void> _clearRememberedCredentials() async {
    await _preferencesService?.setRememberedEmail(null);
    await _secureStorageService?.writeRememberedPassword(null);
  }

  /// Clears server-returned email error (or stale banner) when editing email.
  void clearEmailError() {
    if (state.emailErrorKey == null && state.bannerErrorKey == null) return;
    emit(
      state.copyWith(
        clearEmailError: true,
        clearBannerMessage: true,
        isRetryable: false,
        isAccountDisabled: false,
      ),
    );
  }

  /// Clears stale banner feedback when editing password.
  void clearPasswordRelatedFeedback() {
    if (state.passwordErrorKey == null && state.bannerErrorKey == null) return;
    emit(
      state.copyWith(
        clearPasswordError: true,
        clearBannerMessage: true,
        isRetryable: false,
        isAccountDisabled: false,
      ),
    );
  }

  SignInState _mapFailureToState(AuthException error) {
    final bool keepRemember = state.rememberMe;
    final String? keepPending = _authRepository.pendingLink?.email;
    return switch (error) {
      InvalidEmailAuthException() => SignInState(
          status: SignInStatus.failure,
          emailErrorKey: error.errorKey,
          pendingLinkEmail: keepPending,
          rememberMe: keepRemember,
        ),
      UserDisabledAuthException() => SignInState(
          status: SignInStatus.failure,
          bannerErrorKey: error.errorKey,
          pendingLinkEmail: keepPending,
          isAccountDisabled: true,
          rememberMe: keepRemember,
        ),
      NetworkAuthException() => SignInState(
          status: SignInStatus.failure,
          bannerErrorKey: error.errorKey,
          pendingLinkEmail: keepPending,
          isRetryable: true,
          rememberMe: keepRemember,
        ),
      InvalidCredentialsAuthException() ||
      TooManyRequestsAuthException() ||
      OperationNotAllowedAuthException() ||
      AccountExistsWithDifferentCredentialAuthException() ||
      CredentialAlreadyInUseAuthException() ||
      CancelledAuthException() ||
      ProviderUnavailableAuthException() ||
      EmailAlreadyInUseAuthException() ||
      WeakPasswordAuthException() ||
      RequiresRecentLoginAuthException() ||
      EmailSendFailedAuthException() ||
      UserNotFoundAuthException() ||
      UnknownAuthException() =>
        SignInState(
          status: SignInStatus.failure,
          bannerErrorKey: error.errorKey,
          pendingLinkEmail: keepPending,
          rememberMe: keepRemember,
        ),
    };
  }
}
