# Antigravity Workspace Instructions

This project is **WanderStay** — a Flutter/Dart short-term vacation and event rental application.
Active stack: flutter_bloc (BLoC/Cubit) · Equatable · GoRouter · get_it · Dio · SharedPreferences · flutter_secure_storage.

## 1. Primary Orchestration
- Always read and follow `@AGENTS.md` at the project root as the canonical source of engineering principles (including Dart/Flutter naming conventions and constant-placement rules).
- Consult `@CLAUDE.md` for architecture, MVVM conventions, and constant/DTO/DAO separation (note: `CLAUDE.md`'s code-generation lock applies to Claude sessions, not Antigravity slash commands).
- Always consult `@context.md` (project root) for the latest architectural decisions before starting any task.

## Official Reference Links
- **Material 3 Guidelines**: https://m3.material.io/
- **Flutter Documentation**: https://flutter.dev/
- **Dart & Flutter Packages**: https://pub.dev/

## 2. Common Rules
- Code style & size limits: `@rules/common/coding_style.md`
- Security & storage: `@rules/common/security.md`
- Testing & coverage: `@rules/common/testing.md`
- Development lifecycle: `@rules/common/development_workflow.md`

## 3. Platform Rules (load only the matching one)
- Flutter / Dart core: `@rules/platforms/flutter-dart.md`
- Flutter Adaptive UI: `@rules/platforms/flutter-adaptive-ui.md`
- Firebase Auth & Firestore paths: `@rules/platforms/flutter-firebase.md`
- Android / Kotlin (native modules only): `@rules/platforms/android-kotlin.md`
- iOS / Swift (native modules only): `@rules/platforms/ios-swift.md`

## 4. Personas
- Orchestrator (master router): `@personas/orchestrator.md`
- Analyzer (architecture trade-offs): `@personas/analyzer.md`
- BLoC/Cubit State: `@personas/bloc-cubit-state.md`

## 5. Workflows (Slash Commands)
- /run: `@.agent/workflows/run.md`
- /analyze: `@.agent/workflows/analyze.md`
- /plan: `@.agent/workflows/plan.md`
- /fix: `@.agent/workflows/fix.md`
- /tdd: `@.agent/workflows/tdd.md`
- /adaptive-ui: `@.agent/workflows/adaptive-ui.md`
- /code-review: `@.agent/workflows/code-review.md`
- /security: `@.agent/workflows/security.md`
- /build-fix: `@.agent/workflows/build-fix.md`
- /verify: `@.agent/workflows/verify.md`
- /document: `@.agent/workflows/document.md`
- /flow-verification: `@.agent/workflows/flow-verification.md`
