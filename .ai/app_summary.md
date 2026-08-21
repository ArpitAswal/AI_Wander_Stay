# app_summary.md — WanderStay Project Summary

> **Purpose:** A high-level, non-technical-enough-for-anyone overview of what WanderStay is and why it's built the way it is. Useful for developers ramping up, for the client/owner to sanity-check direction, and for presenting the project (e.g. interviews, stakeholder updates). Updated whenever scope, architecture, or roadmap materially changes.

---

## 1. App Idea

WanderStay is a prototype stay-discovery and reservation app — conceptually similar to Airbnb — that lets users browse, search, and (eventually) reserve places to stay, explore them on a map, communicate with hosts/admins, and curate a personal wishlist of places they're interested in.

It is being built as a **prototype**, meaning the priority is a clean, demonstrable, well-architected slice of the experience rather than a fully production-hardened marketplace from day one — but the codebase is still built to scale, since "prototype" describes the current feature scope, not a license to cut architectural corners.

---

## 2. Business Goals

- Demonstrate a complete, believable stay-booking experience end-to-end: discovery → details → wishlist/booking → communication.
- Seed empty Home searches from the device country during bootstrap while still letting users search destinations explicitly.
- Provide a real-time communication channel between users and between users and admin, so the app feels alive and supported rather than static.
- Build on an architecture clean enough to extend indefinitely — new features should slot into an existing pattern rather than requiring rework.

---

## 3. Core Features (current scope)

- **Discovery & Search** — browse places; search by local data, and seed empty Home searches from the device country during bootstrap after the native permission prompt.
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
- **First-run location consent:** the app needs to ask for location permission early enough to seed the default Home query, but gently enough that the user still understands why the request exists.
- **Centralized error handling across two failure sources:** REST/Dio failures and Firebase failures need to converge into one user-facing message system, including deciding snackbar vs. toast and managing message priority.
- **Strict no-hardcoding discipline:** every string, color, spacing value, and asset path must route through constants/theme/localization — a discipline that has to be enforced from Phase 1 onward or it compounds into technical debt fast.
- **Local storage selection:** choosing the right tool (SharedPreferences vs Hive/Isar vs SQLite) per genuine use case rather than defaulting to one tool everywhere.

---

## 5. Technical Decisions (summary — see `architecture.md` for full detail)

| Area | Decision |
|---|---|
| Architecture | MVVM, feature-first folders, clean separation of `data / domain / presentation` |
| State management | Bloc/Cubit (flutter_bloc); Cubit for straightforward reactive state, full Bloc where a flow has multiple distinct trigger events or a multi-step sequence (e.g. `SplashBloc`, `AuthBloc`); `ValueListenableBuilder`/`ListenableBuilder` only for trivial visual-only state; `setState` banned |
| Navigation | GoRouter |
| Networking | Dio, with full request/response debug logging via a single interceptor |
| Backend | Firebase (Auth, Firestore for chat, Analytics & Crashlytics added only where instructed) |
| Theming | Light theme is the active, designed theme. A dark theme is also structurally wired (`ThemeMode.system`) as future-proofing, but is not yet an active/promoted feature — no toggle, no dark-mode-specific design pass |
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

## 7. Phase Roadmap (build → test → confirm, one phase at a time)

This roadmap is intentionally broken into small, independently testable chunks rather than broad feature groups. Each phase produces something that can actually be run and checked before the next phase starts. Only the **current** phase gets a detailed `plan.md`; later phases are placeholders here until we reach them — they may be split further or reordered as we learn more.

| Phase | Goal | What "done" looks like (testable outcome) |
|---|---|---|
| **1** | App skeleton: `main.dart`, theme, constants, basic GoRouter navigation between placeholder screens, folder structure | App builds and runs on a device/emulator; tapping between 2–3 placeholder screens works; no hardcoded styling anywhere |
| **2** | Splash screen + onboarding screens (real content, data-driven onboarding, bootstrap state machine) | ✅ Done — app launches, `SplashBloc` resolves clear-install/onboarding/session/verification state, onboarding is fully data-driven |
| **3** | Authentication: Sign Up, Sign In, Sign Out, Email Verification, Forgot Password, Remember Me, Google + Apple Sign-In | ✅ Done — full auth flow built and tested: Email/Password, Google Sign-In v7, Apple Sign-In (both platforms), Email Verification with lifecycle-resume check, Forgot Password, Remember Me (credentials to SecureStorage). Four flat sibling routes with independent `AuthBloc` per screen. |
| **4** | Navigation shell with bottom nav, theme toggle, language toggle, Home + Profile real screens, section stubs | ✅ Done — `StatefulShellRoute` with `NavigationBar`, `ThemeCubit` Light/Dark toggle + persistence, `LocalizationCubit` persistence, fade transitions, all text localized, theme/locale persisted across restarts. |
| **5** | Home screen real data: Booking.com RapidAPI destination lookup + hotel search, with a location-backed default query, shown as a list of place cards | Home screen shows real Booking.com results for a featured destination and user-entered searches |
| **6** | Search (local data via Booking.com RapidAPI) | A dedicated search screen/flow works against the same Booking.com data, with filtering as scoped at that time |
| **7** | Search via Google Maps | A maps-based search pathway is built and connected to live place data |
| **8** | Search via Google Maps + Map screen with markers | Map renders, shows current location, shows place markers |
| **9** | Polyline routing (current location → selected destination) | Selecting a destination on the map draws a route line from current location |
| **10** | Place details screen | Tapping a place from Home/Search opens a details screen with its real data |
| **11** | Wishlist | User can add/remove places from a wishlist and see it persist |
| **12** | Messaging (Firestore real-time chat) | User-to-user and user-to-admin chat works with live updates |
| **13** | Settings (localization switch, notifications, About) | Switching language actually changes app text; notification toggle persists |
| **14+** | Booking/reservation, Profile, and anything else introduced later | Scoped when we get there |

This table will be adjusted — split, merged, reordered — as we go. It is a sequencing guide, not a locked contract.

---

## 8. Performance & Scalability Notes (forward-looking)

- Async/stream usage is expected to avoid unnecessary rebuilds — Cubit's `buildWhen`/`listenWhen`-equivalent state comparison and judicious `BlocSelector` usage will be the mechanism, finalized in Phase 1.
- The Firestore chat stream listener will be scoped per-conversation (not a single global listener) to keep payload size and rebuild scope minimal as the number of conversations grows.
- Local caching (per Section 11 of `architecture.md`) is intended to make repeat screens (home, wishlist) feel instant rather than re-fetching every time, with explicit invalidation rules to be defined per feature.
- Centralizing the network/error layer now (Phase 1) rather than later avoids a costly retrofit once many features depend on inconsistent ad hoc error handling.
- Location permission and the stored fallback Home query are isolated from the visible search UI, so future changes to the seeding strategy do not require a redesign of the Home screen.

---

## Update Log

| Date | Change |
|---|---|
| 2026-06-23 | Initial document created from the project brief. No phases implemented yet. |
| 2026-06-25 | Roadmap restructured from 6 broad feature-group phases into 16 smaller, independently testable phases per owner's request — each phase now has a concrete "done looks like" check rather than a feature bundle. |
| 2026-06-27 | Phase 2 marked done. Roadmap phases 3–5 (originally "SignUp/SignIn UI only," "Firebase wiring," "Forgot Password + extra providers") consolidated into a single Phase 3 "Authentication" — the full auth flow is being built and tested as one coherent unit, not staged UI-first-then-wired-later. Remaining phases renumbered accordingly (old 6–16+ → new 4–14+). State management and theming rows in the Technical Decisions table corrected to reflect real usage (Bloc *and* Cubit; dark theme wired but inactive). |
| 2026-06-27 | **Phase 3 complete**. Full authentication flow: Email/Password, Google Sign-In v7, Apple Sign-In (both platforms), Email Verification (lifecycle-resume check, hybrid data recovery), Forgot Password, Remember Me. Route structure simplified from nested-shared-Bloc design to four flat sibling routes with independent `AuthBloc` per screen. `architecture.md` Section 10.2 corrected to document the actual flat design. |
| 2026-06-28 | **Phase 4 complete**. Navigation shell via `StatefulShellRoute` with `NavigationBar` (Material 3), five branch tabs (Home, Categories, Map, History, Profile). `ThemeCubit` introduced with Light/Dark toggle and SharedPreferences persistence. `LocalizationCubit` extended with English/Hindi persistence. Home greeting + CTA, Profile with toggles and Sign Out, section stubs with empty states. Fade transitions via `AnimatedBranchContainer`. Route logger refactored to exact path equality. All text localized, all styling from theme. |
| 2026-08-20 | Booking.com Home discovery updated to use a hidden default country query from the device after a dedicated location-permission screen. The app now asks for location access with a clear explanation, stores the resolved country query, and falls back safely when permission is denied. |
