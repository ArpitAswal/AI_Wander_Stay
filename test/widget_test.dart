import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wanderstay/app.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  tearDown(() async {
    await Injection.getIt.reset();
  });

  testWidgets('WanderStayApp builds initial route smoke test', (
    WidgetTester tester,
  ) async {
    final _MockAuthRepository mockAuth = _MockAuthRepository();
    final StreamController<AuthUser?> userController =
        StreamController<AuthUser?>.broadcast();
    addTearDown(userController.close);

    when(() => mockAuth.currentUser).thenReturn(null);
    when(() => mockAuth.userChanges).thenAnswer((_) => userController.stream);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    await Injection.init(authRepository: mockAuth);

    await tester.pumpWidget(const WanderStayApp());
    await tester.pump(
      const Duration(seconds: AppConstants.splashDurationSeconds),
    );
    await tester.pumpAndSettle();

    expect(find.text('Find stays that fit the trip'), findsOneWidget);
  });
}
