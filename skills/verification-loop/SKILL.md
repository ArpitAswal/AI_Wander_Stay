---
name: verification-loop
description: The final 5-gate safety checklist to scan git/env secrets, format, verify DI/packages, run flutter analyze, and execute tests before handing code back to the user.
---

# Verification Loop Workflow

Always run this loop before claiming a task is complete:

## Step 1: Secret, Format & Integrity Pre-Checks
1. Check `git status` / `git diff` against `rules/common/security.md` — ensure `.env`, `secrets.json`, `lib/firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`, `firebase.json`, and keystores are NOT staged.
2. Run `dart format .`.
3. Run `flutter analyze`.

## Step 2: Auto-Healing
1. If `flutter analyze` throws any errors or warnings, silently load `personas/build-error-resolver.md`.
2. Apply the surgical fix without `// ignore:` suppressions.
3. Re-run `flutter analyze` until **0 issues** remain.

## Step 3: Test Suite
1. Run `flutter test` on affected tests and the full suite to ensure no regressions (`bloc_test` + `mocktail` + widget tests).

## Step 4: Code-Trace & Final Handover
1. Mentally trace modified execution paths (`UI trigger → BLoC/Cubit → Repository/Service → State update → UI rebuild`) for null safety, disposal, and `mounted` guards.
2. Output a concise summary of modified files and verification command results.
