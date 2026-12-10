import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/core/storage/secure_storage_service.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_in_params.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_in_state.dart';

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
  })  : _preferencesService = preferencesService,
        _secureStorageService = secureStorageService,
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
        final user = await _authRepository.signInWithEmail(params);
        await _persistCredentialsPreference(params);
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
