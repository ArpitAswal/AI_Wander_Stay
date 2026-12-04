---
description: Generate or update project documentation — context.md, README.md, or CHANGELOG.md — with strict quality gates that prevent implementation bloat and stale claims.
---

## Step 0 — Quality Gate (Mandatory — Run Before Any Write)

Load `skills/context-and-decisions/SKILL.md` and pass every piece of information through its three filters:

1. **WHY vs WHAT**: Include architectural rationale (why a technology was chosen). Reject implementation mechanics (widget names, pixel math, blur/opacity values).
2. **Stability**: Include decisions stable over months. Reject volatile data (`.env` keys, pricing tiers, sprint-specific details).
3. **Audience**: Include content that orients a developer to WanderStay's architecture. Reject OS history tutorials and blog-style Q&A sections.

**If any information fails any filter → reject it. Do not write it into the document.**

---

## Step 1 — Identify Target Document

| Document | Trigger | Persona to Load |
|---|---|---|
| `context.md` | New library added, architectural pattern changed, phase shift | `personas/documentation-writer.md` |
| `CHANGELOG.md` | New version released, feature merged, bug shipped | `personas/documentation-writer.md` |
| `README.md` | Verified setup steps, `--dart-define-from-file=.env` keys, or active features changed | `personas/documentation-writer.md` |

---

## Step 2 — Read Current State & Ground Truth

1. Read the full current content of the target file.
2. Read `context.md`, `pubspec.yaml`, and `CLAUDE.md` — always treat `pubspec.yaml` + `CLAUDE.md` + `lib/` as the source of truth rather than copying unverified legacy claims from an old `README.md`.
3. For `CHANGELOG.md`: run `git log --oneline -20` and distil through the quality gate before writing.

---

## Step 3 — Apply Per-Document Gates & Review

- **`context.md`**: Only *why* decisions, zero code snippets or pixel/opacity literals, strictly **under 150 lines**.
- **`CHANGELOG.md`**: User-visible outcomes only; no internal class/variable names (`glassSurface`, `StayBloc`), no GitHub artifact boilerplate.
- **`README.md`**: No real secrets, no duplicate feature sections, no OS history tutorials; verify setup commands (`flutter run --dart-define-from-file=.env`).
- Re-read the full updated file against Filters 1–3 before reporting.

---

## Step 4 — Report and Stop for Review

Summarize what changed, what bloat/stale claims were rejected, and `context.md` line count. Stop for user review.
