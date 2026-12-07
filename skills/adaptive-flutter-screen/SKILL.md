---
name: adaptive-flutter-screen
description: Step-by-step execution checklist for auditing, modularizing, coding, and verifying an adaptive Flutter screen in WanderStay across Mobile, Tablet, and Desktop.
---

# Adaptive Flutter Screen Execution Workflow

Follow this exact 4-step pipeline for every screen request:

## Step 1: Non-Destructive Project & Screen Discovery
1. **Verify Target Path & Mode:**
   - **Refactor Mode (File Exists):** Open the target view under `lib/features/<feature>/presentation/` and trace its widget hierarchy, controllers, `BLoC`/`Cubit` bindings, and `GoRouter` calls.
   - **Greenfield Mode (New Screen):** Create the view under `lib/features/<feature>/presentation/views/`, wire its `BLoC`/`Cubit`, and register the route in `lib/core/router/app_router.dart` (and `AppShell` if part of main tabs).
2. **Audit Project Capabilities:**
   - Reuse `AppTheme`, `AppColors`, `AppTextStyles`, `AppGlassTheme` (`context.glassTheme`), `AppConstants`, `AppTextField` (`lib/core/widgets/app_text_field.dart`), `AppButtonExtensions` (`lib/core/extensions/app_button_extensions.dart`), `AppValidators` (`lib/core/utils/app_validators.dart`), `LoadingOverlay`, `MessageUtils` (`lib/core/utils/status_message.dart`), `BuildContextExtensions` (`lib/core/extensions/app_extensions.dart`), and `AppLocalization` (`lib/core/localization/app_localization.dart`).
   - Identify `BLoC`/`Cubit` or local `ValueNotifier` bindings used by the screen.
3. **Identify Preservation Targets (Refactor Mode):** List all callbacks, `GoRouter` calls, controllers, and state logic that must remain untouched.

## Step 2: Responsive Layout Planning
Map the screen against the read-only schema in `skills/adaptive-flutter-screen/templates/adaptive-screen-blueprint-design.md` (never overwrite the template):
1. **Compact (`width < 600 || height <= 550`):** Single vertical scrollable column (`NavigationBar` glass shell on mobile), collapsed hero headers on short height (`<= 550`), safe keyboard clearance.
2. **Medium (`600 <= width < 840 && height > 550`):** `NavigationRail` in `AppShell`, centered `ConstrainedBox(maxWidth: 600)` for narrow forms, or 2-column `Wrap`/`GridView` for stay listings.
3. **Expanded (`840 <= width < 1200 && height > 550`):** Multi-pane master-detail `Row` (`NavigationRail` + `Expanded` list/map + constrained detail/booking pane).
4. **Large (`1200 <= width < 1600 && height > 550`):** Expanded `NavigationRail` / persistent side drawer + 3-column stay grid or split feed + detail/map pane.
5. **Extra-Large (`width >= 1600 && height > 550`):** Max-width centered layout container with persistent navigation drawer + multi-pane workspace.

## Step 3: Modular & Commented Code Implementation
1. **Modularize:** Split large trees into focused, acyclic widgets inside `lib/features/<feature>/presentation/widgets/` (`Screen -> Widgets`, never importing the screen back into its widgets), reusing `AppTextField` and `AppButtonExtensions`.
2. **Apply Constants, Glass Tokens & Scroll Safety:** Use `AppConstants` scalars, `context.glassTheme` (`photoScrim`, `onPhoto`, `glassSurface`), and `SingleChildScrollView` / `CustomScrollView` (keeping default `ScrollViewKeyboardDismissBehavior.manual` + tap-outside `context.unfocusKeyboard()` on forms) for short viewports and soft keyboards.
3. **Wire State Narrowly:** Trigger actions with `context.read<B>()` and rebuild narrowly with `BlocSelector` / `BlocBuilder` / `ValueListenableBuilder`.
4. **Document in Code:** Add concise Dartdoc (`///`) on public screens/widgets and inline comments (`// ...`) above breakpoint branches, scroll wrappers, and state selectors.

## Step 4: Static Verification & Handover
1. Run `dart format <modified_files>` and `flutter analyze <modified_files>`.
2. Confirm self-check:
   - [ ] Business logic, `BLoC`/`Cubit`, controllers, and `AppRouter` preserved.
   - [ ] `templates/adaptive-screen-blueprint-design.md` NOT overwritten.
   - [ ] `width < 600 || height <= 550` handled with zero overflow.
   - [ ] `AppTheme`, `AppGlassTheme`, `AppConstants`, `AppLocalization`, and shared core primitives (`AppTextField`, `AppButtonExtensions`, `AppValidators`, `LoadingOverlay`, `status_message.dart`) reused.
3. Summarize responsive changes and stop for review.
