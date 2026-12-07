import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/router/session_refresh_listenable.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_state.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockPreferencesService extends Mock implements PreferencesService {}

void main() {
  late _MockAuthRepository mockAuth;
  late _MockPreferencesService mockPrefs;
  late StreamController<AuthUser?> userController;

  const AuthUser unverifiedUser = AuthUser(
    uid: 'u1',
    email: 'alex@example.com',
    displayName: 'Alex',
    emailVerified: false,
  );
  const AuthUser verifiedUser = AuthUser(
    uid: 'u1',
    email: 'alex@example.com',
    displayName: 'Alex',
    emailVerified: true,
  );

  setUp(() {
    mockAuth = _MockAuthRepository();
    mockPrefs = _MockPreferencesService();
    userController = StreamController<AuthUser?>.broadcast();

    when(() => mockAuth.userChanges).thenAnswer((_) => userController.stream);
    when(() => mockAuth.currentUser).thenReturn(null);
    when(() => mockAuth.signOut()).thenAnswer((_) async {});
    when(() => mockPrefs.isOnboardingCompleted).thenReturn(true);
  });

  tearDown(() async {
    await userController.close();
  });

  group('SessionCubit', () {
    test('initial state is guest when currentUser is null', () {
      final SessionCubit cubit = SessionCubit(mockAuth, mockPrefs);
      addTearDown(cubit.close);

      expect(cubit.state, const SessionState(tier: AuthTier.guest));
    });

    blocTest<SessionCubit, SessionState>(
      'stream emissions transition guest -> unverified -> verified -> guest',
      build: () => SessionCubit(mockAuth, mockPrefs),
      act: (SessionCubit cubit) {
        userController.add(unverifiedUser);
        userController.add(verifiedUser);
        userController.add(null);
      },
      expect: () => <SessionState>[
        const SessionState(tier: AuthTier.unverified, user: unverifiedUser),
        const SessionState(tier: AuthTier.verified, user: verifiedUser),
        const SessionState(tier: AuthTier.guest),
      ],
    );

    test('bootstrap reconciles stale session when onboarding is incomplete',
        () async {
      when(() => mockPrefs.isOnboardingCompleted).thenReturn(false);
      when(() => mockAuth.currentUser).thenReturn(verifiedUser);

      final SessionCubit cubit = SessionCubit(mockAuth, mockPrefs);
      addTearDown(cubit.close);

      await cubit.bootstrap(timeout: const Duration(milliseconds: 20));

      verify(() => mockAuth.signOut()).called(1);
      expect(cubit.state.tier, AuthTier.guest);
    });

    test('refreshUser emits verified after reloadUser updates emailVerified',
        () async {
      when(() => mockAuth.currentUser).thenReturn(unverifiedUser);
      when(() => mockAuth.reloadUser()).thenAnswer((_) async => verifiedUser);

      final SessionCubit cubit = SessionCubit(mockAuth, mockPrefs);
      addTearDown(cubit.close);

      expect(cubit.state.tier, AuthTier.unverified);
      await cubit.refreshUser();
      expect(cubit.state.tier, AuthTier.verified);
    });

    test('SessionRefreshListenable notifies only on distinct (tier, uid)',
        () async {
      final SessionCubit cubit = SessionCubit(mockAuth, mockPrefs);
      final SessionRefreshListenable listenable =
          SessionRefreshListenable(cubit);
      addTearDown(() async {
        listenable.dispose();
        await cubit.close();
      });

      int notifications = 0;
      listenable.addListener(() => notifications++);

      userController.add(unverifiedUser);
      await Future<void>.delayed(Duration.zero);
      expect(notifications, 1);

      // Same tier and uid (only displayName changed) -> no duplicate notify.
      userController.add(unverifiedUser.copyWith(displayName: 'Alex B'));
      await Future<void>.delayed(Duration.zero);
      expect(notifications, 1);

      userController.add(verifiedUser);
      await Future<void>.delayed(Duration.zero);
      expect(notifications, 2);
    });
  });
}
