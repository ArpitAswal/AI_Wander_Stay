# AI Engineering Orchestration (`AGENTS.md`)

## 0. Active Project Stack (Load Always)
**Project**: WanderStay — Flutter/Dart short-term vacation and event rental application.
- **Architecture**: Feature-First MVVM (`lib/core/` + `lib/features/<feature>/{data,domain,presentation}/`)
- **State Management**: `flutter_bloc` (`BLoC` & `Cubit`) with `equatable` + `ValueNotifier` for lightweight widget state (`CLAUDE.md §5`)
- **Navigation**: `go_router` (`AppRouter.create` in `lib/core/router/app_router.dart`, `AppRoutes`/`AppRouteNames`, `AppNavigator` via `context.appNavigator`, `AppTransitionPageBuilder`, `AppNavigationObserver`, `AppShell`) wired via `MaterialApp.router`
- **DI**: `get_it` (`lib/core/di/injection.dart`)
- **Networking & Storage**: `dio` (`lib/core/network/`) + `shared_preferences` / `flutter_secure_storage` (`lib/core/storage/`)
- **Testing**: `flutter_test`, `bloc_test`, `mocktail`, `flutter_lints`
- **Role Split**: `CLAUDE.md` governs Claude Code's architecture-first role (no full code generation unless ordered); Antigravity and Codex workflows execute slash commands using `AGENTS.md`, `.gemini/GEMINI.md`, and `.codex/`.
- **context.md**: Consult `context.md` at the project root for active architectural decisions before every task.
- **Official References**: [Material 3](https://m3.material.io/) · [Flutter Docs](https://flutter.dev/) · [pub.dev](https://pub.dev/)

## 1. Core Engineering Principles
1. **Plan Before Code**: For any non-trivial feature, architectural change, or multi-file refactor, produce a concise implementation plan (`personas/planner.md`) covering affected feature layers, contracts, and edge cases before mutating source files.
2. **Immutability & Equality by Default**: Model `BLoC`/`Cubit` states and domain entities as immutable (`final`/`const` + `Equatable` / `copyWith`). Never mutate exposed state collections directly.
3. **Strict MVVM Separation**: Keep `DTO`s and `DAO`s inside `data/`, pure Dart entities and repository contracts inside `domain/`, and `BLoC`/`Cubit` + declarative widgets inside `presentation/`. Never import `package:flutter/material.dart` into `domain/` or `data/`.
4. **Minimal Diff Discipline**: Modify only the files and lines required for the task. Never perform drive-by formatting, unprompted dependency updates, or speculative abstractions.
5. **Search & Inspect First**: Read `pubspec.yaml`, `lib/core/`, and `CLAUDE.md` before introducing any new pattern, constant category, or dependency.
6. **Constants Placement & Confirmation**: Keep general scalar values in `AppConstants` and domain-specific paths (`AppAssets`, `FirestorePaths`, `ApiConfig`) in dedicated classes. Always suggest target class options and confirm with the user before creating a new constant category.
7. **Dart & Flutter Naming Conventions**: Follow official Dart/Flutter naming conventions (`UpperCamelCase` for types/extensions, `lowerCamelCase` for constants/members/functions, `snake_case` for files/directories).
8. **GoRouter CRUD & Transition Discipline**: Screens/ViewModels must navigate solely via `context.appNavigator` and `AppRouteNames` (never raw `context.go`/`context.push`). Every `GoRoute` must define `name` (`AppRouteNames`), `path` (`AppRoutes`), and `pageBuilder` (`AppTransitionPageBuilder.build`), with scoped `AppNavigationObserver` logging and role-appropriate `AppTransition` selection (`AppFadeTransition` for gate/state switches, `AppSlideTransition.fromRight` for forward pushes, `fromBottom`/`AppScaleTransition` for modal/detail emphasis, `AppNoTransition` for initial/tab roots; see `CLAUDE.md §1`).
9. **Single-Source MVVM UI & UX Primitives**:
   - **Buttons**: Build M3 buttons via `AppButtonExtensions` (`context.themedElevatedButton`, `context.themedOutlinedButton`, `context.themedTextButton` in `lib/core/extensions/app_button_extensions.dart`) reusing `AppTheme` defaults and overriding selectively via properties/`copyWith`.
   - **Inputs**: Use the single app-wide `AppTextField` widget (`lib/core/widgets/app_text_field.dart`, backed by `TextFormField`) for both `Form` and standalone fields rather than feature-local wrappers or `BuildContext` input extensions.
   - **Validators**: Place all reusable text-field validation rules in `AppValidators` (`lib/core/utils/app_validators.dart`), returning localized `AppLocalizations` strings (delegating domain password strength rules to `PasswordPolicy`), never inline regexes inside screens/widgets.
   - **Loading Overlays**: Show blocking async submission feedback (`"Creating account..."`, `"Logging in..."`) via `LoadingOverlay` (`context.showLoading` / `context.hideLoading` in `lib/core/utils/loading_overlay.dart`, with `LoadingOverlay.hide()` cleanup in `dispose()`) rather than embedding `CircularProgressIndicator` inside buttons.
   - **Status Messages**: Trigger snackbars and toasts solely via `MessageUtils` / `MessageExtensions` (`context.showSuccess`, `context.showError`, `context.showWarning` in `lib/core/utils/status_message.dart`) for priority preemption and deduplication — never raw `ScaffoldMessenger.showSnackBar`.
   - **Wishlist / Hearts**: Never wrap lists, sections, or full screens in `BlocBuilder<SavedStaysCubit, SavedStaysState>` or store local `isSaved` flags. Always render hearts via `SavedHeartButton` or `SavedHeartScope` (`BlocSelector<SavedStaysCubit, SavedStaysState, bool>` watching `state.isSaved(stayId)` in `lib/features/saved/presentation/widgets/saved_heart_button.dart`) and `toggleSavedWithFeedback` (confirmation dialog on removal, `"Added to your wishlist" + View` toast on add), so toggling one stay rebuilds only that stay's heart across every screen.
   - **Keyboard & Focus UX**: Keep `context.unfocusKeyboard()` (`FocusManager.instance.primaryFocus?.unfocus()`) before modal/sub-route pushes and upon return so `ModalRoute` does not reopen the keyboard; never use `ScrollViewKeyboardDismissBehavior.onDrag` on scrollable forms (pair default manual scroll with tap-outside unfocus instead). Keep presentation extraction strictly acyclic (`Screen -> Widgets`).

## 2. Standard Execution Workflow
1. **Understand & Scope**: Read `context.md` (project root), `pubspec.yaml`, `CLAUDE.md`, and relevant `lib/` files.
2. **Plan**: Define step-by-step phases, interface boundaries, and test cases via `personas/planner.md`.
3. **Test-Driven Implementation (`RED → GREEN → REFACTOR`)**:
   - Write or update failing unit/`bloc_test`/widget tests first (`skills/tdd-workflow/SKILL.md`).
   - Implement the minimal code required to pass.
   - Refactor for clarity, immutability, and adherence to `rules/common/coding_style.md` and `rules/platforms/flutter-dart.md`.
4. **Verify (`skills/verification-loop/SKILL.md` / `skills/flow-verification/SKILL.md`)**:
   - Run `dart format .` → `flutter analyze` → `flutter test`.
   - For end-to-end user journeys without creating test files, run `/flow-verification` to trace flows into `app-test-flow.md`.
   - Review diffs against `personas/code-reviewer.md` and `rules/common/security.md`.

## 3. Personas (Roles)
- **Orchestrator**: `personas/orchestrator.md` — master entry point, routes all tasks end-to-end.
- **Analyzer**: `personas/analyzer.md` — evaluates requirements, produces architectural trade-offs.
- **Architect**: `personas/architect.md` — enforces MVVM layer boundaries and dependency direction.
- **Planner**: `personas/planner.md` — produces phased implementation plan before coding.
- **Code Reviewer**: `personas/code-reviewer.md` — reviews diffs for bugs, leaks, and security flaws.
- **Security Reviewer**: `personas/security-reviewer.md` — audits `.env`, secrets, `.gitignore`, storage, and manifests.
- **TDD Guide**: `personas/tdd-guide.md` — coaches `RED → GREEN → REFACTOR` cycle.
- **Build Error Resolver**: `personas/build-error-resolver.md` — fixes compiler and analyzer errors.
- **Adaptive Screen**: `personas/flutter-adaptive-screen.md` — responsive UI for Mobile/Tablet/Desktop.
- **BLoC/Cubit State**: `personas/bloc-cubit-state.md` — enforces `BLoC`, `Cubit`, `Equatable`, and `bloc_test` patterns.
- **Documentation Writer**: `personas/documentation-writer.md` — enforces bloat-free `context.md`, `README.md`, and `CHANGELOG.md`.

## 4. Baseline Standards (Always Load)
- `rules/common/coding_style.md`
- `rules/common/security.md`
- `rules/common/testing.md`
- `rules/common/development_workflow.md`

## 5. Conditional Platform Extensions
Load ONLY the platform rule matching your active workspace files:
- Flutter/Dart core: `rules/platforms/flutter-dart.md`
- Flutter Adaptive UI: `rules/platforms/flutter-adaptive-ui.md`
- Firebase Auth & Firestore path conventions: `rules/platforms/flutter-firebase.md`
- Android/Kotlin (native module only): `rules/platforms/android-kotlin.md`
- iOS/Swift (native module only): `rules/platforms/ios-swift.md`
