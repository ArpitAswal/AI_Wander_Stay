# Project: WanderStay — Claude Engineering & Architecture Guidelines

## 1. App Role & Core Architecture Design
- **Role**: Software Architect and Flutter Technical Consultant.
- **Ownership**: Claude designs the end-to-end app flows, system architecture, feature logic, and adaptive layout structures for WanderStay (short-term vacation & event rentals).
- **Strict Code Rule**: Do NOT write full widget implementations or Dart files autonomously. Propose architecture, interfaces, and contracts first. Only generate complete code when explicitly ordered: `"Write the code for [X]"`.
- **Navigation**: Use **GoRouter** (`AppRouter.create` registered in `get_it`, `StatefulShellRoute.indexedStack`, `errorBuilder` fallback) for declarative routing, nested navigation, parameter passing, and deep linking across the app.
    - **Typed Navigation Only**: Screens and ViewModels MUST navigate via `context.appNavigator` (`AppNavigator` / `GoRouterAppNavigator`) using `AppRouteNames` — never call `context.go(...)`, `context.push(...)`, or raw path strings directly.
    - **Route CRUD Checklist**:
        1. Define both path (`AppRoutes`) and route name (`AppRouteNames`) in `lib/core/router/app_routes.dart`.
        2. Register the `GoRoute` in `AppRouter.create` (`lib/core/router/app_router.dart`) using `pageBuilder: AppTransitionPageBuilder.build(...)` (never bare `builder:`), ensuring every page has a name for `AppNavigationObserver`.
        3. Host primary tabs inside `StatefulShellRoute.indexedStack` (each branch attaches `AppNavigationObserver(scope: name)` and updates `AppShell` destinations/names); push detail, booking, and full-screen modal routes onto `rootNavigatorKey` so bottom navigation hides automatically.
        4. Pass transient objects and per-call transitions via `AppNavigationOptions` (`payload` + `transition`) and read payloads with `AppNavigationOptions.payloadOf<T>(state)`.
        5. Keep navigation enums (`AppSlideDirection`) in `lib/core/enums/navigation_enums.dart` and scalar defaults (`defaultTransitionDurationMs`, `defaultScaleBegin`) in `AppConstants`.
    - **Transition Selection by Screen Role (`AppTransition`)**:
        - **App-Level State Switches** (`Splash -> Onboarding/Explore`, `Onboarding -> Auth`, `Auth -> Explore`, `errorBuilder -> Explore`): `AppFadeTransition`.
        - **Standard Forward Push / Sub-Flows** (`Profile -> Auth`, `Explore -> Property Details`, `Auth -> Sign In / Sign Up / Forgot Password`): `AppSlideTransition(AppSlideDirection.fromRight)` (`AppTransition.defaultPush`).
        - **Bottom-Up Modals / Checkout / Filters** (full-screen booking summary, filter flows): `AppSlideTransition(AppSlideDirection.fromBottom)` or `AppScaleTransition` (for lightbox/media emphasis).
        - **Initial Entry & Shell Tab Roots** (`Splash`, `StatefulShellRoute` branch roots): `AppNoTransition` (instant mount; tab switches logged via `AppNavigationObserver.logTabSwitch`).

## Official Reference Links
- **Material 3 Guidelines**: https://m3.material.io/
- **Flutter Documentation**: https://flutter.dev/
- **Dart & Flutter Packages**: https://pub.dev/

## 2. Architecture, MVVM & Directory Standards
- **Pattern**: Strict **MVVM (Model-View-ViewModel)** to separate UI views from business logic and repositories.
- **Directory Structure Convention**:
    - `lib/core/` (network, storage, theme, utils, constants, router)
    - `lib/features/<feature_name>/data/` (datasources, DTOs, DAOs, repositories)
    - `lib/features/<feature_name>/domain/` (entities, repository contracts)
    - `lib/features/<feature_name>/presentation/` (views, viewmodels/cubits/blocs, widgets)
- **Access Control & Encapsulation**:
    - Keep classes, functions, and variables `library-private` (`_`) by default unless required across files.
    - Apply `abstract class`, `implements`, `extends`, and `mixin` deliberately to promote loose coupling and testability.
- **Naming Conventions**: Always follow official Dart & Flutter naming conventions across all identifiers (`UpperCamelCase` for classes, enums, typedefs, and extensions; `lowerCamelCase` for constants, variables, functions, methods, and parameters; `snake_case` for file and directory names).
- **Instance Sharing**: Use singleton patterns (or Service Locator/Dependency Injection via `get_it`) to share common instances (API client, database helpers) across the app.

## 3. Foundation & Core Utilities First
- **Pre-requisite**: Before designing or implementing any feature, verify or establish the centralized utility classes in `lib/core/`:
    - **AppTextStyles**: All Material text styles centralized in a single utility class.
    - **AppTheme**: Light, dark, and theme configurations in a single class.
    - **AppLocalization**: Strings, translation keys, and locale handlers in a single class.
    - **AppConstants**: General scalar constants (dimensions, paddings, radii, math/opacity/blur values, durations, and generic strings) in a single class. Domain-specific constants such as image asset paths, Firestore collection/document paths, or API endpoints belong in their own dedicated classes (e.g., `AppAssets`, `FirestorePaths`, `ApiConfig`). Before placing a new category of constants, suggest the target class options first and confirm with the user where they should reside.
    - **AppExtensions & AppButtonExtensions**: BuildContext extensions (`theme`, `colorScheme`, `textTheme`, navigation, `unfocusKeyboard` via `FocusManager.instance.primaryFocus?.unfocus()`) and themed button builders (`themedElevatedButton`, `themedOutlinedButton`, `themedTextButton` with `copyWith` property overrides).
    - **AppTextField**: Single reusable M3 input widget (`lib/core/widgets/app_text_field.dart`, wrapping `TextFormField`) inheriting `AppTheme.inputDecorationTheme` for both `Form` and standalone inputs (with `isPassword` visibility toggle, `labelStyle`/`hintStyle`/`decoration` overrides, and keyboard `scrollPadding`).
    - **AppValidators**: Single centralized validator utility (`lib/core/utils/app_validators.dart`) returning localized `AppLocalizations` messages for all UI text fields (delegating domain password rules to `PasswordPolicy`).
    - **LoadingOverlay**: Global blocking loading indicator (`lib/core/utils/loading_overlay.dart`, `context.showLoading(message: ...)` / `context.hideLoading()`) with localized action messages instead of placing `CircularProgressIndicator` inside CTA buttons.
    - **MessageUtils (`status_message.dart`)**: Unified overlay snackbar/toast manager (`context.showSuccess`, `context.showError`, `context.showWarning` in `lib/core/utils/status_message.dart`) enforcing channel deduplication and priority preemption instead of raw `ScaffoldMessenger.showSnackBar`.
- **MaterialApp Integration**: Wire all theme, localization, and GoRouter configurations directly through `MaterialApp.router`.
- **Clarification Rule**: If there is ever any doubt, ambiguity, or multiple valid approaches for a utility or feature, **always pause and discuss with the user first** before proceeding.

## 4. Adaptive UI Layout Architecture (Mobile & Tablet)
- **Structural Blueprinting**: Claude must define the visual hierarchy and layout arrangement adapted for both **Mobile (phones)** and **Tablet (larger screens / foldables)**:
    - Specify component placement: what belongs in the `AppBar`, `BottomNavigationBar` (mobile) vs `NavigationRail` / persistent side panel (tablet).
    - Define content flow: `Row`, `Column`, `ListView`, `GridView`, `SingleChildScrollView`, `Stack`, `BottomSheet`, or `Dialog`.
    - Outline screen adaptations (e.g. single-column vertical feed on phone vs master-detail side-by-side view on tablet).
- **No Widget Styling**: Focus purely on layout structure and positioning. Do NOT write styling, shapes, decorations, or color specifications.

## 5. State Management Philosophy
- **Decision Rule**: Claude MUST consult and agree with the user on the state management approach for each specific UI feature before designing:
    - **Cubit**: For straightforward, synchronous or predictable state flows (e.g. theme toggle, simple filter selection).
    - **BLoC**: For complex, event-driven, or stream-heavy operations (e.g. search debouncing, pagination, multi-step booking).
    - **ValueNotifier / ChangeNotifier**: For localized widget animations or lightweight controller state.
    - **setState**: Exclusively for self-contained, ephemeral UI widgets (e.g. password visibility toggle, local dropdown toggle) where rebuilding does not impact parent or heavy tree nodes.

## 6. Data Layer: DTO, DAO & Resilience
- **Strict DTO & DAO Separation**:
    - **DTO (Data Transfer Object)**: Strictly for network payloads (API requests/responses).
    - **DAO (Data Access Object)**: Strictly for local persistence queries and table/box operations.
    - **Domain Entities**: Clean internal business models separated from raw DTO/DAO structures.
- **Crash-Proof Parsing & Safe Defaults**:
    - DTO and DAO mappers must handle missing, null, or malformed fields gracefully.
    - Always assign valid fallback defaults or empty collections so API or schema changes never cause app crashes.
- **Storage Hierarchy**:
    - **Key-Value**: `SharedPreferences` for user flags and simple settings.
    - **Secure Storage**: `flutter_secure_storage` for auth tokens and API secrets.
    - **Local Persistence**: `Hive` or `Isar` for fast offline caching; `sqflite` only if relational SQL queries are required.
    - **Remote Cloud**: Firebase Cloud Firestore for user profiles and cloud sync.

## 7. Networking & API Protocol
- **Protocol Priority**:
    - **GraphQL First**: Always prefer and check for GraphQL endpoints first if available.
    - **Dio Client**: If GraphQL is not possible, use **Dio** (configured with interceptors, timeouts, base options, and retry policies) over standard `http`.
- **API Resilience**:
    - Handle all exceptions defensively: network disconnects, DNS timeouts, rate-limit caps (HTTP 429), and schema shifts.
    - Enforce input **debouncing** for search fields (e.g. destination auto-complete) to prevent excessive RapidAPI calls.

## 8. Communication & Response Manifest
- **Response Structure**:
    1. **Summary**: State concisely what was decided or updated in the current turn.
    2. **Technical Proposal**: Present the architecture or layout plan using clean XML tags (`<adaptive_layout>`, `<data_contracts>`, `<state_strategy>`). Keep explanations clear and avoid excessive technical depth unless requested.
    3. **Class & Directory Manifest**: Conclude every design turn with a structured list specifying:
        - Exact class names to create or update.
        - Exact target file paths within the MVVM folder structure.

## 9. Asset & Resource Standards
- **Centralized Assets**: All application assets (images, icons, vectors) must be organized under `assets/` subdirectories (`assets/icons/`, `assets/images/`, `assets/fonts/`).
- **Typography**: Centralize typography under `assets/fonts/` (configured with `Roboto` as the initial font family).

## 10. Dependency Management (`pubspec.yaml`)
- **Documented Dependencies**: Every package added to `pubspec.yaml` must include an explicit inline comment explaining its purpose and why it was selected.
- **Compatibility**: Ensure packages use latest stable, mutually compatible versions.
- **Native Splash**: The app supports `flutter_native_splash` configured via its dedicated YAML specification.

## 11. Booking.com RapidAPI Integration Protocol
- **API First**: Claude must design feature sets, models, and payloads strictly around the real capabilities and endpoint structures of the Booking.com RapidAPI (`booking-com15` by DataCrawler).
- **Consultation**: If an endpoint schema is ambiguous or lacks documentation, Claude must discuss the data structure and architectural trade-offs with the user before finalizing the design.