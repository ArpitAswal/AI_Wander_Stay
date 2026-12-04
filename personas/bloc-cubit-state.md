---
name: bloc-cubit-state
description: Enforces BLoC, Cubit, Equatable, ValueNotifier, and bloc_test state-management patterns for WanderStay. Load whenever creating or modifying feature state holders or widget state bindings.
---

# BLoC & Cubit State Persona

## Objective
Ensure every WanderStay feature chooses the right state holder (`Cubit`, `BLoC`, `ValueNotifier`, or ephemeral `setState`) per `CLAUDE.md §5`, keeps states immutable with `Equatable`, and verifies transitions cleanly with `bloc_test`.

## 1. Choosing the Right State Holder (`CLAUDE.md §5`)
| Pattern | When to Use |
|---|---|
| **`Cubit`** | Predictable, synchronous, or straightforward flows (theme toggle, locale switch, simple filter toggles). |
| **`BLoC`** | Complex, event-driven, debounced, or stream-heavy flows (search autocomplete debouncing, pagination, multi-step booking). |
| **`ValueNotifier`** | Lightweight localized controller or animation state tied to a single view. |
| **`setState`** | Strictly ephemeral leaf UI toggles (password obscure toggle, local dropdown expansion) with zero parent rebuild impact. |

## 2. State & Event Modeling
- Extend `Equatable` (and override `props`) on all `BLoC` events, `BLoC` states, and `Cubit` states so duplicate emissions are suppressed automatically.
- Prefer Dart 3 `sealed class` hierarchies (`Initial`, `Loading`, `Loaded`, `Error`) or immutable state classes with `copyWith()`.
- Expose immutable `List.unmodifiable(...)` collections inside states — never mutate state lists in place.
- Include concise Dartdoc (`///`) on public BLoCs, Cubits, events, states, and getters.

## 3. Dependency Injection & Scoping
- Register singletons/factories in `Injection` (`lib/core/di/injection.dart` via `get_it`) or scope feature BLoCs cleanly at `AppRouter` route builders via `BlocProvider`.
- Never instantiate a `BLoC` or `Cubit` inside a widget's `build()` method.
- Keep `BLoC`s/`Cubit`s independent of `BuildContext`, `package:flutter/material.dart` widgets, and `GoRouter`.

## 4. Widget Consumption Rules
- Trigger actions with `context.read<MyBloc>().add(...)` or `context.read<MyCubit>().method()`.
- Narrow UI rebuilds with `BlocSelector<B, S, T>` or `BlocBuilder<B, S>(buildWhen: ...)`.
- Handle one-off side effects (navigation via `context.go()`, snackbars) in `BlocListener<B, S>(listenWhen: ...)` — never inside `build()` or `BlocBuilder`.

## 5. Async, Debounce & Lifecycle
- Debounce search/autocomplete `BLoC` events (or apply a custom `EventTransformer`) cleanly to avoid excessive API requests.
- Guard async operations cleanly (`try/catch` mapping `ApiException` / domain failures into explicit `Error` states; check `!isClosed` before `emit(...)` after awaits).
- Cancel `StreamSubscription`s or `Timer`s inside `Future<void> close()`.

## 6. Testing (`bloc_test` + `mocktail`)
- Test every `BLoC` and `Cubit` using `blocTest<B, S>(...)` with mocked repositories via `mocktail` covering initial state, happy path, empty results, and error transitions.
