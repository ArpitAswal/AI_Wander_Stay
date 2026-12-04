# Adaptive Flutter UI Engineering Rules

> **Activation**: Apply whenever creating, refactoring, or reviewing responsive/adaptive Flutter screens across Mobile, Foldable, and Tablet viewports in WanderStay.

## 1. Responsive Breakpoints & Shell Composition

- **Shell vs. Component Constraints (`CLAUDE.md §4`):**
  - Use `MediaQuery.sizeOf(context)` and `MediaQuery.orientationOf(context)` (or responsive helpers in `lib/core/extensions/app_extensions.dart`) at the top-level screen scaffold / `AppShell` (`lib/core/router/app_shell.dart`) to switch between mobile `NavigationBar` (floating glass capsule) and tablet `NavigationRail` / persistent side panel.
  - Use `LayoutBuilder` for inner cards, search bars, and listing grids so components respond to their actual parent constraints rather than assuming full-screen width.
- **Standard Viewport Envelopes (5 Material 3 Tiers via `AppConstants` & `context.windowWidthClass`):**
  - **Compact (`width < 600` OR `height <= 550`):**
    - Single vertical scrollable feed/column (`NavigationBar` floating glass capsule).
    - The `height <= 550` (`AppConstants.shortViewportHeight`) guard protects landscape phones and split-screen windows from vertical crushing: reduce vertical gaps, collapse tall hero headers, and enforce scrollability.
  - **Landscape / Short Viewport Guard:** If `height <= 550` (or `constraints.maxHeight <= 550`), treat strictly as **Compact** (`context.isCompactLayout`), NEVER as multi-column Expanded.
  - **Medium (`600 <= width < 840` AND `height > 550`):**
    - Switch `AppShell` to `NavigationRail` (`context.usesNavigationRail`).
    - Center narrow forms/auth cards inside `ConstrainedBox(constraints: BoxConstraints(maxWidth: 600))` and use 2-column `GridView` / `Wrap` for stay cards.
  - **Expanded (`840 <= width < 1200` AND `height > 550`):**
    - Master-detail or 2-pane composition (`context.usesMasterDetail`, e.g., `Row` with stay feed/grid on the left + `ConstrainedBox` detail/map/booking summary pane on the right).
  - **Large (`1200 <= width < 1600` AND `height > 550`):**
    - Expanded `NavigationRail` / persistent side drawer + 3-column stay grid or split feed + interactive map/detail pane.
  - **Extra-Large (`width >= 1600` AND `height > 550`):**
    - Max-width centered content container (`ConstrainedBox`) with persistent navigation drawer + multi-pane workspace to prevent overly stretched lines.

## 2. Dynamic Spacing, Constants & Glassmorphism Parity

- **No Rigid Large Pixel Spacers:** Never place large fixed `SizedBox(height: 80)` spacers inside unscrollable columns.
- **Use Scalar Tokens (`AppConstants`):** Reuse `AppConstants` (`cardRadius`, `inputRadius`, `bottomSheetRadius`, `buttonHeight`, `inputHorizontalPadding`, etc.) instead of scattering magic numbers. Put any new general spacing/radius scalars in `AppConstants`.
- **Light, Dark & Glassmorphism Parity:**
  - Read opaque semantic roles from `Theme.of(context).colorScheme` (`AppColors`) and type scale from `AppTextStyles` / `Theme.of(context).textTheme`.
  - For frosted surfaces, floating nav bars, price badges, and text over property photography, consume `context.glassTheme` (`AppGlassTheme`: `glassSurface`, `glassElevatedSurface`, `glassBorderGradient`, `blurSigma`, `photoScrim`, `onPhoto`).
- **Touch Targets & Feedback:** Maintain minimum `48dp` button height (`AppConstants.buttonHeight`) and accessible tap targets (`InkWell` / `IconButton` instead of bare `GestureDetector` on primary actions).

## 3. Scrolling & Keyboard Safety

- Wrap forms (login, filter sheets, booking checkout) in `SingleChildScrollView(physics: const ClampingScrollPhysics())` or `CustomScrollView` with `SliverFillRemaining(hasScrollBody: false)` when bottom CTAs are pinned.
- Never embed an unconstrained `Expanded` inside a `SingleChildScrollView` unless wrapped in `LayoutBuilder` + `ConstrainedBox(minHeight: constraints.maxHeight)` + `IntrinsicHeight`.
- Avoid nested vertical scrollables along the same axis; prefer `CustomScrollView` + slivers for combined header + feed screens.

## 4. State Management & Rebuild Discipline (`flutter_bloc`)

- Dispatch user events/actions via `context.read<MyBloc>()` or `context.read<MyCubit>()`.
- Wrap only the specific leaf widgets needing updates in `BlocSelector<B, S, T>` or `BlocBuilder<B, S>`.
- Keep ephemeral leaf UI toggles (password obscure toggle, local expansion) in small dedicated stateful widgets or `ValueNotifier`s so parent feeds/maps do not rebuild.
- Use `AppLocalization` (`lib/core/localization/app_localization.dart`) instead of hardcoded UI strings once keys are defined.

## 5. Clean Code, Modularity & Verification Scope

- Keep top-level view files focused on layout switching; extract sections (`_SearchHeader`, `_StayCard`, `_BookingSummaryPane`) into private classes or feature `widgets/` files.
- Comment non-obvious breakpoint branches, keyboard/scroll guards, and glass scrim usage cleanly.
- **UI-Pass Verification Boundary:** During a dedicated adaptive UI refactor pass, verify via `dart format` and `flutter analyze` without rewriting unrelated business logic or tests unless requested.
