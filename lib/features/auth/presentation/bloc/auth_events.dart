// --- EVENTS ---
import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class SignInRequested extends AuthEvent {
  final String email;
  final String password;
  SignInRequested(this.email, this.password);
}

class SignUpRequested extends AuthEvent {
  final String email;
  final String password;
  SignUpRequested(this.email, this.password);
}

class GoogleSignInRequested extends AuthEvent {}

class AppleSignInRequested extends AuthEvent {}

class ForgotPasswordRequested extends AuthEvent {
  final String email;
  ForgotPasswordRequested(this.email);
}

class ResendVerificationRequested extends AuthEvent {}

class CheckVerificationStatus extends AuthEvent {
  final bool isSilent;
  CheckVerificationStatus({this.isSilent = true});

  @override
  List<Object?> get props => [isSilent];
}

class SignOutRequested extends AuthEvent {}
