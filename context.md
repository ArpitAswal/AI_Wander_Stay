# Project Context & Architectural Decisions

> **Rule**: Keep this file strictly under 150 lines. Architecture and *why* decisions only — never code snippets or pixel math.

## Stack & Architecture (Source of Truth: `pubspec.yaml` & `CLAUDE.md`)
| Layer | Technology | Purpose |
|---|---|---|
| **Framework** | Flutter (`Dart >=3.5.0 <4.0.0`) | Cross-platform Android & iOS client |
| **Architecture** | Feature-First MVVM | Strict `data` / `domain` / `presentation` isolation per feature |
| **State Management** | `flutter_bloc` + `equatable` + `ValueNotifier` | Event-driven `BLoC`/`Cubit` flows with value-equal states |
| **Navigation** | `go_router` (`MaterialApp.router`) | Declarative routes, nested `AppShell`, deep links |
| **Dependency Injection** | `get_it` (`Injection`) | Singleton service & repository locator |
| **Networking** | `dio` (`DioClient` + interceptors) | HTTP transport, retry, error mapping, key injection |
| **Local Storage** | `shared_preferences` + `flutter_secure_storage` | Tiered flags/preferences and Keychain/Keystore secrets |
| **UI & Theme** | `AppTheme`, `AppColors`, `AppGlassTheme`, `flutter_svg` | M3 palettes + translucent glassmorphism tokens (`Roboto`, `Jakarta`) |
| **Testing** | `flutter_test`, `bloc_test`, `mocktail`, `flutter_lints` | Unit, BLoC state, and widget verification without codegen |

## Folder Structure
| Path | Responsibility |
|---|---|
| `lib/core/constants/` | `AppConstants` (scalar UI/math values only; domain constants get dedicated classes) |
| `lib/core/di/` | `Injection` (`get_it` composition root) |
| `lib/core/extensions/` | `BuildContextExtensions`, `AppButtonExtensions` (`themed*Button`), `AppGlassTheme` (`context.glassTheme`) |
| `lib/core/localization/` | `AppLocalization` + `flutter_localizations` delegates |
| `lib/core/network/` | `ApiConfig`, `DioClient`, `ApiException`, `BaseDto`, interceptors (`ApiKey`, `ErrorMapping`, `Logging`, `Retry`) |
| `lib/core/router/` | `AppRouter`, `AppShell` |
| `lib/core/services/` | Platform bridges & OS services (`LocationService`, `ShareService`, `BiometricAuthService`) |
| `lib/core/storage/` | `PreferencesService`, `SecureStorageService`, `BiometricCredentialStore`, `BaseDao` |
| `lib/core/theme/` | `AppColors`, `AppTextStyles`, `AppTheme` |
| `lib/core/utils/` | `AppValidators`, `LoadingOverlay`, `MessageUtils` (`status_message.dart`), `OrientationPolicy` |
| `lib/core/widgets/` | Shared reusable M3 widgets (`AppTextField`, `AppConfirmDialog`) |
| `lib/features/<feature>/` | `data/` (datasources, DTOs, DAOs, repos), `domain/` (entities, repo contracts), `presentation/` (views, blocs/cubits, widgets) |
| `payment_backend/` | Minimal Node.js serverless endpoints keeping `RAZORPAY_KEY_SECRET` off the client |

## Key Decisions
| Date | Decision | Rationale |
|---|---|---|
| 2026-12 | `flutter_bloc` + `Equatable` over `Provider`/GetX | Supports both simple `Cubit` flows and debounced/stream-heavy `BLoC` booking/search flows |
| 2026-12 | `GoRouter` + `get_it` | Centralizes nested shell tabs, deep linking, and lazy singleton wiring outside widget trees |
| 2026-12 | Separate `AppGlassTheme` extension | Material 3 `ColorScheme` handles opaque roles cleanly while frosted blur/scrims stay isolated in a `ThemeExtension` |
| 2026-12 | Scalar-only `AppConstants` | Keeps UI math separate from asset paths, Firestore collection paths, and API endpoints |
| 2026-12 | Single-class UI primitives (`AppTextField`, `AppValidators`, `AppButtonExtensions`, `LoadingOverlay`, `MessageUtils`) | Centralizes theme overrides, localization-aware validation, blocking action loaders, and priority-preempted feedback |
| 2026-12 | Secrets via `.env` & `.gitignore` | Runtime keys stay out of VCS using `--dart-define-from-file=.env` and gitignored Firebase config files |
| 2026-12 | `sqflite` (`LocalDatabaseService`) + `JsonCacheService` | Relational SQLite handles user profiles & distinct saved stays (`BaseDao`), while sandboxed JSON files cache RapidAPI payloads (`useCache`) |
| 2026-12 | Single-fetch Explore curation & local chip filtering | Explore loads `StayCategory.all` once per city/dates and curates Featured/Top Rated/Budget rails locally to protect RapidAPI quota |
| 2026-12 | Stay Detail (`StayDetailBloc` + `ValueNotifier<int>`) | `/explore/listing/:id` forwards Explore/Search dates & guests into `getHotelDetails`, matches `hotel_id` in cache before falling back to live API (`useCache=false`), and keeps photo-counter updates isolated in `ValueNotifier` |
| 2026-12 | Single-source Wishlist (`SavedStaysCubit` + `SavedHeartScope`) | Every card and detail tile watches only its own `stayId` via `BlocSelector` (`SavedHeartButton` / `SavedHeartScope`), updates optimistically with SQLite + Firestore LWW sync (`users/{uid}/saved_stays/{stayId}`), and confirms removals via dialog |
| 2026-12 | Server-verified Razorpay + atomic Firestore batch | Keeps `RAZORPAY_KEY_SECRET` server-side (`payment_backend/`), commits confirmed bookings while removing paid cart items atomically, and queues offline failures in SQLite `pending_bookings` by `attemptId` |
| 2026-12 | Keychain secrets + masked SQLite/Firestore profiles | Stores raw Govt IDs and 4-digit check-in PINs strictly in platform Keystore/Keychain while syncing only masked identifiers and SHA-256 hashes |
| 2027-01 | Native Biometric bridge over `local_auth` | Uses `androidx.biometric:biometric:1.4.0` and iOS `LocalAuthentication` directly for typed outcomes, with single-active-user Keystore/Keychain isolation across Soft vs. Hard Logout (app-gated by native biometric verification) |
| 2027-01 | In-place account deletion & booking retention | Clears auth-scoped user data (wishlist, cart, Booking Profile) with silent/in-place re-authentication before deleting the Firebase user, while keeping booking records for tax and dispute compliance |

## Current Focus
- Phase 5 (Stay Detail & Deep Linking), Phase 6 (Wishlist & Firestore sync), and Phase 7 (Cart, Checkout, Booking Profile, Razorpay Payment & Trips) are complete.
