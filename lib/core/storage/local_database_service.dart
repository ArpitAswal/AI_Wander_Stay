import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:wanderstay/core/constants/local_db_constants.dart';
import 'package:wanderstay/core/error/local_db_exception.dart';

/// Callback signature for resolving the SQLite database file path.
typedef DatabasePathResolver = Future<String> Function();

/// Singleton service managing the lifecycle, schema creation, and user-scoped
/// cleanup of WanderStay's on-device SQLite database (`sqflite`).
///
/// Mirrors [PreferencesService] and [SecureStorageService] as a dedicated storage
/// engine wrapper while leaving table-level queries inside feature DAOs (`BaseDao`).
class LocalDatabaseService {
  /// Creates a [LocalDatabaseService].
  ///
  /// Optional [databaseFactoryOverride] and [databasePathResolver] enable
  /// isolated in-memory `sqflite_common_ffi` testing without platform channels.
  LocalDatabaseService({
    DatabaseFactory? databaseFactoryOverride,
    DatabasePathResolver? databasePathResolver,
  })  : _databaseFactoryOverride = databaseFactoryOverride,
        _databasePathResolver = databasePathResolver;

  final DatabaseFactory? _databaseFactoryOverride;
  final DatabasePathResolver? _databasePathResolver;
  Database? _database;
  Future<Database>? _openingFuture;

  DatabaseFactory get _resolvedFactory {
    final DatabaseFactory? override = _databaseFactoryOverride;
    if (override != null) return override;
    if (kIsWeb) {
      throw const LocalDbOpenException(
        'Local SQLite database is not supported on Flutter Web.',
      );
    }
    return databaseFactory;
  }

  /// Returns the open [Database] instance, opening and initializing the schema
  /// lazily on first access.
  ///
  /// Uses a shared [_openingFuture] guard so concurrent callers during app
  /// startup never race to open multiple SQLite handles.
  Future<Database> get database async {
    final Database? existing = _database;
    if (existing != null && existing.isOpen) return existing;

    _openingFuture ??= _open();
    try {
      final Database opened = await _openingFuture!;
      _database = opened;
      return opened;
    } catch (error) {
      // Reset future so subsequent calls can retry opening after transient error.
      _openingFuture = null;
      if (error is LocalDbException) rethrow;
      throw const LocalDbOpenException();
    }
  }

  Future<Database> _open() async {
    try {
      final DatabaseFactory factory = _resolvedFactory;
      final String resolvedPath = _databasePathResolver != null
          ? await _databasePathResolver()
          : p.join(
              await factory.getDatabasesPath(),
              LocalDbConstants.databaseName,
            );

      return await factory.openDatabase(
        resolvedPath,
        options: OpenDatabaseOptions(
          version: LocalDbConstants.databaseVersion,
          onConfigure: (Database db) async {
            // Enable SQLite foreign-key enforcement for future uid-scoped tables.
            await db.execute('PRAGMA foreign_keys = ON');
          },
          onCreate: _onCreate,
          onUpgrade: _onUpgrade,
        ),
      );
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbOpenException('Failed to open local database: $error');
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create the `users` table storing cached authenticated user profiles.
    // Password hashes, Firebase ID tokens, and OAuth tokens are never stored here.
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${LocalDbConstants.tableUsers} (
        ${LocalDbConstants.colUid} TEXT PRIMARY KEY,
        ${LocalDbConstants.colDisplayName} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colEmail} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colEmailLowercase} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colEmailVerified} INTEGER NOT NULL DEFAULT 0,
        ${LocalDbConstants.colPhotoUrl} TEXT,
        ${LocalDbConstants.colProviders} TEXT NOT NULL DEFAULT '[]',
        ${LocalDbConstants.colCreatedAtMs} INTEGER,
        ${LocalDbConstants.colUpdatedAtMs} INTEGER,
        ${LocalDbConstants.colLastSyncedAtMs} INTEGER
      )
    ''');

    // Index email_lowercase so local lookups match Firestore's emailLowercase index.
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_${LocalDbConstants.tableUsers}_email_lower
      ON ${LocalDbConstants.tableUsers} (${LocalDbConstants.colEmailLowercase})
    ''');

    await _createSavedStaysTable(db);
    await _createCheckinProfilesTable(db);
    await _createPendingBookingsTable(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createSavedStaysTable(db);
    }
    if (oldVersion < 3) {
      await _createCheckinProfilesTable(db);
    }
    if (oldVersion < 4) {
      await _createPendingBookingsTable(db);
    }
  }

  Future<void> _createSavedStaysTable(Database db) async {
    // Store saved stays locally so both guests and signed-in users keep hearts
    // across restarts; cloud subcollection sync arrives in Phase 6.
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${LocalDbConstants.tableSavedStays} (
        ${LocalDbConstants.colStayId} TEXT PRIMARY KEY,
        ${LocalDbConstants.colStayName} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colStayCity} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colStayCountry} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colCoverPhotoUrl} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colRatingOutOfFive} REAL NOT NULL DEFAULT 0.0,
        ${LocalDbConstants.colReviewScoreWord} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colReviewCount} INTEGER NOT NULL DEFAULT 0,
        ${LocalDbConstants.colNightlyPrice} REAL NOT NULL DEFAULT 0.0,
        ${LocalDbConstants.colCurrencyCode} TEXT NOT NULL DEFAULT 'USD',
        ${LocalDbConstants.colCategoryId} TEXT NOT NULL DEFAULT 'all',
        ${LocalDbConstants.colPayloadJson} TEXT NOT NULL DEFAULT '{}',
        ${LocalDbConstants.colSavedAtMs} INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<void> _createCheckinProfilesTable(Database db) async {
    // Store only masked Govt ID and SHA-256 hashes in SQLite; plaintext Govt ID
    // and check-in PIN reside exclusively in Keychain/Keystore (`SecureStorageService`).
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${LocalDbConstants.tableCheckinProfiles} (
        ${LocalDbConstants.colProfileId} TEXT PRIMARY KEY,
        ${LocalDbConstants.colUid} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colFullName} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colEmail} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colPhone} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colGovtIdMasked} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colGovtIdHash} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colCheckinPinHash} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colIsForeignVisitor} INTEGER NOT NULL DEFAULT 0,
        ${LocalDbConstants.colHasCheckinPin} INTEGER NOT NULL DEFAULT 0,
        ${LocalDbConstants.colCreatedAtMs} INTEGER NOT NULL DEFAULT 0,
        ${LocalDbConstants.colUpdatedAtMs} INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<void> _createPendingBookingsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${LocalDbConstants.tablePendingBookings} (
        ${LocalDbConstants.colBookingId} TEXT PRIMARY KEY,
        ${LocalDbConstants.colUid} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colAttemptId} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colCartDocId} TEXT NOT NULL DEFAULT '',
        ${LocalDbConstants.colPayloadJson} TEXT NOT NULL DEFAULT '{}',
        ${LocalDbConstants.colCreatedAtMs} INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  /// Clears all user-scoped local database tables (invoked on sign-out).
  ///
  /// Device preferences (`PreferencesService`) remain untouched across sign-outs.
  Future<void> clearAllUserData() async {
    try {
      final Database db = await database;
      await db.transaction((Transaction txn) async {
        await txn.delete(LocalDbConstants.tableUsers);
        await txn.delete(LocalDbConstants.tableSavedStays);
        await txn.delete(LocalDbConstants.tableCheckinProfiles);
        await txn.delete(LocalDbConstants.tablePendingBookings);
      });
    } on LocalDbException {
      rethrow;
    } catch (error) {
      throw LocalDbWriteException('Failed to clear local user data: $error');
    }
  }

  /// Closes the open SQLite handle cleanly (primarily for teardown/tests).
  Future<void> close() async {
    final Database? existing = _database;
    _database = null;
    _openingFuture = null;
    if (existing != null && existing.isOpen) {
      await existing.close();
    }
  }
}
