# app_implementation.md — WanderStay Feature & Screen Tracker

> **Purpose:** This file reflects the *current, actual* state of implementation — not the plan, not the ambition. Every screen and feature gets an entry. Entries move from "Pending" to "In Progress" to "Implemented" only when real work has landed, and this file is updated in the same response as any code change.

**Legend:** 🔲 Pending · 🟡 In Progress · ✅ Implemented

---

## Feature Index

| # | Feature | Status |
|---|---|---|
| 1 | Splash & App Bootstrap | 🔲 Pending |
| 2 | Onboarding | 🔲 Pending |
| 3 | Authentication (Sign Up / Sign In) | 🔲 Pending |
| 4 | Session Management (Remember Me / Forgot Password) | 🔲 Pending |
| 5 | Home / Place Discovery | 🔲 Pending |
| 6 | Search (Local Data) | 🔲 Pending |
| 7 | Search (Google Maps) | 🔲 Pending |
| 8 | Map & Location Marking | 🔲 Pending |
| 9 | Polyline Routing (Current Location → Destination) | 🔲 Pending |
| 10 | Place Details | 🔲 Pending |
| 11 | Wishlist | 🔲 Pending |
| 12 | Booking / Reservation Flow | 🔲 Pending |
| 13 | Messaging (User ↔ User, User ↔ Admin) | 🔲 Pending |
| 14 | Settings (Localization, Notifications, About) | 🔲 Pending |
| 15 | Profile | 🔲 Pending |

> No feature has been implemented yet. This index will be filled in as phases complete. Below, each feature has a placeholder entry with the template that will be completed once that feature is actually built.

---

## 1. Splash & App Bootstrap
**Status:** 🔲 Pending

- **Screen purpose:** —
- **Features available:** —
- **User flow:** —
- **APIs used:** —
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** —
- **Pending features:** Entire feature pending Phase 1/2 build-out.

---

## 2. Onboarding
**Status:** 🔲 Pending

- **Screen purpose:** —
- **Features available:** —
- **User flow:** —
- **APIs used:** —
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** —
- **Pending features:** Entire feature pending build-out.

---

## 3. Authentication (Sign Up / Sign In)
**Status:** 🔲 Pending

- **Screen purpose:** Allow new and returning users to create an account or log in via Email/Password, Phone Number (OTP), Google, or Apple, through Firebase Auth.
- **Features available:** —
- **User flow:** —
- **APIs used:** Firebase Authentication (planned)
- **State management used:** Cubit (planned)
- **Navigation flow:** —
- **Dependencies:** Firebase project configuration, GoogleSignIn/AppleSignIn platform setup (both Android & iOS)
- **Pending features:** Entire feature pending build-out, including Remember Me and Forgot Password sub-flows.

---

## 4. Session Management (Remember Me / Forgot Password)
**Status:** 🔲 Pending

- **Screen purpose:** —
- **Features available:** —
- **User flow:** —
- **APIs used:** —
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** Depends on Feature 3 (Authentication).
- **Pending features:** Entire feature pending build-out.

---

## 5. Home / Place Discovery
**Status:** 🔲 Pending

- **Screen purpose:** —
- **Features available:** —
- **User flow:** —
- **APIs used:** —
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** —
- **Pending features:** Entire feature pending build-out.

---

## 6. Search (Local Data)
**Status:** 🔲 Pending

- **Screen purpose:** Search across the app's own place-data items — sourced from the **Amadeus Hotel List + Hotel Search v3 APIs** (chained: city/geocode lookup → live offers), not a hardcoded local dataset. "Local data" here means "our app's data source," as distinct from Feature 7's direct Google Maps search.
- **Features available:** —
- **User flow:** —
- **APIs used:** Amadeus Hotel List API (`/v1/reference-data/locations/hotels/by-city` or `by-geocode`) + Amadeus Hotel Search v3 (`/v3/shopping/hotel-offers`), orchestrated together in one use case.
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** Depends on Feature 5 data source; depends on the Amadeus OAuth2 token layer set up in Phase 1.
- **Pending features:** Entire feature pending build-out; the exact UI merge between "our data" search and Maps search (Feature 7) to be clarified with owner when this phase is scoped.

---

## 7. Search (Google Maps)
**Status:** 🔲 Pending

- **Screen purpose:** Search for places directly via Google Maps Places API/SDK as a second search pathway, distinct from local data search.
- **Features available:** —
- **User flow:** —
- **APIs used:** Google Maps Places API (planned)
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** Google Maps API key (platform setup for Android & iOS), billing-enabled Google Cloud project.
- **Pending features:** Entire feature pending build-out; owner to clarify how local-data search and Maps search relate/merge in the UI.

---

## 8. Map & Location Marking
**Status:** 🔲 Pending

- **Screen purpose:** Display a map with markers for available places and the user's current location.
- **Features available:** —
- **User flow:** —
- **APIs used:** Google Maps SDK, device geolocation (planned)
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** Location permission (Android + iOS), Google Maps API key.
- **Pending features:** Entire feature pending build-out.

---

## 9. Polyline Routing (Current Location → Destination)
**Status:** 🔲 Pending

- **Screen purpose:** Draw a route line between the user's current location and a selected destination place.
- **Features available:** —
- **User flow:** —
- **APIs used:** Google Directions API or Maps SDK polyline utilities (planned)
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** Depends on Feature 8 (Map & Location Marking).
- **Pending features:** Entire feature pending build-out.

---

## 10. Place Details
**Status:** 🔲 Pending

- **Screen purpose:** —
- **Features available:** —
- **User flow:** —
- **APIs used:** —
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** —
- **Pending features:** Entire feature pending build-out.

---

## 11. Wishlist
**Status:** 🔲 Pending

- **Screen purpose:** Let the user save multiple places/items to a personal wishlist for later viewing.
- **Features available:** —
- **User flow:** —
- **APIs used:** —
- **State management used:** Cubit (planned)
- **Navigation flow:** —
- **Dependencies:** Depends on place data structure from Features 5–7.
- **Pending features:** Entire feature pending build-out; storage mechanism (local cache vs Firestore-synced) to be decided in that phase.

---

## 12. Booking / Reservation Flow
**Status:** 🔲 Pending

- **Screen purpose:** —
- **Features available:** —
- **User flow:** —
- **APIs used:** —
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** —
- **Pending features:** Entire feature pending build-out; not yet detailed by owner.

---

## 13. Messaging (User ↔ User, User ↔ Admin)
**Status:** 🔲 Pending

- **Screen purpose:** Real-time chat between users and between a user and the admin.
- **Features available:** —
- **User flow:** —
- **APIs used:** Firebase Firestore (stream listener for real-time updates)
- **State management used:** Cubit (planned), driven by a Firestore stream subscription
- **Navigation flow:** —
- **Dependencies:** Firestore data structure/collection design (to be defined in that phase), Firebase Auth (to identify sender/receiver).
- **Pending features:** Entire feature pending build-out.

---

## 14. Settings (Localization, Notifications, About)
**Status:** 🔲 Pending

- **Screen purpose:** Central place for app preferences — language switch (English/Hindi), notification allow/disallow, About section, and other app settings.
- **Features available:** —
- **User flow:** —
- **APIs used:** Device notification permission APIs (planned)
- **State management used:** Cubit (planned) for locale and notification preference state
- **Navigation flow:** —
- **Dependencies:** Localization setup (Section 9 of `architecture.md`), notification permission handling on both Android & iOS.
- **Pending features:** Entire feature pending build-out.

---

## 15. Profile
**Status:** 🔲 Pending

- **Screen purpose:** —
- **Features available:** —
- **User flow:** —
- **APIs used:** —
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** —
- **Pending features:** Not yet detailed by owner; entire feature pending scoping and build-out.

---

## Update Log

| Date | Change |
|---|---|
| 2026-06-23 | Initial document created. All features scoped at a high level from the project brief; nothing implemented yet. |
