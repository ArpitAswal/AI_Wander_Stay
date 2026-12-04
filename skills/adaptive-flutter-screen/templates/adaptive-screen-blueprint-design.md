---
name: adaptive-screen-blueprint-design
description: Read-only structural blueprint used to plan responsive layouts per screen in WanderStay. Do not overwrite this file with hardcoded screen data.
---

# Adaptive Screen Blueprint Schema (Read-Only Template)

> **IMPORTANT AGENT RULE:** Do NOT overwrite or edit this file with specific screen paths or hardcoded UI details. Use this template as your internal planning structure before refactoring the target Dart file.

## 1. Screen Context & Preservation Contract
- **Target Dart File:** `<lib/features/<feature>/presentation/views/<screen>.dart>`
- **Visual / Audit Source:** `<Side-Window Audit Notes | Figma/Screenshot | Widget-Tree Extraction>`
- **Preserved Logic & Controllers:** `<List all BLoC/Cubit dispatches, GoRouter calls, controllers, and validators that must not be broken>`
- **Project Utilities Reused:** `<AppTheme, AppColors, AppTextStyles, AppGlassTheme (context.glassTheme), AppConstants, AppLocalization, AppExtensions>`

## 2. Responsive Composition Matrix

| Viewport Tier | Condition | Layout Structure | Spacing & Surface Strategy | Scroll & Keyboard Strategy |
| :--- | :--- | :--- | :--- | :--- |
| **Compact / Short** | `width < 600 \|\| height <= 550` | Single vertical column; glass `NavigationBar` in `AppShell`; scrim photos (`photoScrim`) | `AppConstants` radii/paddings; reduce vertical gaps if `height <= 550` | Full `SingleChildScrollView` / `CustomScrollView`; pad bottom by `viewInsets.bottom` |
| **Medium (Tablet Portrait)** | `600 <= width <= 840 && height > 550` | Centered `ConstrainedBox(maxWidth: 600)` for forms, or 2-column `GridView`/`Wrap` | Balanced grid spacing using `AppConstants` scalars | Scrollable content pane without full-bleed stretched inputs |
| **Expanded (Desktop / Tablet Landscape)** | `width > 840 && height > 550` | `NavigationRail` / persistent side nav + 2-pane `Row` (feed/map + constrained detail/booking pane) | Spacious margins + `glassElevatedSurface` overlays | Independent scrollable panes |

## 3. Modular Widget Breakdown Plan
- **Primary Screen Shell:** Handles `LayoutBuilder` / `MediaQuery.sizeOf` breakpoint switching cleanly.
- **Extracted Sub-Widgets (Private or Local Files under `widgets/`):**
  - `_HeaderSection` / `_HeroPhotoSection`: Uses `context.glassTheme.photoScrim` & `onPhoto` for text legibility over images.
  - `_MainContentSection` / `_ListingGrid`: Uses `BlocSelector` / `BlocBuilder` narrowly.
  - `_ActionFooter`: Primary pill CTAs (`AppConstants.buttonHeight` `48.0`) with accessible tap areas.
