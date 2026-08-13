import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  final String uid;
  final String email;
  final String? displayName;
  final bool emailVerified;

  const AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    required this.emailVerified,
  });

  @override
  List<Object?> get props => [uid, email, displayName, emailVerified];
}
