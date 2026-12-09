import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_up_params.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_up_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_up_state.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockPreferencesService extends Mock implements PreferencesService {}

void main() {
  late _MockAuthRepository mockAuth;
  late _MockPreferencesService mockPrefs;
  late StreamController<AuthUser?> userController;
  late SessionCubit sessionCubit;

  final SignUpParams params = SignUpParams(
    name: 'Alex',
    email: 'alex@example.com',
    password: 'Password1!',
  );

  const AuthUser unverifiedUser = AuthUser(
    uid: 'u1',
    email: 'alex@example.com',
    displayName: 'Alex',
    emailVerified: false,
  );

  setUpAll(() {
    registerFallbackValue(params);
  });

  setUp(() {
    mockAuth = _MockAuthRepository();
    mockPrefs = _MockPreferencesService();
    userController = StreamController<AuthUser?>.broadcast();

    when(() => mockAuth.userChanges).thenAnswer((_) => userController.stream);
    when(() => mockAuth.currentUser).thenReturn(null);
    when(() => mockPrefs.isOnboardingCompleted).thenReturn(true);

    sessionCubit = SessionCubit(mockAuth, mockPrefs);
  });

  tearDown(() async {
    await sessionCubit.close();
    await userController.close();
  });

  group('SignUpCubit', () {
    blocTest<SignUpCubit, SignUpState>(
      'emits submitting -> success and holds intermediate userChanges emissions during sign-up',
      build: () {
        when(() => mockAuth.signUpWithEmail(any())).thenAnswer((_) async {
          // Simulate premature Firebase emission before displayName finishes.
          userController.add(unverifiedUser.copyWith(displayName: ''));
          return unverifiedUser;
        });
        return SignUpCubit(mockAuth, sessionCubit);
      },
      act: (SignUpCubit cubit) => cubit.submit(params),
      expect: () => const <SignUpState>[
        SignUpState(status: SignUpStatus.submitting),
        SignUpState(status: SignUpStatus.success),
      ],
      verify: (_) {
        expect(sessionCubit.state.tier, AuthTier.unverified);
        expect(sessionCubit.state.user?.displayName, 'Alex');
      },
    );

    blocTest<SignUpCubit, SignUpState>(
      'maps EmailAlreadyInUseAuthException to bannerMessage + isEmailInUse',
      build: () {
        when(() => mockAuth.signUpWithEmail(any()))
            .thenThrow(const EmailAlreadyInUseAuthException());
        return SignUpCubit(mockAuth, sessionCubit);
      },
      act: (SignUpCubit cubit) => cubit.submit(params),
      expect: () => const <SignUpState>[
        SignUpState(status: SignUpStatus.submitting),
        SignUpState(
          status: SignUpStatus.failure,
          bannerMessage:
              'An account already exists with this email. Try to log in.',
          isEmailInUse: true,
        ),
      ],
    );

    blocTest<SignUpCubit, SignUpState>(
      'maps WeakPasswordAuthException to passwordError',
      build: () {
        when(() => mockAuth.signUpWithEmail(any()))
            .thenThrow(const WeakPasswordAuthException());
        return SignUpCubit(mockAuth, sessionCubit);
      },
      act: (SignUpCubit cubit) => cubit.submit(params),
      expect: () => const <SignUpState>[
        SignUpState(status: SignUpStatus.submitting),
        SignUpState(
          status: SignUpStatus.failure,
          passwordError: 'Please choose a stronger password.',
        ),
      ],
    );

    blocTest<SignUpCubit, SignUpState>(
      'maps NetworkAuthException to retryable bannerMessage',
      build: () {
        when(() => mockAuth.signUpWithEmail(any()))
            .thenThrow(const NetworkAuthException());
        return SignUpCubit(mockAuth, sessionCubit);
      },
      act: (SignUpCubit cubit) => cubit.submit(params),
      expect: () => const <SignUpState>[
        SignUpState(status: SignUpStatus.submitting),
        SignUpState(
          status: SignUpStatus.failure,
          bannerMessage: 'Network error. Check your connection and try again.',
          isRetryable: true,
        ),
      ],
    );

    blocTest<SignUpCubit, SignUpState>(
      'maps OperationNotAllowedAuthException to bannerMessage',
      build: () {
        when(() => mockAuth.signUpWithEmail(any()))
            .thenThrow(const OperationNotAllowedAuthException());
        return SignUpCubit(mockAuth, sessionCubit);
      },
      act: (SignUpCubit cubit) => cubit.submit(params),
      expect: () => const <SignUpState>[
        SignUpState(status: SignUpStatus.submitting),
        SignUpState(
          status: SignUpStatus.failure,
          bannerMessage: 'This sign-in method is currently unavailable.',
        ),
      ],
    );
  });
}
