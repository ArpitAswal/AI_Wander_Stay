import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/forgot_password_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/forgot_password_state.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository mockAuth;
  late DateTime currentTime;

  setUp(() {
    currentTime = DateTime(2026, 12, 9, 11, 30, 0);
    mockAuth = _MockAuthRepository();
    when(() => mockAuth.lastPasswordResetSentAt).thenReturn(null);
    when(() => mockAuth.setLanguageCode(any())).thenAnswer((_) async {});
  });

  group('ForgotPasswordCubit', () {
    test('restores active cooldown from repository timestamp on re-entry', () {
      when(() => mockAuth.lastPasswordResetSentAt)
          .thenReturn(currentTime.subtract(const Duration(seconds: 18)));

      final ForgotPasswordCubit cubit = ForgotPasswordCubit(
        mockAuth,
        now: () => currentTime,
      );
      addTearDown(cubit.close);

      expect(cubit.state.cooldownRemainingSeconds, 42);
      expect(cubit.state.canSend, isFalse);

      currentTime = currentTime.add(const Duration(seconds: 42));
      cubit.onAppResumed();
      expect(cubit.state.cooldownRemainingSeconds, 0);
      expect(cubit.state.canSend, isTrue);
    });

    blocTest<ForgotPasswordCubit, ForgotPasswordState>(
      'submit normalizes email, sets language, starts 60s cooldown, and enters sent state',
      build: () {
        when(
          () => mockAuth.sendPasswordResetEmail('alex@example.com'),
        ).thenAnswer((_) async {
          when(() => mockAuth.lastPasswordResetSentAt).thenReturn(currentTime);
        });
        return ForgotPasswordCubit(mockAuth, now: () => currentTime);
      },
      act: (ForgotPasswordCubit cubit) => cubit.submit(
        ' Alex@Example.COM ',
        languageCode: 'hi',
      ),
      expect: () => <ForgotPasswordState>[
        const ForgotPasswordState(
          status: ForgotPasswordStatus.submitting,
          submittedEmail: 'alex@example.com',
        ),
        const ForgotPasswordState(
          status: ForgotPasswordStatus.sent,
          submittedEmail: 'alex@example.com',
          cooldownRemainingSeconds: 60,
          sentNoticeSequence: 0,
        ),
      ],
      verify: (_) {
        verify(() => mockAuth.setLanguageCode('hi')).called(1);
        verify(() => mockAuth.sendPasswordResetEmail('alex@example.com'))
            .called(1);
      },
    );

    blocTest<ForgotPasswordCubit, ForgotPasswordState>(
      'submit maps invalidEmail to inline error and keeps request state',
      build: () {
        when(
          () => mockAuth.sendPasswordResetEmail('bad@example.com'),
        ).thenThrow(const InvalidEmailAuthException());
        return ForgotPasswordCubit(mockAuth, now: () => currentTime);
      },
      act: (ForgotPasswordCubit cubit) => cubit.submit('bad@example.com'),
      expect: () => <ForgotPasswordState>[
        const ForgotPasswordState(
          status: ForgotPasswordStatus.submitting,
          submittedEmail: 'bad@example.com',
        ),
        const ForgotPasswordState(
          status: ForgotPasswordStatus.failure,
          submittedEmail: 'bad@example.com',
          emailError: 'Enter a valid email address.',
        ),
      ],
    );

    blocTest<ForgotPasswordCubit, ForgotPasswordState>(
      'submit maps tooManyRequests to banner and restarts cooldown',
      build: () {
        when(
          () => mockAuth.sendPasswordResetEmail('alex@example.com'),
        ).thenAnswer((_) async {
          when(() => mockAuth.lastPasswordResetSentAt).thenReturn(currentTime);
          throw const TooManyRequestsAuthException();
        });
        return ForgotPasswordCubit(mockAuth, now: () => currentTime);
      },
      act: (ForgotPasswordCubit cubit) => cubit.submit('alex@example.com'),
      expect: () => <ForgotPasswordState>[
        const ForgotPasswordState(
          status: ForgotPasswordStatus.submitting,
          submittedEmail: 'alex@example.com',
        ),
        const ForgotPasswordState(
          status: ForgotPasswordStatus.failure,
          submittedEmail: 'alex@example.com',
          cooldownRemainingSeconds: 60,
          bannerKind: ForgotPasswordBannerKind.tooManyRequests,
          isRetryable: false,
        ),
      ],
    );

    test(
        'tryDifferentEmail switches to idle while keeping cooldown in place, and resend increments sentNoticeSequence',
        () async {
      when(
        () => mockAuth.sendPasswordResetEmail('alex@example.com'),
      ).thenAnswer((_) async {
        when(() => mockAuth.lastPasswordResetSentAt).thenReturn(currentTime);
      });

      final ForgotPasswordCubit cubit = ForgotPasswordCubit(
        mockAuth,
        now: () => currentTime,
      );
      addTearDown(cubit.close);

      await cubit.submit('alex@example.com');
      expect(cubit.state.isSuccessView, isTrue);
      expect(cubit.state.cooldownRemainingSeconds, 60);

      // Switching back preserves the active cooldown.
      cubit.tryDifferentEmail();
      expect(cubit.state.status, ForgotPasswordStatus.idle);
      expect(cubit.state.cooldownRemainingSeconds, 60);
      expect(cubit.state.canSend, isFalse);

      // After 60 seconds, submit and resend work cleanly.
      currentTime = currentTime.add(const Duration(seconds: 60));
      cubit.onAppResumed();
      expect(cubit.state.canSend, isTrue);

      await cubit.submit('alex@example.com');
      currentTime = currentTime.add(const Duration(seconds: 60));
      cubit.onAppResumed();

      await cubit.resend();
      expect(cubit.state.sentNoticeSequence, 1);
      expect(cubit.state.cooldownRemainingSeconds, 60);
    });
  });
}
