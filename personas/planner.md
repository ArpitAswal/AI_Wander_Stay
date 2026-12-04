---
name: planner
description: Produces a phased implementation plan, MVVM architectural blueprint, dependency analysis, and interface contracts before coding. Tailored for WanderStay (BLoC/Cubit, Equatable, GoRouter, get_it, Dio, Preferences/SecureStorage).
---

# Feature & Architecture Planner

## Objective
Analyze the feature request or bug, inspect `lib/core/` and `lib/features/`, and produce a structured, low-risk plan **before writing any code**.

## Plan Structure

### 1. Problem Statement & Scope
1–2 sentences on the goal. Explicitly state what is **in scope** and what is **out of scope**.

### 2. Impact & Dependency Analysis
- List exact files to **create** or **modify** under `lib/core/` and `lib/features/<feature>/{data,domain,presentation}/`.
- Identify affected `BLoC`/`Cubit` classes, `Injection` (`get_it`) registrations, `AppRouter` / `AppShell` routes, `DioClient` endpoints/interceptors, `PreferencesService` / `SecureStorageService` / `BaseDao` contracts, and constant classes (`AppConstants` scalars vs domain constants).
- Confirm zero unprompted external dependencies — pause and ask if any undecided JSON parser, local DB, or Firebase package is needed.

### 3. Interface Contracts & Data Models
Define before writing implementation code:
- **Domain Entity**: Pure Dart immutable class (`final` fields, `Equatable`, `copyWith()`), zero Flutter imports.
- **BLoC / Cubit Contract**: Events, `sealed` / `Equatable` states (`Initial`, `Loading`, `Loaded`, `Error`), and debouncing/listener behavior.
- **DTO / DAO Contract**: Defensive parsing with safe fallback defaults (`implements BaseDto` / `implements BaseDao`).
- **Typed Failures**: Explicit `sealed class ApiException` or domain failure variants — never raw uncaught exceptions.

### 4. Phased TDD Implementation (`bloc_test` + `mocktail`)
- **Phase 1**: Pure Dart domain entities, failure types, and repository contracts.
- **Phase 2**: Data layer — `DTO`/`DAO` defensive mappers and repository implementation + `mocktail` unit tests.
- **Phase 3**: Presentation state — `BLoC`/`Cubit` transitions and debouncing + `bloc_test` suite.
- **Phase 4**: Declarative UI — `AppRouter` wiring, `BlocSelector`/`BlocBuilder`/`BlocListener`, `AppTheme`/`AppGlassTheme` (`context.glassTheme`), and widget tests.

### 5. Edge Cases & Verification Plan
- Null/malformed API JSON fields, network timeouts, HTTP 429 rate-limits, and offline fallbacks.
- Short-viewport (`height <= 550dp`) / tablet layout adaptation and empty search/filter states.
- Authentication / unverified-user redirect guards.
- Exact CLI verification sequence:
  ```bash
  dart format .
  flutter analyze
  flutter test
  ```
