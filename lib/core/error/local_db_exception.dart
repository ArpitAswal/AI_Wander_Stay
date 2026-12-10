/// Single sealed exception hierarchy for all local SQLite database failures
/// across WanderStay.
///
/// Maps raw `DatabaseException` / platform I/O errors inside `LocalDatabaseService`
/// and local DAOs into typed domain failures so repositories handle offline caches
/// gracefully without leaking SQLite errors to the presentation layer.
sealed class LocalDbException implements Exception {
  /// Creates a [LocalDbException] with a safe internal diagnostic [message].
  const LocalDbException(this.message);

  /// Safe, human-readable message describing the storage error.
  final String message;

  @override
  String toString() => '$runtimeType($message)';
}

/// Failed to open, initialize, or migrate the SQLite database file.
final class LocalDbOpenException extends LocalDbException {
  /// Creates a [LocalDbOpenException].
  const LocalDbOpenException([
    super.message = 'Unable to open local database.',
  ]);
}

/// Failed while querying cached records from SQLite.
final class LocalDbReadException extends LocalDbException {
  /// Creates a [LocalDbReadException].
  const LocalDbReadException([
    super.message = 'Unable to read cached data from local database.',
  ]);
}

/// Failed while inserting, updating, or deleting records in SQLite.
final class LocalDbWriteException extends LocalDbException {
  /// Creates a [LocalDbWriteException].
  const LocalDbWriteException([
    super.message = 'Unable to update local database cache.',
  ]);
}

/// Unexpected local database error outside mapped open/read/write categories.
final class UnknownLocalDbException extends LocalDbException {
  /// Creates an [UnknownLocalDbException].
  const UnknownLocalDbException([
    super.message = 'Unexpected local storage failure.',
  ]);
}
