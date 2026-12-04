# Common Development & Git Workflow Rules

## 1. Execution Lifecycle
1. **Context Check**: Read `context.md`, `CLAUDE.md`, and recent git log to understand active architectural direction.
2. **Impact Analysis**: Search call sites across `lib/core/` and `lib/features/` before modifying shared entities, `AppConstants`, `AppRouter`, `DioClient`, or `BLoC`/`Cubit` contracts.
3. **Incremental Changes**: Build features in verifiable MVVM layers (`Domain Entities & Contracts → Data (DTO/DAO/Repository + mocktail Tests) → Presentation BLoC/Cubit + bloc_test → UI Views/Widgets`).
4. **Verification Gate**: Run `dart format .` → `flutter analyze` → `flutter test` before completing any task.

## 2. Git Hygiene
- Make atomic, single-purpose commits.
- Follow Conventional Commits: `feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`.
- Never commit build artifacts (`build/`, `.dart_tool/`, `.gradle/`).
- **Never commit gitignored secret or Firebase config files**: `.env`, `secrets.json`, `lib/firebase_options.dart`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`, `firebase.json`, `key.properties`, `*.jks`, `*.keystore`. (Only `.env.example` template is tracked.)
- Never run destructive commands (`git reset --hard`, `git push --force`) without explicit user confirmation.
