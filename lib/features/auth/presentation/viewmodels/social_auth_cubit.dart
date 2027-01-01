import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/storage/biometric_credential_store.dart';
import 'package:wanderstay/features/auth/domain/entities/social_auth_types.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_state.dart';

/// Shared, route-independent [Cubit] handling Google federated authentication
/// across `AuthScreen`, `SignInScreen`, and `SignUpScreen`.
class SocialAuthCubit extends Cubit<SocialAuthState> {
  /// Creates a [SocialAuthCubit].
  SocialAuthCubit(
    this._authRepository,
    this._sessionCubit, {
    BiometricCredentialStore? biometricCredentialStore,
  })  : _biometricCredentialStore = biometricCredentialStore,
        super(const SocialAuthState());

  final AuthRepository _authRepository;
  final SessionCubit _sessionCubit;
  final BiometricCredentialStore? _biometricCredentialStore;

  /// Triggers interactive Google Sign-In wrapped in [SessionCubit.runAtomicAuth].
  ///
  /// Returns `true` when sign-in succeeds (navigation handled by `AppRouteGuard`).
  Future<bool> signInWithGoogle() async {
    if (state.isBusy) return false;
    emit(const SocialAuthState(status: SocialAuthStatus.signingIn));

    try {
      await _sessionCubit.runAtomicAuth(() async {
        final SocialSignInResult result =
            await _authRepository.signInWithGoogle();
        await _biometricCredentialStore?.reconcileManualLogin(
          user: result.user,
          provider: BiometricAuthProvider.google,
        );
        return result.user;
      });
      if (!isClosed) {
        emit(const SocialAuthState(status: SocialAuthStatus.idle));
      }
      return true;
    } on CancelledAuthException {
      if (!isClosed) {
        emit(const SocialAuthState(status: SocialAuthStatus.idle));
      }
      return false;
    } on AccountExistsWithDifferentCredentialAuthException {
      if (!isClosed) {
        emit(
          SocialAuthState(
            status: SocialAuthStatus.accountExists,
            pendingEmail: _authRepository.pendingLink?.email,
          ),
        );
      }
      return false;
    } on UserDisabledAuthException catch (error) {
      if (!isClosed) {
        emit(
          SocialAuthState(
            status: SocialAuthStatus.failure,
            bannerErrorKey: error.errorKey,
            isAccountDisabled: true,
          ),
        );
      }
      return false;
    } on NetworkAuthException catch (error) {
      if (!isClosed) {
        emit(
          SocialAuthState(
            status: SocialAuthStatus.failure,
            bannerErrorKey: error.errorKey,
            isRetryable: true,
          ),
        );
      }
      return false;
    } on AuthException catch (error) {
      if (!isClosed) {
        emit(
          SocialAuthState(
            status: SocialAuthStatus.failure,
            bannerErrorKey: error.errorKey,
          ),
        );
      }
      return false;
    } catch (_) {
      if (!isClosed) {
        emit(
          const SocialAuthState(
            status: SocialAuthStatus.failure,
            bannerErrorKey: AuthErrorKey.unknown,
          ),
        );
      }
      return false;
    }
  }

  // Future<bool> signInWithApple() async {
  //   // Deferred: Apple Sign-In is disabled on Android for this phase.
  //   return false;
  // }

  /// Resets the one-shot `accountExists` trigger after navigating/syncing Sign In.
  void clearAccountExistsNavigation() {
    if (state.status != SocialAuthStatus.accountExists) return;
    emit(const SocialAuthState(status: SocialAuthStatus.idle));
  }

  /// Clears any displayed social auth error banner.
  void clearError() {
    if (state.status != SocialAuthStatus.failure) return;
    emit(const SocialAuthState(status: SocialAuthStatus.idle));
  }
}
