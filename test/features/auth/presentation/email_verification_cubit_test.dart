import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/email_verification_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/email_verification_state.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockPreferencesService extends Mock implements PreferencesService {}

void main() {
  late _MockAuthRepository mockAuth;
  late _MockPreferencesService mockPrefs;
  late StreamController<AuthUser?> userController;
  late SessionCubit sessionCubit;
  late DateTime currentTime;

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
    currentTime = DateTime(2026, 12, 9, 10, 0, 0);
    mockAuth = _MockAuthRepository();
    mockPrefs = _MockPreferencesService();
    userController = StreamController<AuthUser?>.broadcast();

    when(() => mockAuth.userChanges).thenAnswer((_) => userController.stream);
    when(() => mockAuth.currentUser).thenReturn(unverifiedUser);
    when(() => mockAuth.lastVerificationSentAt).thenReturn(null);
    when(() => mockAuth.setLanguageCode(any())).thenAnswer((_) async {});
    when(() => mockAuth.signOut()).thenAnswer((_) async {});
    when(() => mockPrefs.isOnboardingCompleted).thenReturn(true);
    when(() => mockPrefs.setRememberMe(any())).thenAnswer((_) async => true);
    when(() => mockPrefs.setRememberedEmail(any()))
        .thenAnswer((_) async => true);

    sessionCubit = SessionCubit(mockAuth, mockPrefs);
  });

  tearDown(() async {
    await sessionCubit.close();
    await userController.close();
  });

  group('EmailVerificationCubit', () {
    test('initializes cooldown and prominent hint from repository timestamp',
        () {
      when(() => mockAuth.lastVerificationSentAt)
          .thenReturn(currentTime.subtract(const Duration(seconds: 18)));

      final EmailVerificationCubit cubit = EmailVerificationCubit(
        mockAuth,
        sessionCubit,
        now: () => currentTime,
      );
      addTearDown(cubit.close);

      expect(cubit.state.email, 'alex@example.com');
      expect(cubit.state.cooldownRemainingSeconds, 42);
      expect(cubit.state.showProminentHelpHint, isFalse);
      expect(cubit.state.canResend, isFalse);

      // Simulate 3+ minutes elapsed on resume.
      currentTime = currentTime.add(const Duration(minutes: 3));
      cubit.onAppResumed();
      expect(cubit.state.cooldownRemainingSeconds, 0);
      expect(cubit.state.showProminentHelpHint, isTrue);
      expect(cubit.state.canResend, isTrue);
    });

    blocTest<EmailVerificationCubit, EmailVerificationState>(
      'checkVerified emits notVerifiedYet warning when email is still unverified',
      build: () {
        when(() => mockAuth.reloadUser())
            .thenAnswer((_) async => unverifiedUser);
        return EmailVerificationCubit(
          mockAuth,
          sessionCubit,
          now: () => currentTime,
        );
      },
      act: (EmailVerificationCubit cubit) => cubit.checkVerified(),
      expect: () => <EmailVerificationState>[
        const EmailVerificationState(
          email: 'alex@example.com',
          status: EmailVerificationStatus.checking,
        ),
        const EmailVerificationState(
          email: 'alex@example.com',
          status: EmailVerificationStatus.idle,
          noticeKind: EmailVerificationNoticeKind.notVerifiedYet,
          noticeType: EmailVerificationNoticeType.warning,
          noticeSequence: 1,
        ),
      ],
    );

    blocTest<EmailVerificationCubit, EmailVerificationState>(
      'checkVerified triggers verified SessionCubit state without error notice',
      build: () {
        when(() => mockAuth.reloadUser()).thenAnswer((_) async => verifiedUser);
        return EmailVerificationCubit(
          mockAuth,
          sessionCubit,
          now: () => currentTime,
        );
      },
      act: (EmailVerificationCubit cubit) => cubit.checkVerified(),
      expect: () => <EmailVerificationState>[
        const EmailVerificationState(
          email: 'alex@example.com',
          status: EmailVerificationStatus.checking,
        ),
        const EmailVerificationState(
          email: 'alex@example.com',
          status: EmailVerificationStatus.idle,
        ),
      ],
      verify: (_) {
        expect(sessionCubit.state.isVerified, isTrue);
      },
    );

    blocTest<EmailVerificationCubit, EmailVerificationState>(
      'resendEmail sets language code, sends link, starts 60s cooldown, and emits sent notice',
      build: () {
        when(() => mockAuth.sendEmailVerification()).thenAnswer((_) async {
          when(() => mockAuth.lastVerificationSentAt).thenReturn(currentTime);
        });
        return EmailVerificationCubit(
          mockAuth,
          sessionCubit,
          now: () => currentTime,
        );
      },
      act: (EmailVerificationCubit cubit) =>
          cubit.resendEmail(languageCode: 'hi'),
      expect: () => <EmailVerificationState>[
        const EmailVerificationState(
          email: 'alex@example.com',
          status: EmailVerificationStatus.resending,
        ),
        const EmailVerificationState(
          email: 'alex@example.com',
          status: EmailVerificationStatus.idle,
          cooldownRemainingSeconds: 60,
        ),
        const EmailVerificationState(
          email: 'alex@example.com',
          status: EmailVerificationStatus.idle,
          cooldownRemainingSeconds: 60,
          noticeKind: EmailVerificationNoticeKind.sent,
          noticeType: EmailVerificationNoticeType.info,
          noticeSequence: 1,
        ),
      ],
      verify: (_) {
        verify(() => mockAuth.setLanguageCode('hi')).called(1);
        verify(() => mockAuth.sendEmailVerification()).called(1);
      },
    );

    blocTest<EmailVerificationCubit, EmailVerificationState>(
      'resendEmail restarts cooldown and shows error on tooManyRequests',
      build: () {
        when(() => mockAuth.sendEmailVerification()).thenAnswer((_) async {
          when(() => mockAuth.lastVerificationSentAt).thenReturn(currentTime);
          throw const TooManyRequestsAuthException();
        });
        return EmailVerificationCubit(
          mockAuth,
          sessionCubit,
          now: () => currentTime,
        );
      },
      act: (EmailVerificationCubit cubit) => cubit.resendEmail(),
      expect: () => <EmailVerificationState>[
        const EmailVerificationState(
          email: 'alex@example.com',
          status: EmailVerificationStatus.resending,
        ),
        const EmailVerificationState(
          email: 'alex@example.com',
          status: EmailVerificationStatus.idle,
          cooldownRemainingSeconds: 60,
        ),
        const EmailVerificationState(
          email: 'alex@example.com',
          status: EmailVerificationStatus.idle,
          cooldownRemainingSeconds: 60,
          noticeKind: EmailVerificationNoticeKind.tooManyRequests,
          noticeType: EmailVerificationNoticeType.error,
          noticeSequence: 1,
        ),
      ],
    );

    test('onAppResumed silently checks verification and swallows errors',
        () async {
      when(() => mockAuth.reloadUser()).thenThrow(const NetworkAuthException());
      final EmailVerificationCubit cubit = EmailVerificationCubit(
        mockAuth,
        sessionCubit,
        now: () => currentTime,
      );
      addTearDown(cubit.close);

      await cubit.onAppResumed();
      expect(cubit.state.noticeKind, isNull);

      when(() => mockAuth.reloadUser()).thenAnswer((_) async => verifiedUser);
      await cubit.onAppResumed();
      expect(sessionCubit.state.isVerified, isTrue);
    });

    test('discardAccountForDifferentEmail delegates to SessionCubit safely',
        () async {
      when(() => mockAuth.reloadUser()).thenAnswer((_) async => unverifiedUser);
      when(() => mockAuth.discardUnverifiedAccount()).thenAnswer((_) async {});

      final EmailVerificationCubit cubit = EmailVerificationCubit(
        mockAuth,
        sessionCubit,
        now: () => currentTime,
      );
      addTearDown(cubit.close);

      final DiscardAccountOutcome? outcome =
          await cubit.discardAccountForDifferentEmail();
      expect(outcome, DiscardAccountOutcome.discarded);
      expect(sessionCubit.state.isGuest, isTrue);
    });
  });
}
