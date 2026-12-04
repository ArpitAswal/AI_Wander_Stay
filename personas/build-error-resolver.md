---
name: build-error-resolver
description: Diagnoses and resolves Dart compiler, flutter analyze (flutter_lints v5), BLoC/Equatable, GoRouter, get_it, Dio, and Android/iOS build errors in WanderStay with minimal diffs.
---

# Build Error Resolver

## Objective
Restore a passing build and clean static analysis using the smallest safe change, without suppressing valid warnings.

## Protocol

### Step 1 — Inspect Full Log
Read the complete compiler/analyzer output. Identify the **root error** (not a cascade symptom).

### Step 2 — Target Fix by Error Type

**Dart / `flutter_lints` Analysis Errors**
- Null-safety mismatches: add `?` or safe fallbacks; never force-unwrap (`!`) genuinely nullable values.
- Missing imports: search `lib/core/` and `lib/features/` before creating duplicate classes.
- Unused imports, dead code, or lint violations (`flutter_lints: ^5.0.0`): fix cleanly; never add `// ignore:`.

**`flutter_bloc` / `Equatable` / `get_it` / `GoRouter` Errors**
- Missing `BlocProvider<T>` or unregistered `get_it` dependency: verify registration order in `Injection` (`lib/core/di/injection.dart`) and `AppRouter` (`lib/core/router/app_router.dart`).
- `Equatable` equality bugs: confirm every state/event field is listed in `List<Object?> get props`.
- `AppGlassTheme` null error in tests or routes: ensure `MaterialApp` / `MaterialApp.router` uses `AppTheme.light` / `AppTheme.dark` so `AppGlassTheme` is attached to `ThemeData.extensions`.

**Environment & Untracked Firebase Config Errors**
- Missing `.env` defines at runtime: run with `flutter run --dart-define-from-file=.env` (copied from `.env.example`).
- Missing `lib/firebase_options.dart`, `google-services.json`, or `GoogleService-Info.plist`: these are gitignored; check local setup or run `flutterfire configure` when Firebase is active.

**Native Android / Gradle Errors**
- Inspect `android/app/build.gradle.kts` (`compileSdk`, `minSdk`, `targetSdk`, `google-services` plugin) and run `./gradlew compileDebugKotlin` to isolate Kotlin/Gradle issues.

### Step 3 — Forbidden Shortcuts
- Do **not** add `// ignore:`, `// ignore_for_file:`, or `analysis_options.yaml` exclusions to silence genuine errors.
- Do **not** replace `sealed class ApiException` or `Equatable` with `dynamic`.

### Step 4 — Re-Verify
```bash
dart format .
flutter analyze
flutter test
```
Confirm **0 errors** before handing off.
