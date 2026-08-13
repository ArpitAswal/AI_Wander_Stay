import 'package:equatable/equatable.dart';
import '../../domain/entities/app_user.dart';

/// Base abstract class representing all Authentication BLoC UI states.
abstract class AuthState extends Equatable {
  /// Default constructor for Equatable state evaluation.
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state of the authentication flow before any action is taken.
class AuthInitial extends AuthState {}

/// State emitted while an authentication operation (e.g. login, sign up) is in progress.
class AuthLoading extends AuthState {}

/// State emitted when authentication succeeds, passing the authenticated [AppUser].
class AuthSuccess extends AuthState {
  /// The authenticated user entity.
  final AppUser user;

  /// Constructs AuthSuccess state with the logged in user.
  const AuthSuccess(this.user);

  @override
  List<Object?> get props => [user];
}

/// State emitted when a verification email is sent to the user.
class VerificationEmailSent extends AuthState {}

/// State emitted when a password reset recovery email is sent.
class PasswordResetEmailSent extends AuthState {}

/// State emitted when an authentication operation fails.
/// Stores a localized [messageKey] string corresponding to [AppLocale].
class AuthFailureState extends AuthState {
  /// The localization key for the error message.
  final String messageKey;

  /// Constructs AuthFailureState with a localized message key.
  const AuthFailureState(this.messageKey);

  @override
  List<Object?> get props => [messageKey];
}

/// State emitted when the user successfully signs out.
class AuthSignedOut extends AuthState {}
