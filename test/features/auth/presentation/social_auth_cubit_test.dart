import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/entities/social_auth_types.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_state.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockPreferencesService extends Mock implements PreferencesService {}

void main() {
  late _MockAuthRepository mockAuth;
  late _MockPreferencesService mockPrefs;
  late StreamController<AuthUser?> userController;
  late SessionCubit sessionCubit;

  const AuthUser googleUser = AuthUser(
    uid: 'g-1',
    email: 'alex@gmail.com',
    displayName: 'Alex Morgan',
    emailVerified: true,
    photoUrl: 'https://photo.example/a.jpg',
    providers: <AuthProviderType>[AuthProviderType.google],
  );

  setUp(() {
    mockAuth = _MockAuthRepository();
    mockPrefs = _MockPreferencesService();
    userController = StreamController<AuthUser?>.broadcast();

    when(() => mockAuth.userChanges).thenAnswer((_) => userController.stream);
    when(() => mockAuth.currentUser).thenReturn(null);
    when(() => mockAuth.pendingLink).thenReturn(null);
    when(() => mockPrefs.isOnboardingCompleted).thenReturn(true);

    sessionCubit = SessionCubit(mockAuth, mockPrefs);
  });

  tearDown(() async {
    await sessionCubit.close();
    await userController.close();
  });

  group('SocialAuthCubit', () {
    blocTest<SocialAuthCubit, SocialAuthState>(
      'emits signingIn -> idle when Google sign-in succeeds',
      build: () {
        when(() => mockAuth.signInWithGoogle()).thenAnswer(
          (_) async => const SocialSignInResult(
            user: googleUser,
            isNewUser: true,
          ),
        );
        return SocialAuthCubit(mockAuth, sessionCubit);
      },
      act: (SocialAuthCubit cubit) => cubit.signInWithGoogle(),
      expect: () => const <SocialAuthState>[
        SocialAuthState(status: SocialAuthStatus.signingIn),
        SocialAuthState(status: SocialAuthStatus.idle),
      ],
    );

    blocTest<SocialAuthCubit, SocialAuthState>(
      'resets quietly to idle without banner when picker is cancelled',
      build: () {
        when(() => mockAuth.signInWithGoogle())
            .thenThrow(const CancelledAuthException());
        return SocialAuthCubit(mockAuth, sessionCubit);
      },
      act: (SocialAuthCubit cubit) => cubit.signInWithGoogle(),
      expect: () => const <SocialAuthState>[
        SocialAuthState(status: SocialAuthStatus.signingIn),
        SocialAuthState(status: SocialAuthStatus.idle),
      ],
    );

    blocTest<SocialAuthCubit, SocialAuthState>(
      'emits accountExists with pending email and resets cleanly when cleared',
      build: () {
        when(() => mockAuth.pendingLink).thenReturn(
          const PendingLink(
            email: 'alex@example.com',
            provider: AuthProviderType.google,
          ),
        );
        when(() => mockAuth.signInWithGoogle()).thenThrow(
          const AccountExistsWithDifferentCredentialAuthException(),
        );
        return SocialAuthCubit(mockAuth, sessionCubit);
      },
      act: (SocialAuthCubit cubit) async {
        await cubit.signInWithGoogle();
        cubit.clearAccountExistsNavigation();
      },
      expect: () => const <SocialAuthState>[
        SocialAuthState(status: SocialAuthStatus.signingIn),
        SocialAuthState(
          status: SocialAuthStatus.accountExists,
          pendingEmail: 'alex@example.com',
        ),
        SocialAuthState(status: SocialAuthStatus.idle),
      ],
    );

    blocTest<SocialAuthCubit, SocialAuthState>(
      'emits retryable failure on NetworkAuthException',
      build: () {
        when(() => mockAuth.signInWithGoogle())
            .thenThrow(const NetworkAuthException());
        return SocialAuthCubit(mockAuth, sessionCubit);
      },
      act: (SocialAuthCubit cubit) => cubit.signInWithGoogle(),
      expect: () => const <SocialAuthState>[
        SocialAuthState(status: SocialAuthStatus.signingIn),
        SocialAuthState(
          status: SocialAuthStatus.failure,
          bannerErrorKey: AuthErrorKey.network,
          isRetryable: true,
        ),
      ],
    );

    blocTest<SocialAuthCubit, SocialAuthState>(
      'emits disabled account failure on UserDisabledAuthException',
      build: () {
        when(() => mockAuth.signInWithGoogle())
            .thenThrow(const UserDisabledAuthException());
        return SocialAuthCubit(mockAuth, sessionCubit);
      },
      act: (SocialAuthCubit cubit) => cubit.signInWithGoogle(),
      expect: () => const <SocialAuthState>[
        SocialAuthState(status: SocialAuthStatus.signingIn),
        SocialAuthState(
          status: SocialAuthStatus.failure,
          bannerErrorKey: AuthErrorKey.userDisabled,
          isAccountDisabled: true,
        ),
      ],
    );

    test('ignores duplicate signInWithGoogle call while signingIn is active',
        () async {
      final Completer<SocialSignInResult> completer =
          Completer<SocialSignInResult>();
      when(() => mockAuth.signInWithGoogle())
          .thenAnswer((_) => completer.future);
      final SocialAuthCubit cubit = SocialAuthCubit(mockAuth, sessionCubit);
      addTearDown(cubit.close);

      final Future<bool> first = cubit.signInWithGoogle();
      final bool secondResult = await cubit.signInWithGoogle();
      expect(secondResult, isFalse);

      completer.complete(
        const SocialSignInResult(user: googleUser, isNewUser: false),
      );
      expect(await first, isTrue);
      verify(() => mockAuth.signInWithGoogle()).called(1);
    });
  });
}
