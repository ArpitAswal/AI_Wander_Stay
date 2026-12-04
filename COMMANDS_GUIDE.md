# Daily Engineering Commands Guide (`COMMANDS_GUIDE.md`)

> A practical guide for developers and AI agents in **WanderStay** explaining **which command to use, when to use it in daily production work, and why** — with concrete Flutter/Dart technical examples.

---

## 🧭 Quick Decision Matrix: "What do you want to do?"

| Situation / Problem | Recommended Command | What It Does (In 5 Words) |
| :--- | :--- | :--- |
| **"I have a big task and want everything handled end-to-end."** | `/run` | Autonomous end-to-end project manager |
| **"I have a new feature idea or architecture question."** | `/analyze` | Compares trade-offs with pros & cons |
| **"I know what to build, now I need a step-by-step roadmap."** | `/plan` | Detailed phased blueprint before coding |
| **"I want an inspection of flaws, bugs, and UI issues."** | `/code-review` | Non-destructive audit by severity level |
| **"I already know the exact bug; just fix the code directly."** | `/fix` | Fast, surgical targeted code change |
| **"I want to build a feature or fix a bug with unit tests first."** | `/tdd` | Test-first (Red → Green → Refactor) |
| **"My screen looks stretched or broken on tablet/landscape."** | `/adaptive-ui` | Phone, Tablet & Landscape layout fix |
| **"I'm about to push code to GitHub or publish a release."** | `/security` | Scans `.env`, keys, tokens, secrets |
| **"flutter analyze or build failed with red errors."** | `/build-fix` | Surgically resolves compiler/lint errors |
| **"I want to verify all tests and analysis pass before committing."** | `/verify` | Automated quality & regression gate |
| **"I need to update context.md, README.md, or CHANGELOG.md."** | `/document` | Auto-generates clean project documentation |
| **"I want to verify a feature flow end-to-end without creating test files."** | `/flow-verification` | End-to-end runtime/code flow tracer |

---

## 1. 🧑‍✈️ `/run` — The Master Orchestrator

### In Simple Words
Think of `/run` as your **Senior Project Manager**. You tell `/run` your goal, answer two quick questions (What to do? Which scope?), and it chains planning, coding, responsive UI, testing, and verification end-to-end.

### Technical Example
```
/run
```
> **Prompt Dialogue:**
> *Agent:* "What would you like me to do?" → `2` *(Implement a New Feature)*
> *Agent:* "What is the target scope?" → `lib/features/home/`
>
> **Result:** Loads `context.md`, `AGENTS.md`, `flutter-dart.md`, and `bloc-cubit-state.md`, analyzes the feature contracts, creates a phased plan, implements with `bloc_test` + `mocktail`, and finishes with `/verify`.

---

## 2. 🏛️ `/analyze` — The System Architect

### In Simple Words
Think of `/analyze` as a **Senior Architect brainstorm session**. Before writing code, `/analyze` compares **2–3 architectural options** with Pros, Cons, and a recommendation — writing **zero production code**.

### Technical Example
```
/analyze Should StaySearchBloc debounce search input inside a Bloc Transformer or in the UI SearchBar widget?
```
> **Result:** Compares EventTransformer debouncing inside `StaySearchBloc` vs UI-level `Timer` debouncing vs repository-level throttling, then recommends EventTransformer debouncing for deterministic `bloc_test` testing and strict MVVM separation.

---

## 3. 📐 `/plan` — The Blueprint Planner

### In Simple Words
Think of `/plan` as the **Construction Blueprint before the first brick is laid**. Maps out exact files across `data/`, `domain/`, and `presentation/`, `Equatable` states, `GoRouter` paths, `get_it` registrations, and TDD phases before coding.

### Technical Example
```
/plan Implement ThemeCubit wired to PreferencesService and AppTheme inside lib/app.dart
```

---

## 4. 🔍 `/code-review` — The Quality Inspector

### In Simple Words
Read-only audit checking MVVM boundary violations, unclosed `StreamSubscription`/`Bloc` resources, missing `mounted` checks, excessive `BlocBuilder` scope, and security/secret leaks, grouped by `[CRITICAL]`, `[HIGH]`, `[MEDIUM]`, `[LOW / NIT]`.

### Technical Example
```
/code-review Review lib/features/auth/ and lib/core/network/dio_client.dart
```

---

## 5. 🔧 `/fix` — The Surgical Mechanic

### In Simple Words
Fast, targeted fix for a known bug — edits only the responsible lines, respects `flutter_lints`, and verifies with `dart format` + `flutter analyze`.

### Technical Example
```
/fix Add mounted guard before context.go(...) in lib/features/auth/presentation/views/login_view.dart
```

---

## 6. 🧪 `/tdd` — The Test-First Engineer

### In Simple Words
Writes a failing test first (`RED`), writes the minimum code to pass (`GREEN`), then refactors cleanly (`REFACTOR`) using **`bloc_test`** and **`mocktail`**.

### Technical Example
```
/tdd Write bloc_test cases for ThemeCubit toggling light, dark, and system modes via mocked PreferencesService
```

---

## 7. 📱 `/adaptive-ui` — The Responsive Layout Engineer

### In Simple Words
Refactors screens across **Compact (`<600` or `height <= 550`)**, **Medium (`600–840`)**, and **Expanded (`>840`)** breakpoints using `AppTheme`, `AppColors`, `AppGlassTheme` (`context.glassTheme`), `AppConstants`, and `AppShell` (`NavigationBar` vs `NavigationRail`), while leaving `BLoC`/`Cubit` and `GoRouter` logic untouched.

### Technical Example
```
/adaptive-ui Refactor lib/features/home/presentation/views/home_view.dart for tablet landscape split layout
```

---

## 8. 🔒 `/security` — The Vault Guard

### In Simple Words
Scans before push/release for hardcoded keys, `.env` or Firebase file staging (`google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`, `firebase.json`), `SecureStorageService` usage, Dio key/header logging leaks, Firestore path/auth guards, and manifest location permissions.

---

## 9. 🏗️ `/build-fix` — The Emergency Doctor

### In Simple Words
Diagnoses `flutter analyze` errors, missing `get_it` registrations, `GoRouter` / `Equatable` / `Dio` type mismatches, `--dart-define-from-file=.env` setup issues, or missing local Firebase config files without suppressing warnings.

---

## 10. ✅ `/verify` — The Final Quality Gate

### The 5 Gates It Runs
```
Gate 1 — Diff & Secret Check (confirm .env, firebase configs, keystores are NOT staged)
Gate 2 — dart format .
Gate 3 — DI / Asset / Package Integrity Check
Gate 4 — flutter analyze (auto-heals via build-error-resolver if needed)
Gate 5 — flutter test (bloc_test + mocktail + widget tests)
```

---

## 11. 📝 `/document` — The Project Biographer

Updates `context.md` (under 150 lines), `README.md`, and `CHANGELOG.md` using quality gates that reject code-level bloat and volatile details.

---

## 12. 🔄 `/flow-verification` — The Flow Verification Specialist

Auto-discovers feature code in `lib/features/` + `lib/core/`, traces live device/emulator logs when available or performs a line-by-line simulated trace (1 valid path + 1 invalid/edge-case path), and logs findings into `app-test-flow.md` without creating test files or editing production code.

---

## 💡 Typical Daily Workflow

```
1. 💡 New idea or requirement     →  /analyze
2. 📐 Architecture approved       →  /plan
3. 🧪 Core & BLoC implementation  →  /tdd
4. 📱 Responsive UI layout        →  /adaptive-ui
5. 🔍 Quality inspection          →  /code-review
6. 🔒 Pre-push security check     →  /security
7. ✅ Final quality gate          →  /verify
8. 🔄 End-to-end flow trace       →  /flow-verification
9. 📝 Log architectural decision  →  /document
```

*(Note: `CLAUDE.md` governs Claude Code's architecture-first design role; Antigravity and Codex execute the slash commands directly via `.agent/workflows/` and `.codex/agents/`.)*

---

## 🗂️ Files Behind Every Command

```
📁 .agent/workflows/                  ← Antigravity slash commands
│   ├── run.md                        → /run
│   ├── analyze.md                    → /analyze
│   ├── plan.md                       → /plan
│   ├── fix.md                        → /fix
│   ├── tdd.md                        → /tdd
│   ├── adaptive-ui.md                → /adaptive-ui
│   ├── code-review.md                → /code-review
│   ├── security.md                   → /security
│   ├── build-fix.md                  → /build-fix
│   ├── verify.md                     → /verify
│   ├── document.md                   → /document
│   └── flow-verification.md          → /flow-verification

📁 .codex/agents/                     ← 1:1 mirrored Codex agent TOMLs

📁 personas/
│   ├── orchestrator.md               → /run
│   ├── analyzer.md                   → /analyze (architecture trade-offs)
│   ├── architect.md                  → /analyze (MVVM layer design)
│   ├── planner.md                    → /plan (BLoC/GoRouter/Dio/Storage aware)
│   ├── bloc-cubit-state.md           → BLoC, Cubit, Equatable & ValueNotifier patterns
│   ├── tdd-guide.md                  → /tdd
│   ├── flutter-adaptive-screen.md    → /adaptive-ui
│   ├── code-reviewer.md              → /code-review
│   ├── security-reviewer.md          → /security and /run option 5
│   ├── build-error-resolver.md       → /build-fix and /verify auto-heal
│   └── documentation-writer.md       → /document

📁 rules/common/                      ← Always-on universal standards
│   ├── coding_style.md
│   ├── security.md
│   ├── testing.md
│   └── development_workflow.md

📁 rules/platforms/                   ← Load only the matching one per task
│   ├── flutter-dart.md               ← PRIMARY (MVVM, BLoC, GoRouter, get_it, Dio, GlassTheme)
│   ├── flutter-adaptive-ui.md        ← Breakpoints, AppShell, AppGlassTheme, scroll safety
│   ├── flutter-firebase.md           ← Auth handling & Firestore cloud path conventions
│   ├── android-kotlin.md             ← Native Android only
│   └── ios-swift.md                  ← Native iOS only

📁 skills/                            ← Reusable step-by-step checklists
│   ├── tdd-workflow/SKILL.md
│   ├── verification-loop/SKILL.md
│   ├── adaptive-flutter-screen/SKILL.md
│   ├── flow-verification/SKILL.md
│   └── context-and-decisions/SKILL.md

📄 AGENTS.md                ← Master agent orchestration (always loaded)
📄 CLAUDE.md                ← Claude architecture-design constitution
📄 context.md               ← Active architectural decisions (always loaded)
📄 .gemini/GEMINI.md        ← Antigravity workspace configuration
📄 .codex/config.toml       ← Codex workspace configuration
```

---

## ⚡ CLI Quick Reference (Manual Commands)

```bash
# Format all Dart files
dart format .

# Static analysis — must show 0 issues before committing
flutter analyze

# Run all tests (bloc_test + mocktail + widget tests)
flutter test

# Run with coverage
flutter test --coverage

# Run the app using local .env defines
flutter run --dart-define-from-file=.env

# Build release APK using local .env defines
flutter build apk --dart-define-from-file=.env

# Android native compile & lint check
./gradlew compileDebugKotlin
./gradlew lintDebug
```
