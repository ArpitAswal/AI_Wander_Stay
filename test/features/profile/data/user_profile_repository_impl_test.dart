import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wanderstay/core/constants/local_db_constants.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/core/storage/local_database_service.dart';
import 'package:wanderstay/features/auth/data/datasources/firestore_user_dao.dart';
import 'package:wanderstay/features/auth/data/models/user_profile_dto.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/profile/data/datasources/local_user_dao.dart';
import 'package:wanderstay/features/profile/data/repositories/user_profile_repository_impl.dart';
import 'package:wanderstay/features/profile/domain/entities/user_profile.dart';

class _MockFirestoreUserDao extends Mock implements FirestoreUserDao {}

void main() {
  late LocalDatabaseService dbService;
  late LocalUserDao localUserDao;
  late _MockFirestoreUserDao mockFirestoreUserDao;
  late UserProfileRepositoryImpl repository;
  late DateTime fixedNow;

  setUpAll(() {
    sqfliteFfiInit();
    registerFallbackValue(
      const UserProfileDto(
        uid: 'u',
        displayName: 'Name',
        email: 'user@example.com',
        emailVerified: false,
      ),
    );
  });

  setUp(() {
    fixedNow = DateTime.utc(2026, 12, 10, 12, 0, 0);
    dbService = LocalDatabaseService(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePathResolver: () async => inMemoryDatabasePath,
    );
    localUserDao = LocalUserDao(dbService);
    mockFirestoreUserDao = _MockFirestoreUserDao();
    repository = UserProfileRepositoryImpl(
      firestoreUserDao: mockFirestoreUserDao,
      localUserDao: localUserDao,
      now: () => fixedNow,
    );
  });

  tearDown(() async {
    await localUserDao.dispose();
    await dbService.close();
  });

  group('UserProfileDto local mapping', () {
    test('parses malformed local provider strings and null timestamps safely',
        () {
      final UserProfileDto dto = UserProfileDto.fromLocalMap(<String, Object?>{
        LocalDbConstants.colUid: 'u-1',
        LocalDbConstants.colDisplayName: null,
        LocalDbConstants.colEmail: 'Alex@Example.com',
        LocalDbConstants.colEmailVerified: 1,
        LocalDbConstants.colPhotoUrl: '   ',
        LocalDbConstants.colProviders: 'password, google, unknown',
      });

      expect(dto.uid, 'u-1');
      expect(dto.displayName, '');
      expect(dto.emailVerified, isTrue);
      expect(dto.photoUrl, isNull);
      expect(
        dto.providers,
        const <AuthProviderType>[
          AuthProviderType.password,
          AuthProviderType.google,
        ],
      );
      expect(
        dto.toUserProfile().effectiveDisplayName,
        'Alex',
      );
    });
  });

  group('LocalUserDao with in-memory SQLite', () {
    test('upserts, queries, streams live updates, and deletes rows cleanly',
        () async {
      // Ensure FFI SQLite engine initializes before timing stream assertions.
      await dbService.database;

      final List<UserProfile?> emissions = <UserProfile?>[];
      final sub = localUserDao.watchUserByUid('u-1').listen(emissions.add);
      addTearDown(sub.cancel);

      await pumpEventQueue();
      expect(emissions, <UserProfile?>[null]);

      const UserProfileDto initialDto = UserProfileDto(
        uid: 'u-1',
        displayName: 'Alex Traveler',
        email: 'Alex@Example.com',
        emailVerified: true,
        photoUrl: 'https://img.example/a.png',
        providers: <AuthProviderType>[AuthProviderType.google],
      );
      await localUserDao.upsertUser(initialDto, syncedAt: fixedNow);
      await pumpEventQueue();

      final UserProfile? loaded = await localUserDao.getUserByUid('u-1');
      expect(loaded?.displayName, 'Alex Traveler');
      expect(loaded?.emailLowercase, 'alex@example.com');
      expect(loaded?.photoUrl, 'https://img.example/a.png');
      expect(
          loaded?.providers, const <AuthProviderType>[AuthProviderType.google]);
      expect(emissions.last?.uid, 'u-1');

      await localUserDao.deleteUser('u-1');
      await pumpEventQueue();
      expect(await localUserDao.getUserByUid('u-1'), isNull);
      expect(emissions.last, isNull);
    });
  });

  group('UserProfileRepositoryImpl dual-database sync', () {
    test(
        'syncUserProfile merges auth providers, writes Firestore + SQLite, and returns synced UserProfile',
        () async {
      final DateTime created = DateTime.utc(2026, 12, 1, 8, 0, 0);
      when(() => mockFirestoreUserDao.getUserByUid('u-1')).thenAnswer(
        (_) async => UserProfileDto(
          uid: 'u-1',
          displayName: 'Alex From Cloud',
          email: 'alex@example.com',
          emailVerified: false,
          providers: const <AuthProviderType>[AuthProviderType.password],
          createdAt: created,
        ),
      );
      when(() => mockFirestoreUserDao.upsertUser(any()))
          .thenAnswer((_) async {});

      const AuthUser authUser = AuthUser(
        uid: 'u-1',
        email: 'alex@example.com',
        displayName: '',
        emailVerified: true,
        photoUrl: 'https://img.example/google.png',
        providers: <AuthProviderType>[
          AuthProviderType.password,
          AuthProviderType.google,
        ],
      );

      final UserProfile synced = await repository.syncUserProfile(authUser);

      expect(synced.displayName, 'Alex From Cloud');
      expect(synced.emailVerified, isTrue);
      expect(synced.photoUrl, 'https://img.example/google.png');
      expect(synced.createdAt, created);
      expect(
        synced.providers,
        const <AuthProviderType>[
          AuthProviderType.password,
          AuthProviderType.google,
        ],
      );

      final UserProfile? cached = await localUserDao.getUserByUid('u-1');
      expect(cached, synced);
      verify(() => mockFirestoreUserDao.upsertUser(any())).called(1);
    });

    test(
        'getProfile falls back to SQLite cache cleanly when Firestore is offline',
        () async {
      await localUserDao.upsertUser(
        const UserProfileDto(
          uid: 'u-1',
          displayName: 'Cached User',
          email: 'alex@example.com',
          emailVerified: true,
        ),
        syncedAt: fixedNow,
      );

      when(() => mockFirestoreUserDao.getUserByUid('u-1'))
          .thenThrow(const FirestoreUnavailableException());

      final UserProfile? offline =
          await repository.getProfile('u-1', forceRefresh: true);

      expect(offline?.displayName, 'Cached User');
    });

    test(
        'clearLocalProfile clears only SQLite while deleteProfileData deletes both Firestore and SQLite',
        () async {
      await localUserDao.upsertUser(
        const UserProfileDto(
          uid: 'u-1',
          displayName: 'Alex',
          email: 'alex@example.com',
          emailVerified: false,
        ),
        syncedAt: fixedNow,
      );

      await repository.clearLocalProfile();
      expect(await localUserDao.getUserByUid('u-1'), isNull);
      verifyNever(() => mockFirestoreUserDao.deleteUser(any()));

      await localUserDao.upsertUser(
        const UserProfileDto(
          uid: 'u-1',
          displayName: 'Alex',
          email: 'alex@example.com',
          emailVerified: false,
        ),
        syncedAt: fixedNow,
      );
      when(() => mockFirestoreUserDao.deleteUser('u-1'))
          .thenAnswer((_) async {});

      await repository.deleteProfileData('u-1');
      expect(await localUserDao.getUserByUid('u-1'), isNull);
      verify(() => mockFirestoreUserDao.deleteUser('u-1')).called(1);
    });
  });
}
