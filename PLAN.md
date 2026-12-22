# WanderStay — Project Roadmap & Implementation Plan

## Phase 0: Foundations & Project Setup
- [x] Initialize clean Flutter project (`wanderstay`)
- [x] Configure `pubspec.yaml` with commented dependencies (`Dio`, `flutter_bloc`, `go_router`, `get_it`, `flutter_native_splash`, `shared_preferences`, `flutter_secure_storage`, etc.)
- [x] Set up `assets/` directory structure (`assets/app_images/`, `assets/app_fonts/plus_jakarta_sans/`, plus `AppAssets` in `lib/core/constants/app_assets.dart`)
- [x] Configure native splash screen (`flutter_native_splash.yaml`) + `FlutterNativeSplash.preserve/remove` + Flutter `SplashScreen`
- [x] Implement centralized core utils in `lib/core/`:
  - [x] `AppColors`, `AppTheme` (Material 3 Light/Dark), & `AppGlassTheme` (`ThemeExtension`)
  - [x] `AppTextStyles` (15 M3 baseline type-scale tokens with global `Jakarta` font)
  - [x] `AppConstants` (UI/glass scalars, M3 breakpoints, transition defaults)
  - [x] `AppExtensions` (`BuildContext` theme, orientation, 5 M3 window-size classes with enums in `lib/core/enums/window_size_enums.dart`, `context.appNavigator`, `String` helpers)
  - [x] `AppLocalization` (English `en` & Hindi `hi` ARB `flutter gen-l10n`)
- [x] Configure `GoRouter` base skeleton (`AppRouter.create` factory in `get_it`, `errorBuilder` fallback, `AppRoutes`/`AppRouteNames`, `AppNavigator`/`GoRouterAppNavigator`, `AppTransition`/`AppTransitionPageBuilder`, `AppNavigationObserver`, `AppShell` with Mobile `NavigationBar` vs Tablet `NavigationRail`, and bare placeholder screens)

## Phase 1: Onboarding Flow ✅
- [x] Native splash and Flutter `SplashScreen` route
- [x] `PreferencesService` key for `onboarding_completed` (local only + `android:allowBackup="false"`)
- [x] First-launch decision: show onboarding when the flag is missing or unreadable
- [x] Onboarding carousel (`OnboardingCubit`)
- [x] Stacked layout: phone and tablet portrait (tablet content max width 560, Skip in a fixed top row, primary button pinned)
- [x] Split layout: tablet landscape, width ≥ 600 (6:5 hero and content, content max width 440, button pinned)
- [x] Narrow-landscape fallback to stacked when the content pane is under 320dp (optional)
- [x] Onboarding images (`assets/app_images/`) and copy in `AppLocalization`
- [x] Handoff to `/auth` with fade transition (placeholder screen allowed)

## Phase 2: Authentication ✅
- [x] Firebase packages (`firebase_core`, `firebase_auth`, `cloud_firestore`)
- [x] Auth Gate (`AuthScreen` / `AuthGateCard`) with `from` redirect preservation and modal close behavior
- [x] Email sign-up and sign-in (`FirebaseAuthRepositoryImpl`, `SignUpCubit`, `SignInCubit`, `SignUpScreen`, `SignInScreen`)
- [x] "Remember me" credential persistence (`PreferencesService` flag/email + `SecureStorageService` encrypted password)
- [x] `PasswordPolicy` and `AppValidators`
- [x] `SessionCubit` (`guest`, `unverified`, `verified`), `signOut` (`onSignOutCleanup`), `refreshUser`, `discardUnverifiedAccount`
- [x] `RouterRefreshStream`, `AppRouteGuard`, auth routes (`/auth`, `/auth/sign-in`, `/auth/sign-up`, `/auth/sign-in/forgot`, `/verify-email`, `/legal/:document`)
- [x] Startup bootstrap three-state onboarding read and Keychain reconciliation (`main.dart` + `SessionCubit.bootstrap`)
- [x] Forgot password (`ForgotPasswordCubit`, `ForgotPasswordScreen`, 60 s resend cooldown)
- [x] Email verification (`EmailVerificationCubit`, `EmailVerificationScreen`, reload on resume and button, 60 s resend cooldown, 3 min spam hint, discard/sign-out fallback)
- [x] Legal screen (`LegalDocumentScreen` rendering Terms & Privacy from markdown)
- [x] Profile sign-out with confirmation dialog (`AppConfirmDialog`)
- [x] Centralized UX primitives (`AppTextField`, `LoadingOverlay`, `MessageUtils`, `AppButtonExtensions`)

## Phase 2.5: App Settings & Dual-Database User Profile ✅
- [x] `AppSettingsCubit` (theme and language, persisted, read synchronously before `runApp`)
- [x] `PreferencesService` keys for theme (`settings.theme_mode`) and locale (`settings.locale`)
- [x] Hindi font (`NotoSansDevanagari`) and localized error keys (`AuthErrorKey`, `ProfileSyncErrorKey`) across auth & profile screens
- [x] Profile preferences & identity UI (`ProfileScreen`, `ProfileUserCard`, theme segmented button, language sheet, `package_info_plus` version footer)
- [x] Dual-database user profile persistence (`Cloud Firestore` `users/{uid}` via `FirestoreUserDao` + on-device `SQLite` via `sqflite` / `LocalDatabaseService` / `LocalUserDao`)
- [x] `UserProfileRepository` & app-wide `UserProfileCubit` (cache-first sync, non-destructive merge, sign-out local wipe, account-discard cloud+local delete)
- [x] `ProfileUserCard` avatar `photoUrl` with initials fallback + localized linked provider chips (`Email` / `ईमेल`, `Google`)
- [x] Actionable sync/permission error surfacing (`AuthErrorBanner` + `MessageUtils` toasts with `support@wanderstay.app` contact)

## Phase 3: Social Login 🚧
- [x] Google Sign-In (`google_sign_in`, `GoogleSignInClientImpl`, `SocialAuthCubit`, `SocialAuthSection`) with in-memory pending-link handling (`account-exists-with-different-credential` -> `linkWithCredential`) and provider sign-out parity
- [x] iOS Google Sign-In native setup (`GoogleService-Info.plist` + `REVERSED_CLIENT_ID` URL scheme in `ios/Runner/Info.plist`)
- [ ] Android Google Console SHA-1/SHA-256 fingerprint registration + refreshed `google-services.json` (`client_type: 1`), Firestore Console `users/{uid}` rules update, and live device verification
- [-] Sign in with Apple (intentionally deferred until an Apple Developer account is available; mandatory on iOS App Store if Google is offered)

## Phase 4: Explore Home (Booking.com RapidAPI + Local JSON Cache) ✅
### 4.1 Listings data, networking & location
- [x] `DioClient` with RapidAPI key injector (`--dart-define=RAPIDAPI_KEY`), header-masking logging, GET retry, and `ApiException` mapping
- [x] `JsonCacheService` (`path_provider` private cache dir) & `ExploreCacheDataSource` with `AppConstants.useExploreCache` toggle and `rapidAPIJson/` seed fallback
- [x] `GeolocatorLocationService` handling OS location permissions cleanly with `ApiConfig.defaultCountry` (`India`) & `ApiConfig.defaultCity` (`Mumbai`) fallback
- [x] Entities & DTOs (`DestinationItem`, `StayListing`, `ExploreFilterCategory`, `DestinationDto`, `HotelListingDto`, `FilterCategoryMapper`) with `0–10` -> `0–5 ★` review mapping, review counts, and `grossPrice / nights` calculation
- [x] `BookingRemoteDataSource` + factory-registered `ExploreRepository` (`searchDestination` with strict country filtering, `getFilter`, `getSortBy`, `searchHotels` with single-fetch local curation & category filtering)
### 4.2 Explore home UI & tests
- [x] Event-driven `ExploreBloc` + localized greeting, pinned `Where to?` search pill (capped `640dp`) + pinned `ht_id` filter chips, M3 calendar `showDateRangePicker`, OS location chip, and `RefreshIndicator` cache bypass
- [x] Destination carousel, stay carousels, adaptive 2-column (`Medium`) / 3-column (`Expanded+`) Featured grid, locale/settings-aware currency formatting, image loading/error placeholders, and 48dp accessible heart & map-pin targets
- [x] Skeletons, per-section retry tiles, `"Showing saved results"` JSON cache provenance indicator, and guest login CTA card
- [x] Stub route pushed above shell for `/explore/listing/:id` (and full `/explore/search`, `/explore/section/:key`, `/explore/destinations` routes)
- [x] English & Hindi localizations + 1.3x font-scale widget tests (`ExploreBloc`, `ExploreScreen`, `ExploreSectionScreen`, `ExploreDestinationsScreen`, `ExploreRepository`, `DioClient`, `LocationService`, `JsonCacheService`)
### 4.3 Search Screen (`/explore/search`), "See all" & Filter Sheet
- [x] `ExploreSearchBloc`, `ExploreSearchScreen` (shared-element/slide-up transition, adaptive 1/2/3-column results, pagination footer, cause-specific empty states, 5-item shimmer immediately on submit)
- [x] `"See all"` destination grid (`/explore/destinations`) and single-column stay section screens (`/explore/section/:key`) with 5-card Explore home previews & skeletons
- [x] Search clear behaviour (`✕` clears text only; Search starts fresh with active/device default destination)
- [x] `429` handling without auto-retry; quota-aware pagination and single-page local sort
- [x] `getSortBy` & `getFilter` integration (`Recommended`, `Popularity`, `Rating High/Low`, `Price Low/High`) + `ExploreSearchFilterSheet` (Dates picker, Rooms `1–8`, Adults `1–16`, Budget `RangeSlider`)
- [x] `ExploreSearchSuggestionsOverlay` (last 5 distinct recent searches shown on typing, dismissed on clear/submit)
- [x] `ExploreSearchBloc` & `ExploreSearchScreen` unit/widget tests (`explore_search_bloc_test.dart`, `explore_search_screen_test.dart`)

## Wishlist / Saved Stays (Tracked Separately)
- [x] SQLite `saved_stays` foundation (`LocalSavedStaysDao`, `SavedStaysRepository`, app-wide `SavedStaysCubit` driving distinct wishlist heart states across cards)
- [ ] Saved / Wishlist UI screen (`/saved`) and wishlist management flows (pending)

## Phase 5: Stay Detail, Cart & Test Booking
### 5.1 Stay data & Detail Screen (`/explore/listing/:id`)
- [x] `getHotelDetails` remote datasource + cache-first repository lookup matching tapped `hotel_id` (both device cache & bundled `rapidAPIJson/getHotelDetails.json`), passing `hotel_id`, Explore/Search `arrival_date` & `departure_date`, plus optional `adults` & `room_qty` (zero editable date picker inside detail screen)
- [x] Friendly localized unavailable view (`StayDetailUnavailableView`) + Go back CTA when `useCache == true` and tapped `hotel_id` is absent from cache
- [x] `StayDetails` & `StayRoomOption` domain entities + `HotelDetailsDto` (`data`, `rooms[].photos`, `block[]`, `facilities_block`, `hotel_facilities`, `property_highlight_strip`, `paymentterms`, `hotel_important_information_with_codes`)
- [x] Event-driven `StayDetailBloc` (`StayDetailStarted`, `StayDetailRetried`) + `ValueNotifier<int>` gallery photo counter + sticky horizontal bottom bar (formatted nightly/total price left, `Book stay` primary button right) + wishlist heart sync + 429/offline error handling & unit/bloc/widget tests
[ ] Pull to refresh replaces the cache entry for that search & client-side room recount estimation
[ ] Multi-currency detail refresh tied to app language/currency selector
### 5.2 Stay detail actions
- [x] Wishlist heart, synced with cards across Explore/Section/Search (device SQLite database)
- [x] Full details: photo gallery, highlights, amenities, room cards, cancellation & prepayment policies, important info, spoken languages
[ ] Full-screen photo viewer, `share_plus` share sheet, and Firestore cart add/remove flows
### 5.3 Test booking
[ ] Booking summary: room, dates, guests, price breakdown, cancellation policy, app currency
[ ] Price re-checked with the API before payment; if the price or availability changed, show the new total and ask the guest to confirm
[ ] Booking blocked when the response has no room offer for the chosen dates
[ ] Guest details prefilled from the account; Terms and Privacy links
[ ] Book requires a verified account; guests go to sign-in, unverified users go to verification, both return to the booking
[ ] Test payment with success and failure paths
[ ] Booking saved to Firestore only after successful payment, with stay ID and details snapshot
[ ] Confirmation screen