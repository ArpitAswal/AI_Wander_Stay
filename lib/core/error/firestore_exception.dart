/// Single sealed exception hierarchy for all Cloud Firestore failures across
/// WanderStay.
///
/// Maps `FirebaseException` codes from `cloud_firestore` into typed domain
/// failures so data sources and cubits handle persistence errors uniformly.
sealed class AppFirestoreException implements Exception {
  /// Creates an [AppFirestoreException] with a safe user-facing [message].
  const AppFirestoreException(this.message);

  /// Safe, human-readable message describing the failure.
  final String message;

  @override
  String toString() => '$runtimeType($message)';
}

/// Caller lacks permission to read or write the requested Firestore path.
final class FirestorePermissionDeniedException extends AppFirestoreException {
  const FirestorePermissionDeniedException([
    super.message = 'You do not have permission to access this data.',
  ]);
}

/// Requested Firestore document does not exist.
final class FirestoreNotFoundException extends AppFirestoreException {
  const FirestoreNotFoundException([
    super.message = 'Requested record was not found.',
  ]);
}

/// Cloud Firestore service is temporarily unavailable or offline.
final class FirestoreUnavailableException extends AppFirestoreException {
  const FirestoreUnavailableException([
    super.message = 'Cloud service is temporarily unavailable. Please retry.',
  ]);
}

/// Operation timed out waiting for Cloud Firestore.
final class FirestoreDeadlineExceededException extends AppFirestoreException {
  const FirestoreDeadlineExceededException([
    super.message = 'Request timed out. Please check your connection.',
  ]);
}

/// Unmapped or unexpected Cloud Firestore error.
final class UnknownFirestoreException extends AppFirestoreException {
  const UnknownFirestoreException([
    super.message = 'Could not sync data right now. Please try again.',
  ]);
}
