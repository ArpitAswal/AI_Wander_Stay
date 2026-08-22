import 'dart:developer' as developer;
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/constants/app_secrets.dart';
import '../../../../core/error/failure.dart';
import '../../../user/data/models/user_profile_dto.dart';
import '../../../user/domain/repositories/user_repository.dart';
import '../../../../core/enums/app_enums.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Concrete data repository implementation for managing authentication operations via Firebase and Google Sign-In.
class AuthRepositoryImpl implements AuthRepository {
  /// Internal singleton instance of Firebase Authentication service.
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  final UserRepository _userRepository;

  AuthRepositoryImpl(this._userRepository);

  /// Cached Future for Google Sign-In singleton initialization — runs exactly once.
  /// In google_sign_in v7, there is no unnamed constructor. The only valid pattern
  /// is GoogleSignIn.instance (singleton) + a separate initialize() call.
  Future<void>? _googleSignInInitFuture;

  /// Ensures the Google Sign-In singleton is initialized with the Web Client ID
  /// before any authentication operations are performed. Safe to call multiple times.
  Future<void> _ensureGoogleSignInInitialized() {
    // Cache and reuse the same initialization Future across all subsequent calls.
    _googleSignInInitFuture ??= GoogleSignIn.instance.initialize(
      // Web Client ID injected at compile time via --dart-define-from-file=.env.
      // Never hardcode this value in source — read it from AppSecrets instead.
      serverClientId: AppSecrets.googleWebClientId,
    );
    return _googleSignInInitFuture!;
  }

  /// Maps a raw Firebase [User] object to a domain level [AppUser] entity.
  AppUser _mapFirebaseUser(User user) {
    // Return an AppUser populated with Firebase user metadata
    return AppUser(
      uid: user.uid,
      fullName: user.displayName ?? '',
      email: user.email ?? '',
      photoUrl: user.photoURL,
      authProvider: AuthProvider.email,
      emailVerified: user.emailVerified,
      createdAt: user.metadata.creationTime?.toIso8601String() ?? '',
    );
  }

  /// Synchronizes the user profile with Firestore, preserving existing data.
  Future<void> _syncUserProfile(User firebaseUser, String authProvider) async {
    final email = firebaseUser.email;
    if (email == null || email.isEmpty) return;

    final existingProfile = await _userRepository.fetchUserProfile(email);
    if (existingProfile == null) {
      // New user, create profile
      final nameParts = (firebaseUser.displayName ?? '').split(' ');
      final firstName = nameParts.isNotEmpty ? nameParts.first : '';
      final lastName = nameParts.length > 1
          ? nameParts.sublist(1).join(' ')
          : '';

      final dto = UserProfileDto(
        uid: firebaseUser.uid,
        firstName: firstName,
        lastName: lastName,
        email: email,
        photoUrl: firebaseUser.photoURL,
        authProvider: authProvider,
        emailVerified: firebaseUser.emailVerified,
        createdAt:
            firebaseUser.metadata.creationTime?.toIso8601String() ??
            DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      );
      await _userRepository.saveUserProfile(dto);
    } else {
      // Existing user, update email verification status
      await _userRepository.updateEmailVerified(
        email,
        firebaseUser.emailVerified,
      );
    }
  }

  /// Evaluates a [FirebaseAuthException] code and throws a specific localized [Failure] subclass.
  Never _handleFirebaseAuthException(FirebaseAuthException e) {
    // Inspect the error code string returned from Firebase Auth engine
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
        // Throw localized InvalidCredentialsFailure
        throw const InvalidCredentialsFailure();
      case 'user-not-found':
        // Throw localized UserNotFoundFailure
        throw const UserNotFoundFailure();
      case 'email-already-in-use':
        // Throw localized EmailAlreadyInUseFailure
        throw const EmailAlreadyInUseFailure();
      case 'weak-password':
        // Throw localized WeakPasswordFailure
        throw const WeakPasswordFailure();
      case 'network-request-failed':
        // Throw localized NetworkFailure
        throw const NetworkFailure();
      default:
        // Throw generic UnknownAuthFailure fallback
        throw const UnknownAuthFailure();
    }
  }

  @override
  Future<AppUser> signInWithEmail(String email, String password) async {
    try {
      // Log and print the auth request details (excluding sensitive password info)
      developer.log(
        'Auth Request: Sign In with Email ($email)',
        name: 'AuthRepositoryImpl',
      );

      // Execute email and password sign in request on Firebase Auth
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _syncUserProfile(credential.user!, 'email');
      final profile = await _userRepository.fetchUserProfile(email);
      final user = profile ?? _mapFirebaseUser(credential.user!);

      // Log and print the successful sign-in user metadata
      developer.log(
        'Auth Request Success: User signed in successfully.',
        name: 'AuthRepositoryImpl',
      );
      return user;
    } on FirebaseAuthException catch (e) {
      // Log and print failed Firebase Auth sign-in request details
      developer.log(
        'Auth Request Failed: Firebase Auth Exception',
        name: 'AuthRepositoryImpl',
        error: e.message,
      );
      _handleFirebaseAuthException(e);
    } catch (e) {
      // Log and print unexpected sign-in errors
      developer.log(
        'Auth Request Failed: Unknown Exception',
        name: 'AuthRepositoryImpl',
        error: e,
      );
      throw const UnknownAuthFailure();
    }
  }

  @override
  Future<AppUser> signUpWithEmail(String email, String password) async {
    try {
      // Log and print the signup request details
      developer.log(
        'Auth Request: Sign Up with Email ($email)',
        name: 'AuthRepositoryImpl',
      );

      // Create a new user account with email and password on Firebase
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Send an initial email verification link to the newly created user
      await credential.user?.sendEmailVerification();
      await _syncUserProfile(credential.user!, 'email');
      final profile = await _userRepository.fetchUserProfile(email);
      final user = profile ?? _mapFirebaseUser(credential.user!);

      // Log and print successful registration details
      developer.log(
        'Auth Request Success: User registered successfully.',
        name: 'AuthRepositoryImpl',
      );
      return user;
    } on FirebaseAuthException catch (e) {
      // Log and print failed registration details
      developer.log(
        'Auth Request Failed: Firebase Auth Exception',
        name: 'AuthRepositoryImpl',
        error: e,
      );
      _handleFirebaseAuthException(e);
    } catch (e) {
      // Log and print unexpected registration errors
      developer.log(
        'Auth Request Failed: Unknown Exception',
        name: 'AuthRepositoryImpl',
        error: e,
      );
      throw const UnknownAuthFailure();
    }
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    try {
      // Log and print the Google sign in request initiation
      developer.log(
        'Auth Request: Sign In with Google',
        name: 'AuthRepositoryImpl',
      );

      // Initialize the Google Sign-In singleton before calling authenticate().
      // _ensureGoogleSignInInitialized() is idempotent — safe to call on every sign-in.
      await _ensureGoogleSignInInitialized();

      // Trigger the interactive Google account picker UI.
      // In v7, authenticate() is called on the singleton instance, not a constructed object.
      // It throws GoogleSignInException (not returns null) on cancellation or errors.
      final GoogleSignInAccount googleUser = await GoogleSignIn.instance
          .authenticate();

      // Extract the synchronous authentication token object (idToken) from the account.
      // In v7 this is a synchronous getter — no await needed.
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      // Validate that Google ID token was received successfully
      if (googleAuth.idToken == null) {
        // Throw localized MissingGoogleTokenFailure
        throw const MissingGoogleTokenFailure();
      }

      // Construct Firebase AuthCredential using the Google ID Token.
      // Access token is optional for basic Firebase Auth sign-in but included if available.
      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase Auth using the Google credential
      final userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );

      // Validate that the Firebase user was created or retrieved
      if (userCredential.user == null) {
        // Throw localized GoogleSignInFailedFailure
        throw const GoogleSignInFailedFailure();
      }

      await _syncUserProfile(userCredential.user!, 'google');
      final profile = await _userRepository.fetchUserProfile(
        userCredential.user!.email!,
      );
      final user = profile ?? _mapFirebaseUser(userCredential.user!);

      // Log and print the success response confirmation
      developer.log(
        'Auth Request Success: Google user signed in successfully.',
        name: 'AuthRepositoryImpl',
      );
      return user;
    } on GoogleSignInException catch (e) {
      // Log and print Google sign in exception
      developer.log(
        'Auth Request Failed: Google Sign In Exception',
        name: 'AuthRepositoryImpl',
        error: e,
      );
      // Handle v7 typed GoogleSignInException — check code for user cancellation
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const GoogleSignInAbortedFailure();
      }
      // All other GoogleSignInException codes map to a generic sign-in failure
      throw const GoogleSignInFailedFailure();
    } on FirebaseAuthException catch (e) {
      // Log and print Firebase Auth exception
      developer.log(
        'Auth Request Failed: Firebase Auth Exception',
        name: 'AuthRepositoryImpl',
        error: e,
      );
      // Handle Firebase specific errors
      _handleFirebaseAuthException(e);
    } catch (e) {
      // Log and print unexpected sign-in errors
      developer.log(
        'Auth Request Failed: Unknown Exception',
        name: 'AuthRepositoryImpl',
        error: e,
      );
      // Re-throw if already a Failure instance (avoids double-wrapping)
      if (e is Failure) rethrow;
      // Wrap remaining unhandled exceptions in UnknownAuthFailure
      throw const UnknownAuthFailure();
    }
  }

  @override
  Future<AppUser> signInWithApple() async {
    // Throw localized AppleSignInNotSupportedFailure as Apple Auth requires iOS configuration
    throw const AppleSignInNotSupportedFailure();
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      // Dispatch password reset email via Firebase Auth
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      // Handle Firebase Auth exception and throw localized Failure
      _handleFirebaseAuthException(e);
    } catch (e) {
      // Wrap unexpected errors in UnknownAuthFailure
      throw const UnknownAuthFailure();
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    try {
      // Trigger email verification dispatch for the currently active user
      await _firebaseAuth.currentUser?.sendEmailVerification();
    } catch (e) {
      // Wrap errors in NetworkFailure or UnknownAuthFailure
      throw const NetworkFailure();
    }
  }

  @override
  bool isEmailVerified() {
    // Check if currentUser exists and if emailVerified property is true
    return _firebaseAuth.currentUser?.emailVerified ?? false;
  }

  @override
  Future<void> reloadUser() async {
    try {
      // Reload current Firebase user metadata from remote backend
      await _firebaseAuth.currentUser?.reload();
    } catch (e) {
      // Fail silently or handle reload network failure gracefully
    }
  }

  @override
  Future<void> signOut() async {
    // Ensure Google Sign-In singleton is initialized before calling signOut
    await _ensureGoogleSignInInitialized();
    // Sign out from Google Sign-In singleton session
    await GoogleSignIn.instance.signOut();
    // Sign out from Firebase Authentication session
    await _firebaseAuth.signOut();
  }

  @override
  Future<void> forceSignOut() async => signOut();

  @override
  Future<bool> verifySessionValidity() async {
    // Retrieve current logged in user from Firebase Auth
    final user = _firebaseAuth.currentUser;
    // If no user is logged in, session is invalid
    if (user == null) return false;
    try {
      // Force refresh of ID token to verify token validity against Firebase servers
      await user.getIdToken(true);
      // Session is valid
      return true;
    } catch (_) {
      // Session verification failed (revoked or expired)
      return false;
    }
  }

  @override
  String? get currentUserEmail => _firebaseAuth.currentUser?.email;

  @override
  String? get currentUserUid => _firebaseAuth.currentUser?.uid;
}
