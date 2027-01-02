import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/storage/secure_storage_service.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';

/// Authentication provider backed by the stored single-user biometric record.
enum BiometricAuthProvider {
  /// Email & password sign-in restored from Keystore/Keychain credentials.
  email,

  /// Google federated sign-in linked to the saved email account.
  google;

  /// Serialized key stored in [SecureStorageService].
  String get wireValue => name;

  /// Parses [wireValue] safely, defaulting to `null` if unknown.
  static BiometricAuthProvider? fromWire(String? raw) {
    return switch (raw) {
      'email' => BiometricAuthProvider.email,
      'google' => BiometricAuthProvider.google,
      _ => null,
    };
  }
}

/// Encrypted summary of the last user who enabled Biometric Sign-In on this device.
final class SavedBiometricAccount extends Equatable {
  /// Creates a [SavedBiometricAccount].
  const SavedBiometricAccount({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.provider,
    required this.enabled,
  });

  /// Firebase user UID.
  final String uid;

  /// User's primary email address.
  final String email;

  /// Friendly display name shown on Quick Biometric Sign-In CTAs.
  final String displayName;

  /// Auth provider (`email` or `google`).
  final BiometricAuthProvider provider;

  /// Whether Quick Biometric Sign-In is currently opted in.
  final bool enabled;

  /// Friendly label preferring [displayName] when non-empty, else [email].
  String get label =>
      displayName.trim().isNotEmpty ? displayName.trim() : email;

  /// `true` when enough valid metadata is present to offer Quick Biometric Sign-In.
  bool get canQuickSignIn => enabled && uid.isNotEmpty && email.isNotEmpty;

  @override
  List<Object?> get props =>
      <Object?>[uid, email, displayName, provider, enabled];
}

/// Single-active-user biometric credential manager backed exclusively by
/// [SecureStorageService] (Android Keystore / iOS Keychain).
///
/// Mirrors the single-device biometric security rule:
/// - **Soft Logout** (regular Sign Out): retains these keys so the returning
///   user can use Quick Biometric Sign-In.
/// - **Account switch**: logging in manually with a *different* user wipes the
///   previous user's stored biometric configuration immediately.
/// - **Hard Logout** (Delete Account): calls [clearAll] to remove all keys.
class BiometricCredentialStore {
  /// Creates a [BiometricCredentialStore].
  BiometricCredentialStore(this._secureStorage);

  final SecureStorageService _secureStorage;

  static const String _keyEnabled = 'biometric_enabled';
  static const String _keyUid = 'biometric_uid';
  static const String _keyEmail = 'biometric_email';
  static const String _keyDisplayName = 'biometric_display_name';
  static const String _keyProvider = 'biometric_provider';
  static const String _keyPassword = 'biometric_password';

  /// Reads the currently stored biometric account configuration, or `null`.
  Future<SavedBiometricAccount?> readSavedAccount() async {
    final String? enabledRaw = await _secureStorage.readString(_keyEnabled);
    final String? uid = await _secureStorage.readString(_keyUid);
    final String? email = await _secureStorage.readString(_keyEmail);
    final String? providerRaw = await _secureStorage.readString(_keyProvider);
    final BiometricAuthProvider? provider =
        BiometricAuthProvider.fromWire(providerRaw);

    if (enabledRaw != 'true' ||
        uid == null ||
        uid.isEmpty ||
        email == null ||
        email.isEmpty ||
        provider == null) {
      return null;
    }

    final String displayName =
        await _secureStorage.readString(_keyDisplayName) ?? '';
    return SavedBiometricAccount(
      uid: uid,
      email: email,
      displayName: displayName,
      provider: provider,
      enabled: true,
    );
  }

  /// Returns whether biometric quick sign-in is enabled for [uid].
  Future<bool> isEnabledForUser(String uid) async {
    if (uid.isEmpty) return false;
    final SavedBiometricAccount? saved = await readSavedAccount();
    return saved != null && saved.enabled && saved.uid == uid;
  }

  /// Reads the Keystore/Keychain-encrypted email sign-in password, if stored.
  ///
  /// Encrypted at rest via [SecureStorageService], without OS biometric-key
  /// locking (`CryptoObject` / `SecAccessControl`); callers must invoke this only
  /// after [BiometricAuthService.authenticate] returns success.
  Future<String?> readSavedPassword() =>
      _secureStorage.readString(_keyPassword);

  /// Enables Quick Biometric Sign-In for [user] using [provider].
  ///
  /// Replaces any previous user's keys so only one active account is bound at
  /// any time. For [BiometricAuthProvider.email], [password] should be stored
  /// so Firebase Auth can re-authenticate after Soft Logout.
  Future<void> enableForUser({
    required AuthUser user,
    required BiometricAuthProvider provider,
    String? password,
  }) async {
    await clearAll();
    await _secureStorage.writeString(_keyEnabled, 'true');
    await _secureStorage.writeString(_keyUid, user.uid);
    await _secureStorage.writeString(_keyEmail, user.email.trim());
    await _secureStorage.writeString(_keyDisplayName, user.displayName);
    await _secureStorage.writeString(_keyProvider, provider.wireValue);
    if (provider == BiometricAuthProvider.email &&
        password != null &&
        password.isNotEmpty) {
      await _secureStorage.writeString(_keyPassword, password);
    }
  }

  /// Reconciles manual login by [user] against any existing saved biometric setup:
  /// - If a **different** account (`uid`, `email`, or `provider` mismatch) logs
  ///   in manually, wipes the previous user's stored biometric setup (`clearAll`).
  /// - If the **same** email user logs in manually and biometrics are enabled for
  ///   them, refreshes the stored password cleanly.
  Future<void> reconcileManualLogin({
    required AuthUser user,
    required BiometricAuthProvider provider,
    String? emailPassword,
  }) async {
    final SavedBiometricAccount? saved = await readSavedAccount();
    if (saved == null) return;

    final bool isSameAccount = saved.uid == user.uid &&
        saved.email.trim().toLowerCase() == user.email.trim().toLowerCase() &&
        saved.provider == provider;

    if (!isSameAccount) {
      await clearAll();
      return;
    }

    await _secureStorage.writeString(_keyDisplayName, user.displayName);
    if (provider == BiometricAuthProvider.email &&
        emailPassword != null &&
        emailPassword.isNotEmpty) {
      await _secureStorage.writeString(_keyPassword, emailPassword);
    }
  }

  /// Hard Logout / Preference opt-out: wipes every stored biometric credential
  /// and preference from [SecureStorageService].
  Future<void> clearAll() async {
    await _secureStorage.deleteKey(_keyEnabled);
    await _secureStorage.deleteKey(_keyUid);
    await _secureStorage.deleteKey(_keyEmail);
    await _secureStorage.deleteKey(_keyDisplayName);
    await _secureStorage.deleteKey(_keyProvider);
    await _secureStorage.deleteKey(_keyPassword);
  }
}
