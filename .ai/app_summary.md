# app_summary.md — WanderStay Project Summary

> **Purpose:** A high-level, non-technical-enough-for-anyone overview of what WanderStay is and why it's built the way it is. Useful for developers ramping up, for the client/owner to sanity-check direction, and for presenting the project (e.g. interviews, stakeholder updates). Updated whenever scope, architecture, or roadmap materially changes.

---

## 1. App Idea

WanderStay is a prototype stay-discovery and reservation app — conceptually similar to Airbnb — that lets users browse, search, and (eventually) reserve places to stay, explore them on a map, communicate with hosts/admins, and curate a personal wishlist of places they're interested in.

It is being built as a **prototype**, meaning the priority is a clean, demonstrable, well-architected slice of the experience rather than a fully production-hardened marketplace from day one — but the codebase is still built to scale, since "prototype" describes the current feature scope, not a license to cut architectural corners.

---

## 2. Business Goals

- Demonstrate a complete, believable stay-booking experience end-to-end: discovery → details → wishlist/booking → communication.
- Show a dual search experience — searching the app's own curated place data *and* searching live via Google Maps — giving users two complementary ways to find a place.
- Provide a real-time communication channel between users and between users and admin, so the app feels alive and supported rather than static.
- Build on an architecture clean enough to extend indefinitely — new features should slot into an existing pattern rather than requiring rework.

---

## 3. Core Features (current scope)

- **Discovery & Search** — browse places; search by local data or by Google Maps.
- **Maps** — view places as markers on a map, see current location, and draw a route (polyline) from current location to a selected destination.
- **Authentication** — Email/password, phone number, Google, and Apple sign-in via Firebase, with Remember Me and Forgot Password.
- **Settings** — language switch (English/Hindi), notification preferences, About section, and general app settings.
- **Messaging** — real-time chat (Firestore-backed, stream-driven) between users and with admin.
- **Wishlist** — save and revisit multiple places of interest.

Additional features (place details, booking/reservation, profile, and others) will be scoped and added to this document and to `app_implementation.md` as the owner introduces them, phase by phase.

---

## 4. Challenges Anticipated

- **Dual search paradigm:** reconciling "search our data" and "search Google Maps" into one coherent UX without confusing the user about what's being searched, and without duplicating place-matching logic.
- **Real-time chat at scale:** keeping a Firestore stream listener efficient (no unnecessary rebuilds, no memory leaks from undisposed subscriptions) while supporting both user-to-user and user-to-admin conversations.
- **Consistent map/location handling across Android & iOS:** permission flows, marker rendering, and polyline drawing differ subtly per platform and must be verified on both.
- **Centralized error handling across two failure sources:** REST/Dio failures and Firebase failures need to converge into one user-facing message system, including deciding snackbar vs. toast and managing message priority.
- **Strict no-hardcoding discipline:** every string, color, spacing value, and asset path must route through constants/theme/localization — a discipline that has to be enforced from Phase 1 onward or it compounds into technical debt fast.
- **Local storage selection:** choosing the right tool (SharedPreferences vs Hive/Isar vs SQLite) per genuine use case rather than defaulting to one tool everywhere.

---

## 5. Technical Decisions (summary — see `architecture.md` for full detail)

| Area | Decision |
|---|---|
| Architecture | MVVM, feature-first folders, clean separation of `data / domain / presentation` |
| State management | Cubit (flutter_bloc); `ValueListenableBuilder`/`ListenableBuilder` only for trivial visual-only state; `setState` banned |
| Navigation | GoRouter |
| Networking | Dio, with full request/response debug logging via a single interceptor |
| Backend | Firebase (Auth, Firestore for chat, Analytics & Crashlytics added only where instructed) |
| Theming | Single light theme (no dark mode), accessed globally via context |
| Localization | English + Hindi, key-based, no inline strings |
| Local storage | Selected per use case (SharedPreferences / Hive / Isar / SQLite), justified at time of use |
| Secure storage | flutter_secure_storage for credentials/tokens |
| Error handling | Centralized failure hierarchy covering both REST status codes and Firebase exception codes |
| Testing | Unit tests per functionality, covering success and failure paths |

---

## 6. Architecture Choices — Why

- **MVVM + Cubit** keeps business logic out of widgets entirely, makes the app unit-testable without spinning up the UI, and matches the team's explicit instruction to avoid `setState` and prefer block-style state management.
- **Feature-first folders** (rather than a single global `screens/`, `models/`, `services/` split) keep each feature self-contained, which scales better as the feature list grows (search, maps, chat, wishlist, booking, settings, auth — six-plus independent surface areas already named).
- **GoRouter** gives declarative, centrally defined routes and built-in support for redirect guards, which the auth-gated parts of this app (login-required screens, "remember me" auto-redirect) will need.
- **Dio with a logging interceptor** was specified directly by the owner for visibility into every network call during development — method, payload, headers, status code — which matters heavily once both REST-style APIs and Firebase calls coexist and something needs debugging.
- **No dark theme, single theme object** simplifies the design system for this version while still avoiding hardcoded styling — the theme is still the single source of UI truth, dark mode is just not one of its variants yet.

---

## 7. Future Roadmap (high-level, to be detailed via `plan.md` per phase)

1. **Phase 1** — Architecture setup: project structure, theme, localization scaffolding, GoRouter setup, DI container, shared widgets, core error/network plumbing.
2. **Phase 2** — Authentication, splash, onboarding, session management.
3. **Phase 3** — Home, discovery, dual search (local + Google Maps), filtering.
4. **Phase 4** — Place details, wishlist, map marking, polyline routing.
5. **Phase 5** — Messaging (Firestore real-time chat, user↔user and user↔admin).
6. **Phase 6** — Settings (localization switch, notifications), profile.
7. **Phase 7+** — Booking/reservation flow, and any further features the owner introduces.

This roadmap will be refined — phases may be reordered or split — as the owner provides more detail feature by feature. Each phase gets its own `plan.md` before any implementation begins.

---

## 8. Performance & Scalability Notes (forward-looking)

- Async/stream usage is expected to avoid unnecessary rebuilds — Cubit's `buildWhen`/`listenWhen`-equivalent state comparison and judicious `BlocSelector` usage will be the mechanism, finalized in Phase 1.
- The Firestore chat stream listener will be scoped per-conversation (not a single global listener) to keep payload size and rebuild scope minimal as the number of conversations grows.
- Local caching (per Section 11 of `architecture.md`) is intended to make repeat screens (home, wishlist) feel instant rather than re-fetching every time, with explicit invalidation rules to be defined per feature.
- Centralizing the network/error layer now (Phase 1) rather than later avoids a costly retrofit once many features depend on inconsistent ad hoc error handling.

---

## Update Log

| Date | Change |
|---|---|
| 2026-06-23 | Initial document created from the project brief. No phases implemented yet. |
