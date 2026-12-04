---
description: Run the 5-gate pre-completion verification loop (secret/git check, format, DI/package check, analyze, test, code-trace)
---

1. Load `skills/verification-loop/SKILL.md`.
2. Run all 5 gates in sequence:
   - Gate 1: Git status/diff + secret scan (`rules/common/security.md`) — confirm `.env`, `secrets.json`, `lib/firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`, `firebase.json`, and keystores are NOT staged.
   - Gate 2: `dart format .` — zero residual formatting diff.
   - Gate 3: DI & package integrity — confirm `Injection` (`get_it`) registrations, `AppRouter` routes, and `pubspec.yaml` dependencies/assets match without unused stubs causing compile errors.
   - Gate 4: `flutter analyze` — must report 0 issues. If errors appear, auto-load `personas/build-error-resolver.md`, fix the root cause, and re-run.
   - Gate 5: `flutter test` — must be 100% green (`bloc_test` + `mocktail` + widget tests). Report the test count and any failures.
3. Perform a quick end-to-end code-trace check across modified layers (`UI → BLoC/Cubit → Repository/Service → State → UI`).
4. Output a gate-by-gate pass/fail table and a final **STATUS: READY TO COMMIT ✅** or **STATUS: BLOCKED ❌** verdict.
