# Common Testing Strategy & Standards

## 1. Testing Philosophy & Coverage Target
- Test **observable behavior, state transitions, and resilience contracts**, not private implementation details.
- **Coverage Target**: 80%+ line/branch coverage for domain entities/use cases, `DTO`/`DAO` mappers (especially null/malformed JSON fallbacks), repositories, and `BLoC`/`Cubit` classes. Run with:
  ```bash
  flutter test --coverage
  genhtml coverage/lcov.info -o coverage/html
  ```
- High coverage target (95–100%) for authentication guards, search/filter state transitions, error mapping (`ApiException`), and booking calculations.
- Pragmatic exemptions for thin declarative UI wrappers and `get_it` registration glue.

## 2. Test Pyramid (Using `bloc_test` + `mocktail`)
1. **Unit & BLoC Tests (~70%)**:
   - Use **`bloc_test`** (`blocTest<MyBloc, MyState>(...)`) to verify `expect` state sequences (`Loading → Loaded / Error`), debounce behavior, and `Equatable` equality.
   - Use **`mocktail`** (`class MockRepo extends Mock implements Repo {}`) to mock repositories, `DioClient`, `PreferencesService`, and `SecureStorageService` without code generation.
   - Test `BaseDto` / `BaseDao` parsing with missing, null, and malformed payload fixtures to prove crash-proof defaults.
2. **Widget / Component Tests (~20%)**:
   - Test loading, empty, error, and populated UI states plus user interactions.
   - Wrap widgets under test with `BlocProvider<T>.value(value: mockBloc, child: MaterialApp(theme: AppTheme.light, ...))` (register `AppGlassTheme` via `AppTheme` so `context.glassTheme` resolves).
3. **Integration / End-to-End Flows (~10%)**:
   - Verify multi-screen flows (`GoRouter` navigation, onboarding/auth redirects, search → detail) with mocked network/storage dependencies.

## 3. Mocking Network, Storage & Firebase
- **Dio / Network**: Mock `DioClient` or repository interfaces via `mocktail` (or inject a mock `HttpClientAdapter`). Never perform live RapidAPI calls in tests.
- **Storage**: Mock `PreferencesService` and `SecureStorageService` (or use `SharedPreferences.setMockInitialValues({})` in unit/widget tests).
- **Firebase**: Mock repository/auth wrappers via `mocktail` — never call live Firebase in unit or widget tests.

## 4. Determinism
- Zero arbitrary `sleep` or wall-clock dependencies in tests — inject `DateTime` clocks or `Duration` overrides when testing debouncing/dates.
- Follow **Arrange → Act → Assert** (Given / When / Then).
