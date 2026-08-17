import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/enums/app_enums.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

import 'auth_events.dart';
import 'auth_states.dart';

/// Business Logic Component (BLoC) managing authentication operations and state transitions.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  /// Injected instance of the AuthRepository domain abstraction.
  final AuthRepository _authRepository;

  /// Initializes the BLoC with the injected repository and registers event handlers.
  AuthBloc({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(AuthInitial()) {
    // Register handler for email sign in request event
    on<SignInRequested>(_onSignInRequested);

    // Register handler for email sign up request event
    on<SignUpRequested>(_onSignUpRequested);

    // Register handler for Google sign in request event
    on<GoogleSignInRequested>(_onGoogleSignInRequested);

    // Register handler for Apple sign in request event
    on<AppleSignInRequested>(_onAppleSignInRequested);

    // Register handler for password reset request event
    on<ForgotPasswordRequested>(_onForgotPasswordRequested);

    // Register handler for resending email verification event
    on<ResendVerificationRequested>(_onResendVerificationRequested);

    // Register handler for checking user email verification status event
    on<CheckVerificationStatus>(_onCheckVerificationStatus);

    // Register handler for sign out requested event
    on<SignOutRequested>(_onSignOutRequested);
  }

  /// Handles email sign in requests.
  Future<void> _onSignInRequested(
    SignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    // Emit loading state to inform UI to display progress indicator
    emit(AuthLoading());
    try {
      // Execute email authentication on repository
      final user = await _authRepository.signInWithEmail(
        event.email,
        event.password,
      );
      // Emit success state containing the authenticated user entity
      emit(AuthSuccess(user));
    } on Failure catch (e) {
      // Emit failure state storing the localized messageKey from Failure
      emit(AuthFailureState(e.messageKey));
    }
  }

  /// Handles email registration requests.
  Future<void> _onSignUpRequested(
    SignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    // Emit loading state to inform UI to display progress indicator
    emit(AuthLoading());
    try {
      // Execute email registration on repository
      final user = await _authRepository.signUpWithEmail(
        event.email,
        event.password,
      );
      // Emit success state containing the newly registered user entity
      emit(AuthSuccess(user));
    } on Failure catch (e) {
      // Emit failure state storing the localized messageKey from Failure
      emit(AuthFailureState(e.messageKey));
    }
  }

  /// Handles Google Sign-In requests.
  Future<void> _onGoogleSignInRequested(
    GoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    // Emit loading state to inform UI to display progress indicator
    emit(AuthLoading());
    try {
      // Execute Google Sign-In flow on repository
      final user = await _authRepository.signInWithGoogle();
      // Emit success state containing the authenticated user entity
      emit(AuthSuccess(user));
    } on Failure catch (e) {
      // Emit failure state storing the localized messageKey from Failure
      emit(AuthFailureState(e.messageKey));
    }
  }

  /// Handles Apple Sign-In requests.
  Future<void> _onAppleSignInRequested(
    AppleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.signInWithApple();
      emit(AuthSuccess(user));
    } on Failure catch (e) {
      emit(AuthFailureState(e.messageKey));
    }
  }

  /// Handles password recovery link requests.
  Future<void> _onForgotPasswordRequested(
    ForgotPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    // Emit loading state to inform UI to display progress indicator
    emit(AuthLoading());
    try {
      // Send password reset email via repository
      await _authRepository.sendPasswordResetEmail(event.email);
      // Emit state indicating password reset email was dispatched
      emit(PasswordResetEmailSent());
    } on Failure catch (e) {
      // Emit failure state storing the localized messageKey from Failure
      emit(AuthFailureState(e.messageKey));
    }
  }

  /// Handles requests to resend verification email.
  Future<void> _onResendVerificationRequested(
    ResendVerificationRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      // Resend email verification link via repository
      await _authRepository.sendEmailVerification();
      // Emit state indicating verification email was dispatched
      emit(VerificationEmailSent());
    } on Failure catch (e) {
      // Emit failure state storing the localized messageKey from Failure
      emit(AuthFailureState(e.messageKey));
    }
  }

  /// Handles lifecycle checks for user email verification.
  Future<void> _onCheckVerificationStatus(
    CheckVerificationStatus event,
    Emitter<AuthState> emit,
  ) async {
    if (!event.isSilent) {
      emit(AuthLoading());
    }
    try {
      // Reload current Firebase user metadata from backend
      await _authRepository.reloadUser();
      // Check if email has now been verified
      if (_authRepository.isEmailVerified()) {
        // Construct user instance representing verified state
        final user = AppUser(
          uid: _authRepository.currentUserUid ?? '',
          email: _authRepository.currentUserEmail ?? '',
          emailVerified: true,
          authProvider: AuthProvider.email,
          createdAt: DateTime.now().toIso8601String(),
          fullName: '',
        );
        // Emit AuthSuccess state to notify router to transition to home
        emit(AuthSuccess(user));
      } else {
        if (!event.isSilent) {
          emit(AuthFailureState(AppLocale.emailNotVerified));
        }
      }
    } on Failure catch (e) {
      if (!event.isSilent) {
        // Emit failure state storing the localized messageKey from Failure
        emit(AuthFailureState(e.messageKey));
      }
    }
  }

  /// Handles requests to sign out the user.
  Future<void> _onSignOutRequested(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _authRepository.signOut();
      emit(AuthSignedOut());
    } catch (e) {
      emit(const AuthFailureState('unknownAuthFailure'));
    }
  }
}
