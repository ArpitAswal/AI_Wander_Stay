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

  /// Authenticates an existing account with [params], returning `true` on
  /// success.
  Future<bool> submit(SignInParams params) async {
    if (state.isSubmitting) return false;
    emit(
      SignInState(
        status: SignInStatus.submitting,
        rememberMe: state.rememberMe,
      ),
    );

    try {
      await _sessionCubit.runAtomicAuth(() async {
        final user = await _authRepository.signInWithEmail(params);
        await _persistCredentialsPreference(params);
        return user;
      });
      if (!isClosed) {
        emit(
          SignInState(
            status: SignInStatus.success,
            rememberMe: state.rememberMe,
          ),
        );
      }
      return true;
    } on AuthException catch (error) {
      if (!isClosed) {
        emit(_mapFailureToState(error));
      }
      return false;
    } catch (_) {
      if (!isClosed) {
        emit(
          SignInState(
            status: SignInStatus.failure,
            bannerMessage: 'Authentication failed. Please try again.',
            rememberMe: state.rememberMe,
          ),
        );
      }
      return false;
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
    if (state.emailError == null && state.bannerMessage == null) return;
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
    if (state.passwordError == null && state.bannerMessage == null) return;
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
    return switch (error) {
      InvalidEmailAuthException() => SignInState(
          status: SignInStatus.failure,
          emailError: error.message,
          rememberMe: keepRemember,
        ),
      UserDisabledAuthException() => SignInState(
          status: SignInStatus.failure,
          bannerMessage: error.message,
          isAccountDisabled: true,
          rememberMe: keepRemember,
        ),
      NetworkAuthException() => SignInState(
          status: SignInStatus.failure,
          bannerMessage: error.message,
          isRetryable: true,
          rememberMe: keepRemember,
        ),
      InvalidCredentialsAuthException() ||
      TooManyRequestsAuthException() ||
      OperationNotAllowedAuthException() ||
      AccountExistsWithDifferentCredentialAuthException() ||
      EmailAlreadyInUseAuthException() ||
      WeakPasswordAuthException() ||
      RequiresRecentLoginAuthException() ||
      EmailSendFailedAuthException() ||
      UserNotFoundAuthException() ||
      UnknownAuthException() =>
        SignInState(
          status: SignInStatus.failure,
          bannerMessage: error.message,
          rememberMe: keepRemember,
        ),
    };
  }
}
