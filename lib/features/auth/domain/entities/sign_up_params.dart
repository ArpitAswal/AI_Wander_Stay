import 'package:equatable/equatable.dart';

/// Normalized sign-up payload passed from `SignUpCubit` to `AuthRepository`.
///
/// Trims [name] and trims + lowercases [email] upon construction, and omits
/// [password] from [toString] so credentials never appear in logs.
class SignUpParams extends Equatable {
  /// Creates normalized [SignUpParams].
  SignUpParams({
    required String name,
    required String email,
    required this.password,
  })  : name = name.trim(),
        email = email.trim().toLowerCase();

  /// Normalized user display name.
  final String name;

  /// Normalized lowercase email address.
  final String email;

  /// Raw password submitted for Firebase account creation.
  final String password;

  @override
  List<Object?> get props => <Object?>[name, email, password];

  @override
  String toString() => 'SignUpParams(name: $name, email: $email)';
}
