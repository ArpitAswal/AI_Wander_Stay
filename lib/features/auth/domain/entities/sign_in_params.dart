import 'package:equatable/equatable.dart';

/// Normalized sign-in payload passed from `SignInCubit` to `AuthRepository`.
///
/// Trims and lowercases [email] upon construction while leaving [password]
/// untrimmed (since leading/trailing spaces can be intentional), and omits
/// [password] from [toString] so credentials never appear in logs.
class SignInParams extends Equatable {
  /// Creates normalized [SignInParams].
  SignInParams({
    required String email,
    required this.password,
  }) : email = email.trim().toLowerCase();

  /// Normalized lowercase email address.
  final String email;

  /// Raw password submitted for Firebase authentication.
  final String password;

  @override
  List<Object?> get props => <Object?>[email, password];

  @override
  String toString() => 'SignInParams(email: $email)';
}
