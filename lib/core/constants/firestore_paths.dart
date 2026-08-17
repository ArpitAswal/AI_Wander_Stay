import 'package:cloud_firestore/cloud_firestore.dart';

/// Centralized utility class for Firestore paths and reference generation.
/// 
/// Consolidating path logic here prevents hardcoded string keys across 
/// different repositories/data sources and facilitates easier schema refactoring.
class FirestorePaths {
  /// Private constructor to prevent direct instantiation.
  FirestorePaths._();

  /// Root collection name for the WanderStay database space.
  static const String rootCollection = 'WanderStay';

  /// Sub-collection name containing user-related nodes.
  static const String usersSubCollection = 'UserInfo';

  /// Document ID for a user's core profile node.
  static const String profileDocId = 'Profile';

  /// Generates a [DocumentReference] pointing to a specific user's profile document.
  /// 
  /// Path: `WanderStay/{email}/users/profile`
  static DocumentReference userProfile(FirebaseFirestore firestore, String email) {
    return firestore
        .collection(rootCollection)
        .doc(email)
        .collection(usersSubCollection)
        .doc(profileDocId);
  }
}
