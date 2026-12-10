import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/enums/profile_enums.dart';
import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/core/error/local_db_exception.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/profile/domain/entities/user_profile.dart';
import 'package:wanderstay/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:wanderstay/features/profile/presentation/viewmodels/user_profile_cubit.dart';
import 'package:wanderstay/features/profile/presentation/viewmodels/user_profile_state.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockPreferencesService extends Mock implements PreferencesService {}

class _MockUserProfileRepository extends Mock
    implements UserProfileRepository {}

void main() {
  late _MockAuthRepository mockAuth;
  late _MockPreferencesService mockPrefs;
  late _MockUserProfileRepository mockProfileRepo;
  late StreamController<AuthUser?> userController;
  late StreamController<UserProfile?> profileController;
  late SessionCubit sessionCubit;

  const AuthUser authUser = AuthUser(
    uid: 'u-1',
    email: 'alex@example.com',
    displayName: 'Alex Traveler',
    emailVerified: true,
    photoUrl: 'https://img.example/a.png',
    providers: <AuthProviderType>[AuthProviderType.google],
  );

  final UserProfile syncedProfile = UserProfile(
    uid: 'u-1',
    email: 'alex@example.com',
    displayName: 'Alex Traveler',
    emailVerified: true,
    photoUrl: 'https://img.example/a.png',
    providers: const <AuthProviderType>[AuthProviderType.google],
    lastSyncedAt: DateTime.utc(2026, 12, 10, 12, 0),
  );

  setUpAll(() {
    registerFallbackValue(authUser);
  });

  setUp(() {
    mockAuth = _MockAuthRepository();
    mockPrefs = _MockPreferencesService();
    mockProfileRepo = _MockUserProfileRepository();
    userController = StreamController<AuthUser?>.broadcast();
    profileController = StreamController<UserProfile?>.broadcast();

    when(() => mockAuth.userChanges).thenAnswer((_) => userController.stream);
    when(() => mockAuth.currentUser).thenReturn(null);
    when(() => mockAuth.signOut()).thenAnswer((_) async {});
    when(() => mockPrefs.isOnboardingCompleted).thenReturn(true);
    when(() => mockProfileRepo.watchProfile('u-1'))
        .thenAnswer((_) => profileController.stream);
    when(() => mockProfileRepo.syncUserProfile(any()))
        .thenAnswer((_) async => syncedProfile);
    when(() => mockProfileRepo.clearLocalProfile(any()))
        .thenAnswer((_) async {});
  });

  tearDown(() async {
    await sessionCubit.close();
    await profileController.close();
    await userController.close();
  });

  group('UserProfileCubit', () {
    test('starts in guest state when session tier is guest', () async {
      sessionCubit = SessionCubit(mockAuth, mockPrefs);
      final UserProfileCubit cubit =
          UserProfileCubit(mockProfileRepo, sessionCubit);
      addTearDown(cubit.close);

      expect(
          cubit.state, const UserProfileState(status: UserProfileStatus.guest));
    });

    blocTest<UserProfileCubit, UserProfileState>(
      'transitions from guest -> loaded -> guest on sign-in and sign-out',
      build: () {
        sessionCubit = SessionCubit(
          mockAuth,
          mockPrefs,
          onSignOutCleanup: () => mockProfileRepo.clearLocalProfile(),
        );
        return UserProfileCubit(mockProfileRepo, sessionCubit);
      },
      act: (UserProfileCubit cubit) async {
        userController.add(authUser);
        await pumpEventQueue();
        await sessionCubit.signOut();
        await pumpEventQueue();
      },
      expect: () => <UserProfileState>[
        UserProfileState(
          status: UserProfileStatus.loaded,
          profile: UserProfile.fromAuthUser(authUser),
          isSyncing: true,
        ),
        UserProfileState(
          status: UserProfileStatus.loaded,
          profile: syncedProfile,
          isSyncing: false,
        ),
        const UserProfileState(status: UserProfileStatus.guest),
      ],
      verify: (_) {
        verify(() => mockProfileRepo.syncUserProfile(authUser)).called(1);
        verify(() => mockProfileRepo.clearLocalProfile()).called(1);
      },
    );

    test('refresh() updates profile from forceRefresh Firestore call',
        () async {
      when(() => mockAuth.currentUser).thenReturn(authUser);
      sessionCubit = SessionCubit(mockAuth, mockPrefs);
      final UserProfileCubit cubit =
          UserProfileCubit(mockProfileRepo, sessionCubit);
      addTearDown(cubit.close);

      final UserProfile updated = syncedProfile.copyWith(
        displayName: 'Alex Refreshed',
      );
      when(() => mockProfileRepo.getProfile('u-1', forceRefresh: true))
          .thenAnswer((_) async => updated);

      await cubit.refresh();
      expect(cubit.state.profile?.displayName, 'Alex Refreshed');
      expect(cubit.state.isSyncing, isFalse);
    });

    blocTest<UserProfileCubit, UserProfileState>(
      'emits permissionDenied, offlineFallback, and localStorageFailed syncErrorKeys cleanly',
      build: () {
        sessionCubit = SessionCubit(mockAuth, mockPrefs);
        return UserProfileCubit(mockProfileRepo, sessionCubit);
      },
      act: (UserProfileCubit cubit) async {
        when(() => mockProfileRepo.syncUserProfile(any()))
            .thenThrow(const FirestorePermissionDeniedException());
        userController.add(authUser);
        await pumpEventQueue();

        when(() => mockProfileRepo.getProfile('u-1', forceRefresh: true))
            .thenThrow(const FirestoreUnavailableException());
        await cubit.refresh();

        when(() => mockProfileRepo.getProfile('u-1', forceRefresh: true))
            .thenThrow(const LocalDbWriteException());
        await cubit.refresh();
      },
      expect: () => <UserProfileState>[
        UserProfileState(
          status: UserProfileStatus.loaded,
          profile: UserProfile.fromAuthUser(authUser),
          isSyncing: true,
        ),
        UserProfileState(
          status: UserProfileStatus.loaded,
          profile: UserProfile.fromAuthUser(authUser),
          isSyncing: false,
          syncErrorKey: ProfileSyncErrorKey.permissionDenied,
          syncErrorSequence: 1,
        ),
        UserProfileState(
          status: UserProfileStatus.loaded,
          profile: UserProfile.fromAuthUser(authUser),
          isSyncing: true,
          syncErrorKey: null,
          syncErrorSequence: 1,
        ),
        UserProfileState(
          status: UserProfileStatus.loaded,
          profile: UserProfile.fromAuthUser(authUser),
          isSyncing: false,
          syncErrorKey: ProfileSyncErrorKey.offlineFallback,
          syncErrorSequence: 2,
        ),
        UserProfileState(
          status: UserProfileStatus.loaded,
          profile: UserProfile.fromAuthUser(authUser),
          isSyncing: true,
          syncErrorKey: null,
          syncErrorSequence: 2,
        ),
        UserProfileState(
          status: UserProfileStatus.loaded,
          profile: UserProfile.fromAuthUser(authUser),
          isSyncing: false,
          syncErrorKey: ProfileSyncErrorKey.localStorageFailed,
          syncErrorSequence: 3,
        ),
      ],
    );
  });
}
