# Platform Extension: Flutter & Dart

> **Activation**: Apply when working with `pubspec.yaml`, `*.dart` files, or Flutter widgets, `BLoC`/`Cubit`, `GoRouter`, `get_it`, `Dio`, and storage services.

## 1. Architecture, MVVM & State Management
- **Feature-First MVVM (`CLAUDE.md §2`)**:
  - `lib/core/` — shared infrastructure (`constants`, `di`, `extensions`, `localization`, `network`, `router`, `storage`, `theme`).
  - `lib/features/<feature_name>/data/` — datasources, `DTO`s (`implements BaseDto`), `DAO`s (`implements BaseDao`), repository implementations.
  - `lib/features/<feature_name>/domain/` — pure Dart entities and abstract repository contracts (zero Flutter/UI imports).
  - `lib/features/<feature_name>/presentation/` — views, `BLoC`s/`Cubit`s, and feature widgets.
- **State Management Standard (`CLAUDE.md §5`)**:
  - **`Cubit`**: For straightforward, synchronous, or predictable flows (theme/locale toggles, filter selections).
  - **`BLoC`**: For complex, event-driven, or stream-heavy flows (debounced search, pagination, multi-step booking).
  - **`ValueNotifier` / `ChangeNotifier`**: Only for lightweight local controller/animation state.
  - **`setState`**: Strictly for self-contained, ephemeral UI toggles (password visibility, local dropdown open/close) that do not affect parent trees.
  - Use **`Equatable`** on `BLoC`/`Cubit` states and events; trigger methods with `context.read<B>()` and rebuild narrowly with `BlocSelector` / `BlocBuilder`.
- **Navigation & DI**: Use **`GoRouter`** (`lib/core/router/app_router.dart`, `app_shell.dart`) wired via `MaterialApp.router`, and **`get_it`** (`lib/core/di/injection.dart`) for shared singleton services/repositories.

## 2. Constants, Theme, Assets & Encapsulation
- **Constant Placement (`CLAUDE.md §3`)**: Keep `AppConstants` (`lib/core/constants/app_constants.dart`) strictly for general scalar UI/math constants (radii, paddings, border widths, opacities, blur sigmas, durations). Put domain-specific constants (image/SVG paths, Firestore collection paths, API endpoints) in dedicated classes (`AppAssets`, `FirestorePaths`, `ApiConfig`). Confirm target class placement before adding a new constant category.
- **Theme & Glassmorphism**: Read M3 colors from `Theme.of(context).colorScheme`, typography from `AppTextStyles` / `Theme.of(context).textTheme`, and translucent surfaces/scrims from `context.glassTheme` (`AppGlassTheme`). Registered fonts in `pubspec.yaml`: `Roboto` and `Jakarta` (`AppTheme` defaults to `Jakarta`).
- **Naming & Encapsulation**: Use `UpperCamelCase` for types/extensions, `lowerCamelCase` for members/constants, `snake_case` for files/folders. Keep non-exported helpers library-private (`_`), and apply `abstract interface class`, `sealed class`, `implements`, and `mixin` deliberately.

## 3. Rebuild Discipline, Lifecycle & Defensive Code
- **Aggressive `const`**: Add `const` constructors everywhere possible; use `ListView.builder` / `SliverList` for dynamic lists rather than unbounded `Column` inside `SingleChildScrollView`.
- **Dispose Resources**: Close/dispose every `Bloc`/`Cubit`, `TextEditingController`, `ScrollController`, `FocusNode`, `StreamSubscription`, `Timer`, and `ValueNotifier` in `dispose()` / `close()`.
- **Async `BuildContext` Safety**: After any `await`, verify `if (!context.mounted) return;` before calling `context.go()` / `context.push()`, showing snackbars, or reading inherited widgets.
- **Crash-Proof Parsing**: Handle missing, null, or malformed payload fields cleanly in `DTO`/`DAO` mappers with safe fallback defaults; map network/storage exceptions to typed failures (`ApiException`) rather than crashing.

## 4. Documentation & Code-Trace Verification
- **Dartdoc & "Why" Comments**: Add concise Dartdoc (`///`) on public classes, properties, and methods, plus brief inline comments on non-obvious configuration explaining **purpose, usage, and why** (following `AppGlassTheme` and `AppTheme` style).
- **Pre-Completion Code Trace**: Before wrapping up any feature or fix, trace the end-to-end execution path (`UI trigger → BLoC/Cubit → Repository/Service → State update → UI rebuild`) to catch null hazards, unclosed streams, or dead ends.

## 5. Verification Commands
```bash
dart format .
flutter analyze
flutter test
flutter test --coverage
```
