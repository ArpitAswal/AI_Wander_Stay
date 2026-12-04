---
name: context-and-decisions
description: Protocol for updating context.md, README.md, and CHANGELOG.md with quality-gated, architecture-level content only. Prevents implementation bloat in all project documentation.
---

# Context & Decisions Skill

Execute this skill whenever a major architectural decision is made, a new core library is integrated, the project phase changes, or any project documentation file needs updating.

---

## ⛔ STEP 0 — Quality Classifier (Run Before Every Write)

Before writing a single word to any documentation file, classify each piece of information through the three filters below. **Reject anything that fails.**

### Filter 1 — WHY vs WHAT Test
Ask: *Does this explain a technology choice or trade-off (WHY), or does it describe implementation mechanics (WHAT)?*

| ✅ INCLUDE (WHY) | ❌ REJECT (WHAT) |
|---|---|
| "Chose `flutter_bloc` over `Provider` for event-driven booking/search" | "Using `BlocSelector<StayBloc, StayState, bool>`" |
| "Isolated frosted tokens in `AppGlassTheme` outside M3 `ColorScheme`" | "`glassBlurSigma: 20.0`, `glassLightSurfaceOpacity: 0.86`" |
| "Enforced adaptive phone vs tablet shells via `AppShell`" | "38% left pane, 62% right pane split" |

### Filter 2 — Stability Test
Ask: *Is this information stable over months, or will it change with the next sprint?*

| ✅ INCLUDE (Stable) | ❌ REJECT (Volatile) |
|---|---|
| "`GoRouter` owns declarative nested shell navigation" | "Current task: fixing button radius on Tuesday" |
| "Secrets injected via `--dart-define-from-file=.env`" | "Actual `.env` keys, OAuth IDs, or API pricing tiers" |
| "Source of truth is `pubspec.yaml` + `CLAUDE.md` + `lib/`" | "Outdated features copied from legacy `README.md`" |

### Filter 3 — Audience Test
Ask: *Does this help a developer understand the architecture, or does it teach them general OS/framework history?*

| ✅ INCLUDE | ❌ REJECT |
|---|---|
| "Requests coarse/fine location to seed default country stays" | "How Android runtime permission dialogs evolved in API 23" |
| "Private `.env` & Firebase configs stay untracked via `.gitignore`" | "How Git ignore globbing works" |

---

## Step 1 — Read Before Writing
1. Locate and read the target file (`context.md`, `README.md`, or `CHANGELOG.md`) in full.
2. Verify facts against `pubspec.yaml`, `CLAUDE.md`, and `lib/` before writing (do not propagate stale `README.md` text).
3. If `context.md` does not exist, create it using: Stack & Architecture → Folder Structure → Key Decisions → Current Focus.

---

## Step 2 — Per-Document Writing Rules

### `context.md` Rules
- **Allowed**: Technology name, alternative rejected, rationale in one sentence.
- **Forbidden**: Widget class names, pixel values, layout percentages, blur/opacity literals, and source code snippets.
- **Format**: `YYYY-MM | Decision title | One-sentence rationale`.
- **Length gate**: Strictly **under 150 lines**. Prune stale "Current Focus" items before adding new rows if near the cap.

### `CHANGELOG.md` Rules
- Keep-a-Changelog format (`## [version] - YYYY-MM-DD` → `Added / Changed / Fixed / Removed`).
- **Fixed entries describe user-visible behavior**, never internal class/variable names.
- **No pixel math**, no hardcoded `.env`/API details, no GitHub release artifact boilerplate (link to Releases page).

### `README.md` Rules
- Verify setup steps (`flutter run --dart-define-from-file=.env`), `pubspec.yaml` packages, and `.env.example` keys directly before editing.
- No duplicate feature sections; no OS history tutorials; no real keys.

---

## Step 3 — Prune & Report
1. Re-read the full file against Filters 1–3.
2. Confirm `context.md` stays under 150 lines.
3. Report lines added/removed and any rejected bloat items.
