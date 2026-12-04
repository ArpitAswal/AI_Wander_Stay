import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wanderstay/app.dart';
import 'package:wanderstay/core/di/injection.dart';

void main() {
  testWidgets('WanderStayApp builds initial route smoke test', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await Injection.init();

    await tester.pumpWidget(const WanderStayApp());
    await tester.pumpAndSettle();

    expect(find.text('Onboarding'), findsOneWidget);
  });
}
