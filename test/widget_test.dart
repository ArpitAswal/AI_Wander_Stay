import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wander_stay/core/services/storage_service.dart';
import 'package:wander_stay/features/auth/data/repositoryImpl/auth_repository_impl.dart';
import 'package:wander_stay/main.dart';

void main() {
  testWidgets('App initialization smoke test', (WidgetTester tester) async {
    // Initialize mock values for SharedPreferences
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    // Create required service instances for MyApp
    final localStorageService = LocalStorageService(prefs);
    final authRepository = AuthRepositoryImpl();

    // Build the app and trigger a frame with required parameters
    await tester.pumpWidget(
      MyApp(
        localStorageService: localStorageService,
        authRepository: authRepository,
      ),
    );
  });
}
