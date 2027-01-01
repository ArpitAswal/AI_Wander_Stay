import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';

/// Hardware / enrollment availability reported by the native biometric bridge.
enum BiometricAvailability {
  /// Device has biometric hardware with at least one enrolled biometric.
  available,

  /// Device supports biometrics, but the user has not enrolled any fingerprint/Face ID.
  notEnrolled,

  /// Biometric authentication is currently locked due to too many failed attempts.
  lockedOut,

  /// Device has no biometric hardware or native bridge is unavailable.
  unavailable,
}

/// Typed terminal outcome of a native biometric prompt, aligned with
/// AndroidX Biometric 1.4.0 (`AuthenticationResult`) and iOS `LAContext`.
enum BiometricPromptStatus {
  /// Biometric verification succeeded.
  success,

  /// User cancelled or dismissed the prompt.
  cancelled,

  /// Biometrics are temporarily or permanently locked out.
  lockedOut,

  /// No biometrics enrolled on this device.
  notEnrolled,

  /// Biometric hardware unavailable or unsupported.
  unavailable,

  /// Biometric did not match.
  failed,

  /// Native error with [BiometricAuthResult.errorCode] / [BiometricAuthResult.errorMessage].
  error,
}

/// Typed outcome returned by [BiometricAuthService.authenticate].
final class BiometricAuthResult extends Equatable {
  /// Creates a [BiometricAuthResult].
  const BiometricAuthResult({
    required this.status,
    this.errorCode,
    this.errorMessage,
  });

  /// Terminal biometric status.
  final BiometricPromptStatus status;

  /// Native OS error code when available.
  final int? errorCode;

  /// Native OS error description when available.
  final String? errorMessage;

  /// `true` only when OS biometric verification succeeded.
  bool get isSuccess => status == BiometricPromptStatus.success;

  @override
  List<Object?> get props => <Object?>[status, errorCode, errorMessage];
}

/// Abstraction over native Android (`androidx.biometric:biometric:1.4.0`) and
/// iOS (`LocalAuthentication`) biometric authentication via [MethodChannel].
abstract interface class BiometricAuthService {
  /// Queries device biometric capability and enrollment status.
  Future<BiometricAvailability> canAuthenticate();

  /// Presents the native OS biometric prompt and returns a typed result.
  Future<BiometricAuthResult> authenticate({
    required String title,
    String? subtitle,
    String negativeButtonText = 'Cancel',
  });
}

/// Default [BiometricAuthService] backed by the `com.example.wander_stay/biometric`
/// platform channel.
class NativeBiometricAuthService implements BiometricAuthService {
  /// Creates a [NativeBiometricAuthService], optionally overriding [channel] for tests.
  NativeBiometricAuthService({MethodChannel? channel})
      : _channel = channel ?? _defaultChannel;

  static const MethodChannel _defaultChannel =
      MethodChannel('com.example.wander_stay/biometric');

  final MethodChannel _channel;

  @override
  Future<BiometricAvailability> canAuthenticate() async {
    try {
      final String? raw =
          await _channel.invokeMethod<String>('canAuthenticate');
      return switch (raw) {
        'available' => BiometricAvailability.available,
        'notEnrolled' => BiometricAvailability.notEnrolled,
        'lockedOut' => BiometricAvailability.lockedOut,
        _ => BiometricAvailability.unavailable,
      };
    } on MissingPluginException {
      return BiometricAvailability.unavailable;
    } on PlatformException {
      return BiometricAvailability.unavailable;
    }
  }

  @override
  Future<BiometricAuthResult> authenticate({
    required String title,
    String? subtitle,
    String negativeButtonText = 'Cancel',
  }) async {
    try {
      final Map<Object?, Object?>? raw =
          await _channel.invokeMethod<Map<Object?, Object?>>(
        'authenticate',
        <String, Object?>{
          'title': title,
          'subtitle': subtitle,
          'negativeButtonText': negativeButtonText,
        },
      );
      if (raw == null) {
        return const BiometricAuthResult(status: BiometricPromptStatus.error);
      }
      final String? statusRaw = raw['status'] as String?;
      final Object? rawCode = raw['code'];
      final int? code = rawCode is int ? rawCode : null;
      final String? message = raw['message'] as String?;
      return BiometricAuthResult(
        status: _parseStatus(statusRaw),
        errorCode: code,
        errorMessage: message,
      );
    } on MissingPluginException catch (error) {
      return BiometricAuthResult(
        status: BiometricPromptStatus.unavailable,
        errorMessage: error.message,
      );
    } on PlatformException catch (error) {
      return BiometricAuthResult(
        status: BiometricPromptStatus.error,
        errorMessage: error.message,
      );
    }
  }

  BiometricPromptStatus _parseStatus(String? raw) {
    return switch (raw) {
      'success' => BiometricPromptStatus.success,
      'cancelled' => BiometricPromptStatus.cancelled,
      'lockedOut' => BiometricPromptStatus.lockedOut,
      'notEnrolled' => BiometricPromptStatus.notEnrolled,
      'unavailable' => BiometricPromptStatus.unavailable,
      'failed' => BiometricPromptStatus.failed,
      _ => BiometricPromptStatus.error,
    };
  }
}
