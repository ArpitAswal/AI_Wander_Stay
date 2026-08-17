import '../entities/app_user.dart';

abstract class AuthRepository {
  Future<AppUser> signInWithEmail(String email, String password);
  Future<AppUser> signUpWithEmail(String email, String password);
  Future<void> signOut();
  Future<void> forceSignOut();
  Future<AppUser> signInWithGoogle();
  Future<AppUser> signInWithApple();
  Future<void> sendPasswordResetEmail(String email);
  Future<void> sendEmailVerification();
  bool isEmailVerified();
  Future<bool> verifySessionValidity();
  Future<void> reloadUser();
  String? get currentUserEmail;
  String? get currentUserUid;
}
