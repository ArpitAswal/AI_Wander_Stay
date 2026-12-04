---
description: Create a structured implementation plan and MVVM architectural blueprint before coding
---

1. Read `AGENTS.md`, `CLAUDE.md`, `context.md`, and `personas/planner.md`.
2. Inspect target files under `lib/core/` and `lib/features/`, `pubspec.yaml`, and active platform rules in `rules/platforms/`.
3. Produce the 5-part implementation plan defined in `personas/planner.md`:
   - Problem Statement & Scope
   - Impact & Dependency Analysis (`lib/features/<feature>/`, `AppRouter`, `Injection`, constant placement check)
   - Interface Contracts & Data Models (`Equatable` BLoC/Cubit states, `BaseDto`/`BaseDao` contracts, `sealed class ApiException`)
   - Phased TDD Implementation (Phase 1 Domain → Phase 2 Data + `mocktail` → Phase 3 BLoC/Cubit + `bloc_test` → Phase 4 UI)
   - Edge Cases & Verification Plan (`dart format .` → `flutter analyze` → `flutter test`)
4. Pause and wait for user confirmation before modifying any project files.
