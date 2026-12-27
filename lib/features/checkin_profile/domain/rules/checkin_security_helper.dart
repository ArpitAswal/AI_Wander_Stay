import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Security utilities for masking and SHA-256 hashing sensitive Check-in
/// verification fields (`govtIdNumber` and 4–6 digit `checkinPin`).
///
/// Raw values stay exclusively inside platform Keychain / Android Keystore via
/// `SecureStorageService`; SQLite and Cloud Firestore persist only masked strings
/// and 64-character lowercase hex SHA-256 digests.
abstract final class CheckinSecurityHelper {
  /// Returns the normalized uppercase trimmed representation of a Govt ID.
  static String normalizeGovtId(String raw) =>
      raw.replaceAll(RegExp(r'\s+'), '').toUpperCase();

  /// Computes a deterministic 64-character SHA-256 hex digest for [raw].
  static String sha256Hex(String raw, {bool uppercase = false}) {
    final String normalized = uppercase ? normalizeGovtId(raw) : raw.trim();
    return sha256.convert(utf8.encode(normalized)).toString();
  }

  /// Masks an official Govt ID so only the trailing 4 characters remain legible
  /// (e.g. `1234 5678 9012` -> `XXXX XXXX 9012`, `ABCDE1234F` -> `XXXXXX234F`).
  static String maskGovtId(String raw) {
    final String compact = normalizeGovtId(raw);
    if (compact.isEmpty) return '';
    if (compact.length <= 4) {
      return List<String>.filled(compact.length, 'X').join();
    }
    final int visibleCount = 4;
    final String prefix = 'X' * (compact.length - visibleCount);
    final String suffix = compact.substring(compact.length - visibleCount);
    final String joined = '$prefix$suffix';
    // Group 12-digit Aadhaar-style IDs into blocks of 4 for clean readability.
    if (RegExp(r'^\d{12}$').hasMatch(compact)) {
      return '${joined.substring(0, 4)} ${joined.substring(4, 8)} ${joined.substring(8)}';
    }
    return joined;
  }

  /// Verifies a candidate [rawPin] against a stored SHA-256 digest.
  static bool verifyCheckinPin(String rawPin, String storedHash) {
    if (rawPin.trim().isEmpty || storedHash.isEmpty) return false;
    return sha256Hex(rawPin) == storedHash;
  }
}
