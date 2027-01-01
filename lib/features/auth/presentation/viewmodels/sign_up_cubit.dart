import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/storage/biometric_credential_store.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_up_params.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_up_state.dart';

/// Route-scoped [Cubit] managing email/password registration on `SignUpScreen`.
///
/// Wraps [AuthRepository.signUpWithEmail] inside [SessionCubit.runAtomicAuth]
/// so `AppRouteGuard` only redirects to `/verify-email` once displayName,
/// Firestore profile sync, verification email, and reload are complete.
class SignUpCubit extends Cubit<SignUpState> {
  /// Creates a [SignUpCubit].
  SignUpCubit(
    this._authRepository,
    this._sessionCubit, {
    BiometricCredentialStore? biometricCredentialStore,
  })  : _biometricCredentialStore = biometricCredentialStore,
        super(const SignUpState());

  final AuthRepository _authRepository;
  final SessionCubit _sessionCubit;
  final BiometricCredentialStore? _biometricCredentialStore;

  /// Submits [params] to create a Firebase Auth account and Firestore profile,
  /// returning `true` on success.
  Future<bool> submit(
    SignUpParams params, {
    String? languageCode,
  }) async {
    if (state.isSubmitting) return false;
    emit(const SignUpState(status: SignUpStatus.submitting));

    try {
      await _sessionCubit.runAtomicAuth(() async {
        if (languageCode != null && languageCode.isNotEmpty) {
          await _authRepository.setLanguageCode(languageCode);
        }
        final AuthUser user = await _authRepository.signUpWithEmail(params);
        _sessionCubit.cacheSessionEmailPassword(params.password);
        await _biometricCredentialStore?.reconcileManualLogin(
          user: user,
          provider: BiometricAuthProvider.email,
          emailPassword: params.password,
        );
        return user;
      });
      if (!isClosed) {
        emit(const SignUpState(status: SignUpStatus.success));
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
          const SignUpState(
            status: SignUpStatus.failure,
            bannerErrorKey: AuthErrorKey.unknown,
          ),
        );
      }
      return false;
    }
  }

  /// Clears server-returned email error (or email-in-use banner) when the user
  /// edits the email input.
  void clearEmailError() {
    if (state.emailErrorKey == null && !state.isEmailInUse) return;
    emit(
      state.copyWith(
        clearEmailError: true,
        clearBannerMessage: state.isEmailInUse,
        isEmailInUse: false,
      ),
    );
  }

  /// Clears server-returned password error when the user edits the password input.
  void clearPasswordError() {
    if (state.passwordErrorKey == null) return;
    emit(state.copyWith(clearPasswordError: true));
  }

  SignUpState _mapFailureToState(AuthException error) {
    return switch (error) {
      EmailAlreadyInUseAuthException() => SignUpState(
          status: SignUpStatus.failure,
          bannerErrorKey: error.errorKey,
          isEmailInUse: true,
        ),
      InvalidEmailAuthException() => SignUpState(
          status: SignUpStatus.failure,
          emailErrorKey: error.errorKey,
        ),
      WeakPasswordAuthException() => SignUpState(
          status: SignUpStatus.failure,
          passwordErrorKey: error.errorKey,
        ),
      NetworkAuthException() => SignUpState(
          status: SignUpStatus.failure,
          bannerErrorKey: error.errorKey,
          isRetryable: true,
        ),
      TooManyRequestsAuthException() ||
      OperationNotAllowedAuthException() ||
      UserDisabledAuthException() ||
      RequiresRecentLoginAuthException() ||
      AccountExistsWithDifferentCredentialAuthException() ||
      CredentialAlreadyInUseAuthException() ||
      CancelledAuthException() ||
      ProviderUnavailableAuthException() ||
      EmailSendFailedAuthException() ||
      InvalidCredentialsAuthException() ||
      UserNotFoundAuthException() ||
      UnknownAuthException() =>
        SignUpState(
          status: SignUpStatus.failure,
          bannerErrorKey: error.errorKey,
        ),
    };
  }
}
