import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/features/auth/data/datasources/google_sign_in_client.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';

class _MockGoogleSignIn extends Mock implements GoogleSignIn {}

void main() {
  late _MockGoogleSignIn mockGoogleSignIn;
  late GoogleSignInClientImpl client;

  setUp(() {
    mockGoogleSignIn = _MockGoogleSignIn();
    client = GoogleSignInClientImpl(
      googleSignIn: mockGoogleSignIn,
      serverClientId: '  web-client-id  ',
    );
    when(() => mockGoogleSignIn.initialize(serverClientId: 'web-client-id'))
        .thenAnswer((_) async {});
    when(() => mockGoogleSignIn.supportsAuthenticate()).thenReturn(true);
  });

  group('GoogleSignInClientImpl exception mapping', () {
    test(
        'maps canceled to CancelledAuthException and interrupted to UnknownAuthException',
        () async {
      when(() => mockGoogleSignIn.authenticate()).thenThrow(
        const GoogleSignInException(code: GoogleSignInExceptionCode.canceled),
      );
      await expectLater(
        () => client.authenticate(),
        throwsA(isA<CancelledAuthException>()),
      );

      when(() => mockGoogleSignIn.authenticate()).thenThrow(
        const GoogleSignInException(
            code: GoogleSignInExceptionCode.interrupted),
      );
      await expectLater(
        () => client.authenticate(),
        throwsA(isA<UnknownAuthException>()),
      );
    });

    test('maps configuration/ui exceptions to ProviderUnavailableAuthException',
        () async {
      for (final GoogleSignInExceptionCode code in <GoogleSignInExceptionCode>[
        GoogleSignInExceptionCode.clientConfigurationError,
        GoogleSignInExceptionCode.providerConfigurationError,
        GoogleSignInExceptionCode.uiUnavailable,
      ]) {
        when(() => mockGoogleSignIn.authenticate()).thenThrow(
          GoogleSignInException(code: code),
        );
        await expectLater(
          () => client.authenticate(),
          throwsA(isA<ProviderUnavailableAuthException>()),
        );
      }
    });
  });
}
