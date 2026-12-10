import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/features/auth/data/datasources/firestore_user_dao.dart';
import 'package:wanderstay/features/auth/data/datasources/google_sign_in_client.dart';
import 'package:wanderstay/features/auth/data/mappers/firebase_user_mapper.dart';
import 'package:wanderstay/features/auth/data/models/user_profile_dto.dart';
import 'package:wanderstay/features/auth/data/repositories/firebase_auth_repository_impl.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_in_params.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_up_params.dart';
import 'package:wanderstay/features/auth/domain/entities/social_auth_types.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/rules/password_policy.dart';
import 'package:wanderstay/features/profile/domain/entities/user_profile.dart';
import 'package:wanderstay/features/profile/domain/repositories/user_profile_repository.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockUserCredential extends Mock implements UserCredential {}

class _MockUser extends Mock implements User {}

class _MockFirestoreUserDao extends Mock implements FirestoreUserDao {}

class _MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class _MockGoogleSignInClient extends Mock implements GoogleSignInClient {}

class _MockAdditionalUserInfo extends Mock implements AdditionalUserInfo {}

class _MockUserInfo extends Mock implements UserInfo {}

class _FakeAuthCredential extends Fake implements AuthCredential {}

class _MockUserProfileRepository extends Mock
    implements UserProfileRepository {}

void main() {
  late _MockFirebaseAuth mockAuth;
  late _MockUser mockUser;
  late _MockUserCredential mockCredential;
  late _MockFirestoreUserDao mockUserDao;
  late _MockGoogleSignInClient mockGoogleClient;
  late FirebaseAuthRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      const UserProfileDto(
        uid: 'u',
        displayName: 'n',
        email: 'e',
        emailVerified: false,
      ),
    );
    registerFallbackValue(_FakeAuthCredential());
    registerFallbackValue(
      const AuthUser(
        uid: 'u',
        email: 'e',
        displayName: 'n',
        emailVerified: false,
      ),
    );
  });

  setUp(() {
    mockAuth = _MockFirebaseAuth();
    mockUser = _MockUser();
    mockCredential = _MockUserCredential();
    mockUserDao = _MockFirestoreUserDao();
    mockGoogleClient = _MockGoogleSignInClient();
    repository = FirebaseAuthRepositoryImpl(
      mockAuth,
      userDao: mockUserDao,
      googleSignInClient: mockGoogleClient,
      googleCredentialBuilder: (String? idToken, String? accessToken) =>
          _FakeAuthCredential(),
    );

    when(() => mockUser.uid).thenReturn('uid-123');
    when(() => mockUser.email).thenReturn('alex@example.com');
    when(() => mockUser.displayName).thenReturn('Alex');
    when(() => mockUser.emailVerified).thenReturn(false);
    when(() => mockUser.photoURL).thenReturn(null);
    when(() => mockUser.providerData).thenReturn(const <UserInfo>[]);
    when(() => mockCredential.user).thenReturn(mockUser);
    when(() => mockAuth.currentUser).thenReturn(mockUser);
    when(() => mockUserDao.upsertUser(any())).thenAnswer((_) async {});
    when(() => mockGoogleClient.signOut()).thenAnswer((_) async {});
  });

  group('PasswordPolicy & SignUpParams', () {
    test('evaluates all 5 password rules accurately', () {
      final PasswordEvaluation weak = PasswordPolicy.evaluate('abc');
      expect(weak.hasMinLength, isFalse);
      expect(weak.hasLowercase, isTrue);
      expect(weak.hasUppercase, isFalse);
      expect(weak.hasDigit, isFalse);
      expect(weak.hasSpecialChar, isFalse);
      expect(weak.isValid, isFalse);

      final PasswordEvaluation strong = PasswordPolicy.evaluate('Abc12!');
      expect(strong.isValid, isTrue);
    });

    test('SignUpParams trims name, trims+lowercases email, hides password', () {
      final SignUpParams params = SignUpParams(
        name: '  Alex Rivera  ',
        email: '  Alex@Example.COM ',
        password: 'SecretPassword1!',
      );
      expect(params.name, 'Alex Rivera');
      expect(params.email, 'alex@example.com');
      expect(params.toString(), isNot(contains('SecretPassword1!')));
    });

    test(
        'SignInParams trims+lowercases email, preserves password, hides password',
        () {
      final SignInParams params = SignInParams(
        email: '  Alex@Example.COM ',
        password: ' Secret Password ',
      );
      expect(params.email, 'alex@example.com');
      expect(params.password, ' Secret Password ');
      expect(params.toString(), isNot(contains('Secret Password')));
    });
  });

  group('UserProfileDto & FirestoreUserDao', () {
    test('UserProfileDto parses defensibly and writes lowercase email', () {
      final UserProfileDto dto = UserProfileDto.fromJson(<String, dynamic>{
        'uid': 'uid-1',
        'displayName': null,
        'email': 'Test@Example.com',
        'emailVerified': true,
      });

      expect(dto.uid, 'uid-1');
      expect(dto.displayName, '');
      expect(dto.emailVerified, isTrue);

      final Map<String, dynamic> map = dto.toJson();
      expect(map['emailLowercase'], 'test@example.com');
      expect(map['uid'], 'uid-1');
    });

    test('FirestoreUserDao maps FirebaseException to AppFirestoreException',
        () async {
      final _MockFirebaseFirestore mockFs = _MockFirebaseFirestore();
      final FirestoreUserDao dao = FirestoreUserDao(mockFs);

      when(() => mockFs.collection(any())).thenThrow(FirebaseException(
          plugin: 'cloud_firestore', code: 'permission-denied'));

      await expectLater(
        () => dao.upsertUser(
          const UserProfileDto(
            uid: 'u1',
            displayName: 'Alex',
            email: 'a@b.com',
            emailVerified: false,
          ),
        ),
        throwsA(isA<FirestorePermissionDeniedException>()),
      );
    });
  });

  group('FirebaseUserMapper', () {
    test('maps nullable fields safely with empty string fallbacks', () {
      when(() => mockUser.email).thenReturn(null);
      when(() => mockUser.displayName).thenReturn(null);

      expect(
        FirebaseUserMapper.toDomain(mockUser),
        const AuthUser(
          uid: 'uid-123',
          email: '',
          displayName: '',
          emailVerified: false,
        ),
      );
      expect(FirebaseUserMapper.toDomain(null), isNull);
    });

    test('maps FirebaseAuthException codes to typed AuthException', () {
      expect(
        FirebaseUserMapper.mapException(
          FirebaseAuthException(code: 'wrong-password'),
        ),
        isA<InvalidCredentialsAuthException>(),
      );
      expect(
        FirebaseUserMapper.mapException(
          FirebaseAuthException(code: 'email-already-in-use'),
        ),
        isA<EmailAlreadyInUseAuthException>(),
      );
      expect(
        FirebaseUserMapper.mapException(
          FirebaseAuthException(code: 'operation-not-allowed'),
        ),
        isA<OperationNotAllowedAuthException>(),
      );
      expect(
        FirebaseUserMapper.mapException(
          FirebaseAuthException(code: 'too-many-requests'),
        ),
        isA<TooManyRequestsAuthException>(),
      );
      expect(
        FirebaseUserMapper.mapException(
          FirebaseAuthException(code: 'credential-already-in-use'),
        ),
        isA<CredentialAlreadyInUseAuthException>(),
      );
      expect(
        FirebaseUserMapper.mapException(
          FirebaseAuthException(code: 'provider-already-linked'),
        ),
        isA<CredentialAlreadyInUseAuthException>(),
      );
    });

    test('maps photoURL and distinct password/google providerData cleanly', () {
      final _MockUserInfo passwordInfo = _MockUserInfo();
      final _MockUserInfo googleInfo = _MockUserInfo();
      when(() => passwordInfo.providerId).thenReturn('password');
      when(() => googleInfo.providerId).thenReturn('google.com');
      when(() => mockUser.photoURL).thenReturn('https://img.example/a.jpg');
      when(() => mockUser.providerData)
          .thenReturn(<UserInfo>[passwordInfo, googleInfo, googleInfo]);

      final AuthUser? mapped = FirebaseUserMapper.toDomain(mockUser);
      expect(mapped?.photoUrl, 'https://img.example/a.jpg');
      expect(
        mapped?.providers,
        const <AuthProviderType>[
          AuthProviderType.password,
          AuthProviderType.google,
        ],
      );
    });
  });

  group('FirebaseAuthRepositoryImpl', () {
    test(
        'signUpWithEmail saves Firestore profile, sends verification, reloads, and tolerates email/firestore failures',
        () async {
      when(
        () => mockAuth.createUserWithEmailAndPassword(
          email: 'alex@example.com',
          password: 'Password1!',
        ),
      ).thenAnswer((_) async => mockCredential);
      when(() => mockUser.updateDisplayName('Alex')).thenAnswer((_) async {});
      when(() => mockUser.sendEmailVerification())
          .thenThrow(FirebaseAuthException(code: 'too-many-requests'));
      when(() => mockUser.reload()).thenAnswer((_) async {});
      when(() => mockUserDao.upsertUser(any()))
          .thenThrow(const FirestoreUnavailableException());

      final AuthUser result = await repository.signUpWithEmail(
        SignUpParams(
          name: ' Alex ',
          email: ' Alex@Example.com ',
          password: 'Password1!',
        ),
      );

      expect(result.uid, 'uid-123');
      expect(result.displayName, 'Alex');
      expect(result.emailVerified, isFalse);
      verify(() => mockUser.updateDisplayName('Alex')).called(1);
      verify(() => mockUserDao.upsertUser(any())).called(1);
      verify(() => mockUser.reload()).called(1);
    });

    test('signInWithEmail maps FirebaseAuthException to AuthException',
        () async {
      when(
        () => mockAuth.signInWithEmailAndPassword(
          email: 'alex@example.com',
          password: 'bad',
        ),
      ).thenThrow(FirebaseAuthException(code: 'invalid-credential'));

      await expectLater(
        () => repository.signInWithEmail(
          SignInParams(
            email: 'alex@example.com',
            password: 'bad',
          ),
        ),
        throwsA(isA<InvalidCredentialsAuthException>()),
      );
    });

    test('userChanges maps stream emissions to AuthUser', () async {
      final StreamController<User?> controller = StreamController<User?>();
      addTearDown(controller.close);
      when(() => mockAuth.userChanges()).thenAnswer((_) => controller.stream);

      expectLater(
        repository.userChanges,
        emitsInOrder(<AuthUser?>[
          null,
          const AuthUser(
            uid: 'uid-123',
            email: 'alex@example.com',
            displayName: 'Alex',
            emailVerified: false,
          ),
        ]),
      );

      controller.add(null);
      controller.add(mockUser);
    });

    test(
        'sendEmailVerification sets timestamp on success and restarts cooldown on too-many-requests',
        () async {
      DateTime now = DateTime(2026, 12, 9, 10, 0, 0);
      final FirebaseAuthRepositoryImpl timedRepo = FirebaseAuthRepositoryImpl(
        mockAuth,
        userDao: mockUserDao,
        now: () => now,
      );

      when(() => mockUser.sendEmailVerification()).thenAnswer((_) async {});
      await timedRepo.sendEmailVerification();
      expect(timedRepo.lastVerificationSentAt, now);

      now = now.add(const Duration(seconds: 10));
      when(() => mockUser.sendEmailVerification())
          .thenThrow(FirebaseAuthException(code: 'too-many-requests'));
      await expectLater(
        () => timedRepo.sendEmailVerification(),
        throwsA(isA<TooManyRequestsAuthException>()),
      );
      expect(timedRepo.lastVerificationSentAt, now);
    });

    test('reloadUser signs out and returns null on user-not-found', () async {
      when(() => mockUser.reload())
          .thenThrow(FirebaseAuthException(code: 'user-not-found'));
      when(() => mockAuth.signOut()).thenAnswer((_) async {});

      final AuthUser? refreshed = await repository.reloadUser();
      expect(refreshed, isNull);
      verify(() => mockAuth.signOut()).called(1);
    });

    test(
        'discardUnverifiedAccount deletes unverified user, skips verified user, and propagates requires-recent-login',
        () async {
      when(() => mockUser.reload()).thenAnswer((_) async {});
      when(() => mockUser.delete()).thenAnswer((_) async {});

      // Verified user is never deleted.
      when(() => mockUser.emailVerified).thenReturn(true);
      await repository.discardUnverifiedAccount();
      verifyNever(() => mockUser.delete());

      // Unverified user is deleted.
      when(() => mockUser.emailVerified).thenReturn(false);
      await repository.discardUnverifiedAccount();
      verify(() => mockUser.delete()).called(1);

      // Re-auth error maps to RequiresRecentLoginAuthException.
      when(() => mockUser.delete())
          .thenThrow(FirebaseAuthException(code: 'requires-recent-login'));
      await expectLater(
        () => repository.discardUnverifiedAccount(),
        throwsA(isA<RequiresRecentLoginAuthException>()),
      );
    });

    test(
        'sendPasswordResetEmail normalizes email, folds user-not-found into silent success, and restarts cooldown on rate limits',
        () async {
      DateTime now = DateTime(2026, 12, 9, 11, 0, 0);
      final FirebaseAuthRepositoryImpl timedRepo = FirebaseAuthRepositoryImpl(
        mockAuth,
        userDao: mockUserDao,
        now: () => now,
      );

      when(
        () => mockAuth.sendPasswordResetEmail(email: 'alex@example.com'),
      ).thenAnswer((_) async {});
      await timedRepo.sendPasswordResetEmail(' Alex@Example.COM ');
      expect(timedRepo.lastPasswordResetSentAt, now);

      // user-not-found must NOT leak existence via an error.
      now = now.add(const Duration(seconds: 70));
      when(
        () => mockAuth.sendPasswordResetEmail(email: 'missing@example.com'),
      ).thenThrow(FirebaseAuthException(code: 'user-not-found'));
      await timedRepo.sendPasswordResetEmail('missing@example.com');
      expect(timedRepo.lastPasswordResetSentAt, now);

      // too-many-requests restarts cooldown and surfaces TooManyRequestsAuthException.
      now = now.add(const Duration(seconds: 15));
      when(
        () => mockAuth.sendPasswordResetEmail(email: 'alex@example.com'),
      ).thenThrow(FirebaseAuthException(code: 'too-many-requests'));
      await expectLater(
        () => timedRepo.sendPasswordResetEmail('alex@example.com'),
        throwsA(isA<TooManyRequestsAuthException>()),
      );
      expect(timedRepo.lastPasswordResetSentAt, now);
    });

    test(
        'signInWithGoogle hydrates new Google user and writes Firestore only on first sign-in',
        () async {
      final _MockAdditionalUserInfo addInfo = _MockAdditionalUserInfo();
      final _MockUserInfo googleInfo = _MockUserInfo();
      when(() => googleInfo.providerId).thenReturn('google.com');
      when(() => mockUser.emailVerified).thenReturn(true);
      when(() => mockUser.displayName).thenReturn(null);
      when(() => mockUser.photoURL).thenReturn(null);
      when(() => mockUser.providerData).thenReturn(<UserInfo>[googleInfo]);
      when(() => mockUser.updateDisplayName('Alex Google'))
          .thenAnswer((_) async {});
      when(() => mockUser.updatePhotoURL('https://photo.example/a.png'))
          .thenAnswer((_) async {});
      when(() => mockUser.reload()).thenAnswer((_) async {});
      when(() => mockUserDao.getUserByUid('uid-123'))
          .thenAnswer((_) async => null);
      when(() => addInfo.isNewUser).thenReturn(true);
      when(() => mockCredential.additionalUserInfo).thenReturn(addInfo);

      when(() => mockGoogleClient.authenticate()).thenAnswer(
        (_) async => const GoogleSignInPayload(
          email: 'alex@example.com',
          displayName: 'Alex Google',
          photoUrl: 'https://photo.example/a.png',
          idToken: 'id-tok',
          accessToken: 'acc-tok',
        ),
      );
      when(() => mockAuth.signInWithCredential(any()))
          .thenAnswer((_) async => mockCredential);

      final SocialSignInResult res = await repository.signInWithGoogle();
      expect(res.isNewUser, isTrue);
      expect(res.user.providers, contains(AuthProviderType.google));
      verify(() => mockUser.updateDisplayName('Alex Google')).called(1);
      verify(() => mockUser.updatePhotoURL('https://photo.example/a.png'))
          .called(1);
      verify(() => mockUserDao.upsertUser(any())).called(1);
    });

    test(
        'signInWithGoogle for returning user does not overwrite Firestore profile',
        () async {
      final _MockAdditionalUserInfo addInfo = _MockAdditionalUserInfo();
      when(() => addInfo.isNewUser).thenReturn(false);
      when(() => mockCredential.additionalUserInfo).thenReturn(addInfo);
      when(() => mockUser.emailVerified).thenReturn(true);
      when(() => mockGoogleClient.authenticate()).thenAnswer(
        (_) async => const GoogleSignInPayload(
          email: 'alex@example.com',
          displayName: 'Alex',
          photoUrl: 'https://photo.example/new.png',
          idToken: 'id-tok',
        ),
      );
      when(() => mockAuth.signInWithCredential(any()))
          .thenAnswer((_) async => mockCredential);

      final SocialSignInResult res = await repository.signInWithGoogle();
      expect(res.isNewUser, isFalse);
      verifyNever(() => mockUserDao.getUserByUid(any()));
      verifyNever(() => mockUserDao.upsertUser(any()));
    });

    test(
        'signInWithGoogle stores PendingLink on account-exists and signInWithEmail links matching credential',
        () async {
      when(() => mockGoogleClient.authenticate()).thenAnswer(
        (_) async => const GoogleSignInPayload(
          email: 'Alex@Example.com',
          displayName: 'Alex',
          idToken: 'id-tok',
        ),
      );
      when(() => mockAuth.signInWithCredential(any())).thenThrow(
        FirebaseAuthException(
          code: 'account-exists-with-different-credential',
          email: 'Alex@Example.com',
        ),
      );

      await expectLater(
        () => repository.signInWithGoogle(),
        throwsA(isA<AccountExistsWithDifferentCredentialAuthException>()),
      );
      expect(
        repository.pendingLink,
        const PendingLink(
          email: 'alex@example.com',
          provider: AuthProviderType.google,
        ),
      );

      when(
        () => mockAuth.signInWithEmailAndPassword(
          email: 'alex@example.com',
          password: 'Password1!',
        ),
      ).thenAnswer((_) async => mockCredential);
      when(() => mockUser.linkWithCredential(any()))
          .thenAnswer((_) async => mockCredential);
      when(() => mockUser.reload()).thenAnswer((_) async {});

      await repository.signInWithEmail(
        SignInParams(email: 'alex@example.com', password: 'Password1!'),
      );
      verify(() => mockUser.linkWithCredential(any())).called(1);
      expect(repository.pendingLink, isNull);
      expect(repository.consumeLastLinkWarning(), isNull);
    });

    test(
        'signInWithEmail clears mismatched PendingLink and preserves login with warning if linkWithCredential hits credential-already-in-use',
        () async {
      when(() => mockGoogleClient.authenticate()).thenAnswer(
        (_) async => const GoogleSignInPayload(
          email: 'alex@example.com',
          idToken: 'id-tok',
        ),
      );
      when(() => mockAuth.signInWithCredential(any())).thenThrow(
        FirebaseAuthException(
          code: 'account-exists-with-different-credential',
          email: 'alex@example.com',
        ),
      );

      await expectLater(
        () => repository.signInWithGoogle(),
        throwsA(isA<AccountExistsWithDifferentCredentialAuthException>()),
      );

      // Case 1: credential-already-in-use sets warning, keeps user signed in.
      when(
        () => mockAuth.signInWithEmailAndPassword(
          email: 'alex@example.com',
          password: 'Password1!',
        ),
      ).thenAnswer((_) async => mockCredential);
      when(() => mockUser.linkWithCredential(any())).thenThrow(
        FirebaseAuthException(code: 'credential-already-in-use'),
      );

      await repository.signInWithEmail(
        SignInParams(email: 'alex@example.com', password: 'Password1!'),
      );
      expect(repository.pendingLink, isNull);
      expect(
        repository.consumeLastLinkWarning(),
        AuthErrorKey.credentialAlreadyInUse,
      );
      expect(repository.consumeLastLinkWarning(), isNull);

      // Case 2: different email clears pending link before signing in.
      clearInteractions(mockUser);
      await expectLater(
        () => repository.signInWithGoogle(),
        throwsA(isA<AccountExistsWithDifferentCredentialAuthException>()),
      );
      when(
        () => mockAuth.signInWithEmailAndPassword(
          email: 'other@example.com',
          password: 'Password1!',
        ),
      ).thenAnswer((_) async => mockCredential);
      await repository.signInWithEmail(
        SignInParams(email: 'other@example.com', password: 'Password1!'),
      );
      verifyNever(() => mockUser.linkWithCredential(any()));
      expect(repository.pendingLink, isNull);
    });

    test('signOut calls GoogleSignInClient.signOut and clears pending link',
        () async {
      when(() => mockGoogleClient.authenticate()).thenAnswer(
        (_) async => const GoogleSignInPayload(
          email: 'alex@example.com',
          idToken: 'id-tok',
        ),
      );
      when(() => mockAuth.signInWithCredential(any())).thenThrow(
        FirebaseAuthException(
          code: 'account-exists-with-different-credential',
          email: 'alex@example.com',
        ),
      );
      await expectLater(
        () => repository.signInWithGoogle(),
        throwsA(isA<AccountExistsWithDifferentCredentialAuthException>()),
      );
      expect(repository.pendingLink, isNotNull);

      when(() => mockAuth.signOut()).thenAnswer((_) async {});
      await repository.signOut();
      expect(repository.pendingLink, isNull);
      verify(() => mockGoogleClient.signOut()).called(1);
      verify(() => mockAuth.signOut()).called(1);
    });

    test(
        'delegates dual-DB sync on signUp/reload, deletes Firestore+SQLite on unverified discard, and clears SQLite only on signOut',
        () async {
      final _MockUserProfileRepository mockProfileRepo =
          _MockUserProfileRepository();
      final FirebaseAuthRepositoryImpl syncedRepo = FirebaseAuthRepositoryImpl(
        mockAuth,
        userDao: mockUserDao,
        userProfileRepository: mockProfileRepo,
      );

      when(() => mockProfileRepo.syncUserProfile(any())).thenAnswer(
        (Invocation inv) async =>
            UserProfile.fromAuthUser(inv.positionalArguments.first as AuthUser),
      );
      when(() => mockProfileRepo.deleteProfileData('uid-123'))
          .thenAnswer((_) async {});
      when(() => mockProfileRepo.clearLocalProfile()).thenAnswer((_) async {});
      when(
        () => mockAuth.createUserWithEmailAndPassword(
          email: 'alex@example.com',
          password: 'Password1!',
        ),
      ).thenAnswer((_) async => mockCredential);
      when(() => mockUser.updateDisplayName('Alex')).thenAnswer((_) async {});
      when(() => mockUser.sendEmailVerification()).thenAnswer((_) async {});
      when(() => mockUser.reload()).thenAnswer((_) async {});
      when(() => mockUser.delete()).thenAnswer((_) async {});
      when(() => mockAuth.signOut()).thenAnswer((_) async {});

      await syncedRepo.signUpWithEmail(
        SignUpParams(
          name: 'Alex',
          email: 'alex@example.com',
          password: 'Password1!',
        ),
      );
      verify(() => mockProfileRepo.syncUserProfile(any())).called(1);
      verifyNever(() => mockUserDao.upsertUser(any()));

      when(() => mockUser.emailVerified).thenReturn(true);
      await syncedRepo.reloadUser();
      verify(() => mockProfileRepo.syncUserProfile(any())).called(1);

      when(() => mockUser.emailVerified).thenReturn(false);
      await syncedRepo.discardUnverifiedAccount();
      verifyInOrder(<void Function()>[
        () => mockProfileRepo.deleteProfileData('uid-123'),
        () => mockUser.delete(),
      ]);

      await syncedRepo.signOut();
      verify(() => mockProfileRepo.clearLocalProfile()).called(1);
      verifyNever(() => mockProfileRepo.deleteProfileData(any()));
    });
  });
}
