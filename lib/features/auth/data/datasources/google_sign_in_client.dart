import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';

/// Immutable Google Sign-In payload decoupling repository tests from
/// [GoogleSignInAccount]'s private SDK constructors.
class GoogleSignInPayload {
  /// Creates a [GoogleSignInPayload].
  const GoogleSignInPayload({
    required this.email,
    required this.idToken,
    this.accessToken,
    this.displayName,
    this.photoUrl,
  });

  /// Selected Google account email address.
  final String email;

  /// Google OpenID ID token required by Firebase `GoogleAuthProvider`.
  final String idToken;

  /// Optional OAuth access token when provided by the platform.
  final String? accessToken;

  /// User's Google profile display name (if shared).
  final String? displayName;

  /// User's Google profile avatar URL (if shared).
  final String? photoUrl;
}

/// Thin datasource abstraction over [GoogleSignIn] v7.x.
abstract interface class GoogleSignInClient {
  /// Launches the interactive Google account picker and returns tokens/profile.
  Future<GoogleSignInPayload> authenticate();

  /// Signs out the cached Google account so the next [authenticate] call shows
  /// the account picker rather than silently reusing the previous session.
  Future<void> signOut();
}

/// Default [GoogleSignInClient] backed by `GoogleSignIn.instance`.
class GoogleSignInClientImpl implements GoogleSignInClient {
  /// Creates a [GoogleSignInClientImpl] optionally injecting `GOOGLE_WEB_CLIENT_ID`.
  GoogleSignInClientImpl({
    GoogleSignIn? googleSignIn,
    String? serverClientId,
  })  : _googleSignIn = googleSignIn ?? GoogleSignIn.instance,
        _serverClientId =
            (serverClientId != null && serverClientId.trim().isNotEmpty)
                ? serverClientId.trim()
                : null;

  final GoogleSignIn _googleSignIn;
  final String? _serverClientId;
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await _googleSignIn.initialize(serverClientId: _serverClientId);
    _initialized = true;
  }

  @override
  Future<GoogleSignInPayload> authenticate() async {
    try {
      await _ensureInitialized();
      if (!_googleSignIn.supportsAuthenticate()) {
        throw const ProviderUnavailableAuthException();
      }
      final GoogleSignInAccount account = await _googleSignIn.authenticate();
      final String? idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const UnknownAuthException();
      }
      return GoogleSignInPayload(
        email: account.email,
        idToken: idToken,
        displayName: account.displayName,
        photoUrl: account.photoUrl,
      );
    } on AuthException {
      rethrow;
    } on GoogleSignInException catch (error) {
      if (kDebugMode) {
        debugPrint(
          '[GoogleSignInClient] GoogleSignInException('
          'code=${error.code}, description=${error.description}, '
          'details=${error.details})',
        );
      }
      throw _mapGoogleException(error);
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[GoogleSignInClient] Unexpected error: $error');
      }
      throw const UnknownAuthException();
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _ensureInitialized();
      await _googleSignIn.signOut();
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[GoogleSignInClient] signOut warning: $error');
      }
    }
  }

  static AuthException _mapGoogleException(GoogleSignInException error) {
    return switch (error.code) {
      GoogleSignInExceptionCode.canceled => const CancelledAuthException(),
      GoogleSignInExceptionCode.interrupted ||
      GoogleSignInExceptionCode.unknownError ||
      GoogleSignInExceptionCode.userMismatch =>
        const UnknownAuthException(),
      GoogleSignInExceptionCode.clientConfigurationError ||
      GoogleSignInExceptionCode.providerConfigurationError ||
      GoogleSignInExceptionCode.uiUnavailable =>
        const ProviderUnavailableAuthException(),
    };
  }
}
