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
- [x] **Native Biometric Sign-In**: `BiometricAuthService` (`androidx.biometric:biometric:1.4.0` on Android + `LocalAuthentication` on iOS), single-active-user `BiometricCredentialStore` (wipes prior user on manual cross-account/cross-provider login), **Preferences → Biometric Sign-In** toggle, quick-login CTAs on Auth/Sign-In, Soft Logout retention vs. Hard Logout clear hook, and timeout-guarded parallel sign-out cleanup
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
- [x] Saved / Wishlist UI screen (`/saved`) and wishlist management flows (see Phase 6 below)

## Phase 5: Stay Detail & Deep Linking ✅
### 5.1 Stay data & Detail Screen (`/explore/listing/:id`)
- [x] `getHotelDetails` remote datasource + cache-first repository lookup matching tapped `hotel_id` (both device cache & bundled `rapidAPIJson/getHotelDetails.json`), passing `hotel_id`, Explore/Search `arrival_date` & `departure_date`, plus optional `adults` & `room_qty` (zero editable date picker inside detail screen)
- [x] Friendly localized unavailable view (`StayDetailUnavailableView`) + Go back CTA when `useCache == true` and tapped `hotel_id` is absent from cache
- [x] `StayDetails` & `StayRoomOption` domain entities + `HotelDetailsDto` (`data`, `rooms[].photos`, `block[]`, `facilities_block`, `hotel_facilities`, `property_highlight_strip`, `paymentterms`, `hotel_important_information_with_codes`)
- [x] Event-driven `StayDetailBloc` (`StayDetailStarted`, `StayDetailRetried`, `StayDetailRoomQtyChanged`) + `ValueNotifier<int>` gallery dot indicator + sticky horizontal bottom bar (formatted nightly/total price left, `Book stay` primary button right) + wishlist heart sync + 429/offline error handling & unit/bloc/widget tests
- [x] Client-side room recount estimation (`StayDetailRoomQtyChanged` + `AppQuantityStepper` live room & price recalculation)
- [x] Localized currency & number formatting on Stay Detail
### 5.2 Stay detail actions & Deep Linking
- [x] Wishlist heart, synced with cards across Explore/Section/Search (device SQLite database), with removal confirmation dialog (`AppConfirmDialog`) & localized Saved/Removed toast feedback
- [x] Full details: photo gallery, highlights, amenities (`Show all` modal), borderless tonal room cards, cancellation & prepayment policies, important info
- [x] Full-screen photo viewer (`AppImageViewer` on gallery tap)
- [x] Native `share_plus` share sheet (`ShareService` / `SharePlusServiceImpl`) attaching primary stay photo (downloaded to OS temp dir and deleted immediately after sharing), title, location, and HTTPS deep link
- [x] End-to-end Deep Linking & Fallback Web Page (`AppDeepLink`, `DeepLinkCoordinator` across `SplashScreen` & onboarding, `AppRouter` external URI normalization, Android App Links in `AndroidManifest.xml`, iOS Universal Links in `Runner.entitlements`/`Info.plist`, and Firebase Hosting fallback in `hosting/`)
- [x] Standalone `stay_detail` MVVM feature extraction & modular UI refactor (`lib/features/stay_detail/` + shared primitives in `lib/core/shared_widgets/`)

## Phase 6: Wishlist (Saved Tab) & Cloud Sync ✅
### 6.1 Single source of truth
- [x] Shared `SavedHeartButton` / `SavedHeartScope` (`BlocSelector` per `stayId`) used on every Explore card, Search result, Section card, Detail action bar, and Wishlist card (unused fallback callbacks removed; enforced as project rule in `AGENTS.md` & `context.md`)
- [x] Optimistic updates in `SavedStaysCubit` with per-`stayId` FIFO write serialization, non-blocking background Firestore writes (offline-safe toast), and confirmation dialog on all removals
### 6.2 Wishlist tab (`/saved`)
- [x] Local SQLite list (zero API calls), newest first, with stay count & blank `coverPhotoUrl` persistence fix
- [x] Adaptive layout: 1-column phone/short landscape, 2-column Medium, 3-column Expanded+; loading skeleton, empty state (`Explore stays`), guest banner returning to `/saved`, offline banner (debounced `1.5s` over Firestore `isFromCache`)
- [x] `"View"` action on `"Added to your wishlist"` toast switching directly to Wishlist tab + compact action toast spacing (`status_message.dart`) + confirmation dialog on Wishlist removals
- [x] Clear-all Wishlist header action (`AppAssets.deleteWishlistLogo` + confirmation dialog + chunked Firestore `WriteBatch` delete)
- [x] Tap opens Stay Detail using current default dates when saved dates are absent or in the past; muted `"Last seen"` price
### 6.3 Cloud sync & Security Rules
- [x] Firestore `users/{uid}/saved_stays/{stayId}` (`SavedStayFirestoreDto`, `FirestoreSavedStaysDao`) with owner-only `firestore.rules` (authored via `firestore-rules-author`)
- [x] LWW non-destructive union merge on sign-in (preserving remote `savedAtMs` for rule immutability) + live metadata listener + sign-out cleanup
- [x] Unified `"Wishlist"` English & Hindi localizations across all screens + unit, `bloc_test`, and adaptive widget tests

## Phase 7: Cart & Checkout
> **Access & Verification Policy:** Adding to Cart is allowed for any signed-in account (`AuthTier.unverified` or `AuthTier.verified`), whereas **Booking / Checkout requires a verified account (`AuthTier.verified`)** (`AppRouteGuard`: `/explore/listing/:id/checkout`, `/cart/checkout`, `/booking/*` redirect guests to `/auth?from=...` and unverified users to `/verify-email?from=...` before returning to Checkout).
### 7.1 Cart ✅
- [x] `CartCubit` (app-level singleton), Firestore `users/{uid}/cart/{hotelId}` (composite `hotelId_arrival_departure` keys), owner-only rules
- [x] Cart icon with badge in Explore & Stay Detail app bars; hidden for guests
- [x] "Cart" entry in Profile
- [x] Cart screen: list, remove with confirmation (decrementing from 1 + clear-all), empty state, Stitch mobile & 2-column tablet layouts
- [x] Guest view: "Sign in to see your cart" state
- [x] Guest "Add to cart" and cart checkout open a sign-in bottom sheet / guard redirect, returning to the same step after sign-in
### 7.2 Stay detail checkout ✅
- [x] "Add stay" button, synced with the cart icon and cart screen
- [x] "Checkout" button: adds the stay to the cart if absent, then opens `/explore/listing/:id/checkout` for that stay only (and `/cart/checkout` checks out all cart stays)
- [x] Stay is removed from the cart only after successful payment
### 7.3 Checkout UI, Booking Profiles, Razorpay Payment & Validation ✅
- [x] `CheckoutBloc` & adaptive `CheckoutScreen`: booking summary, pre-payment rate re-check via `StayDetailRepository`, and navigation to `/booking/payment` UI handoff (`Book & Pay` CTA with M3 disabled contrast)
- [x] Verified-account gate (`AppRouteGuard`) + declarative `[Explore, Detail, Checkout]` and `[Explore, Cart, Checkout]` back stacks
- [x] Persistent **Booking Profile** (`CheckinProfileCubit`, max 2 profiles): Keychain/Keystore encryption (`SecureStorageService`) for raw Govt ID & 4-digit OTP PIN, plus masked & SHA-256 hashed SQLite v3 + Firestore sync
- [x] First-time Checkout gate: hides stays/price breakdown and disables `Book & Pay` until a Booking Profile is saved; shows `Alternate` switcher when 2 profiles exist; editing/deleting restricted to **Profile → Booking Profile** (`/profile/checkin-details`)
- [x] Adaptive **Add/Edit Booking Profile** modal bottom sheet (`CheckinProfileFormScreen.showModal`): `+91` 10-digit phone, read-only Auth email, 4-box masked OTP PIN, Visitor toggle disabling Govt ID with 30% cancellation notice, center-bottom `560dp` tablet sheet & keyboard clearance
- [x] Adaptive Checkout layout: paired horizontal stay-pair scrolling (`> 2` stays), clean `Price breakdown` (Rooms, Nights, Room subtotal, Taxes & charges), and `SignInFormCard` `readOnly` fix so wrong-password errors keep password editable
- [x] Migrated Firestore paths to `WanderStay/data/users/{uid}/...` (`FirestorePaths`) and simplified `firestore.rules`
- [x] Real `RazorpayPaymentServiceImpl` (`razorpay_flutter`) backed by Vercel `payment_backend` (`createRazorpayOrder` & `HMAC-SHA256` `verifyRazorpayPayment`), attempt-ID idempotency, payment-in-progress Back lock (`PopScope`), and `LoadingOverlay` stages
- [x] `BookingRepository.commitConfirmedBookings`: atomic Firestore batch writing confirmed bookings to `WanderStay/data/users/{uid}/bookings/{bookingId}` (stay snapshot + masked Booking Profile reference only) while deleting paid cart items, plus SQLite `pending_bookings` offline retry/reconciliation
- [x] Confirmation UI in `BookingPaymentScreen` (`View my trips` & `Explore stays`) + 5s `MessageUtils.showSuccess` snackbar with bold `Booking ID` and copy action
- [x] **Extra**: Categorized `RazorpayPaymentMethodSheet` (`UPI Pay`, `Cards` — Visa/Mastercard/RuPay, `Wallets` — Digital wallets, `Netbanking`, and disabled `Pay On Delivery` notice for cash > `$500`), native Android/iOS `upi://pay` app detection with collapsible `Wrap` dropdown and 24×24 PNG logos, non-INR → INR gateway conversion, and NPCI ₹1,00,000 UPI limit warning
### 7.4 Trips ✅
- [x] `TripsScreen` listing bookings from `WanderStay/data/users/{uid}/bookings` with status, dates, and stay details, plus **Profile → My trips** row with live trip count
- [x] English and Hindi strings for Cart, Checkout, Booking Profile, Payment, and Trips