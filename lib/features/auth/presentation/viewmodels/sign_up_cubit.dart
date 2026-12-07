import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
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
  SignUpCubit(this._authRepository, this._sessionCubit)
      : super(const SignUpState());

  final AuthRepository _authRepository;
  final SessionCubit _sessionCubit;

  /// Submits [params] to create a Firebase Auth account and Firestore profile.
  Future<void> submit(SignUpParams params) async {
    if (state.isSubmitting) return;
    emit(const SignUpState(status: SignUpStatus.submitting));

    try {
      await _sessionCubit.runAtomicAuth(
        () => _authRepository.signUpWithEmail(params),
      );
      if (!isClosed) {
        emit(const SignUpState(status: SignUpStatus.success));
      }
    } on AuthException catch (error) {
      if (isClosed) return;
      emit(_mapFailureToState(error));
    } catch (_) {
      if (isClosed) return;
      emit(
        const SignUpState(
          status: SignUpStatus.failure,
          bannerMessage: 'Authentication failed. Please try again.',
        ),
      );
    }
  }

  /// Clears server-returned email error when the user edits the email input.
  void clearEmailError() {
    if (state.emailError == null && !state.isEmailInUse) return;
    emit(state.copyWith(clearEmailError: true, isEmailInUse: false));
  }

  /// Clears server-returned password error when the user edits the password input.
  void clearPasswordError() {
    if (state.passwordError == null) return;
    emit(state.copyWith(clearPasswordError: true));
  }

  SignUpState _mapFailureToState(AuthException error) {
    return switch (error) {
      EmailAlreadyInUseAuthException() => SignUpState(
          status: SignUpStatus.failure,
          emailError: error.message,
          isEmailInUse: true,
        ),
      InvalidEmailAuthException() => SignUpState(
          status: SignUpStatus.failure,
          emailError: error.message,
        ),
      WeakPasswordAuthException() => SignUpState(
          status: SignUpStatus.failure,
          passwordError: error.message,
        ),
      NetworkAuthException() => SignUpState(
          status: SignUpStatus.failure,
          bannerMessage: error.message,
          isRetryable: true,
        ),
      TooManyRequestsAuthException() ||
      OperationNotAllowedAuthException() ||
      UserDisabledAuthException() ||
      RequiresRecentLoginAuthException() ||
      AccountExistsWithDifferentCredentialAuthException() ||
      EmailSendFailedAuthException() ||
      InvalidCredentialsAuthException() ||
      UnknownAuthException() =>
        SignUpState(
          status: SignUpStatus.failure,
          bannerMessage: error.message,
        ),
    };
  }
}
