# WanderStay

WanderStay is a Flutter travel and stay-discovery app. The current build uses Firebase for authentication and Booking.com data through RapidAPI to show rental-style hotel and house listings on the Home page.

## Project Overview

- Multi-tab travel app shell with Home, Categories, Map, History, and Profile.
- Authentication with email/password, Google, Apple, email verification, and forgot password.
- Home discovery feed backed by Booking.com RapidAPI.
- Native first-run location permission dialog that seeds the hidden default Booking.com search query from the device country.
- Theme and language persistence across app restarts.

## Setup Instructions

1. Install Flutter and verify the SDK is on your path.
2. Run `flutter pub get`.
3. Create your build-time environment file for secrets.
4. Run the app with `flutter run --dart-define-from-file=.env`.

## Installation Steps

- Clone or open the repository in your editor.
- Fetch dependencies with `flutter pub get`.
- Make sure Firebase platform files are present.
- Provide the runtime secrets listed below.

## Environment Configuration

Create a `.env` file and supply:

- `GOOGLE_WEB_CLIENT_ID`
- `RAPIDAPI_KEY`

The app reads these with `String.fromEnvironment`, so they must be supplied at build time.

The location feature also requires platform permissions:

- Android `ACCESS_COARSE_LOCATION` and `ACCESS_FINE_LOCATION`
- iOS `NSLocationWhenInUseUsageDescription`

## Build Instructions

- Android debug: `flutter run --dart-define-from-file=.env`
- Android release: `flutter build apk --dart-define-from-file=.env`
- iOS release: `flutter build ios --dart-define-from-file=.env`

## Deployment Instructions

- Ensure Firebase configuration files are up to date for each platform.
- Provide the correct RapidAPI key for Booking.com requests.
- Verify that the selected destination returns results in the target environment.

## Architecture Overview

- Feature-first folder structure.
- `lib/core/di` holds the composition root and app scope.
- `data`, `domain`, and `presentation` layers per feature.
- `flutter_bloc` for state management.
- `go_router` for navigation.
- Dio for HTTP.
- `geolocator` and `geocoding` for the default-country location flow.
- Firebase Auth for sign-in flows.

## Folder Structure

- `lib/core` for shared app infrastructure.
- `lib/features/auth` for login and account flows.
- `lib/features/home` for stay discovery and cards.
- `lib/features/onboarding` for first-run screens.
- `lib/features/profile`, `map`, `history`, and `categories` for shell destinations.

## Key Features

- Splash bootstrap and onboarding.
- Auth and email verification.
- Home discovery feed powered by Booking.com RapidAPI.
- Search by city or destination, with empty queries replaced internally by the stored default country query.
- Native location permission prompt with a clear explanation of why access is needed.
- Theme and localization persistence.

## Contribution Guide

- Follow the existing feature-first structure.
- Reuse repository interfaces for new API integrations.
- Keep docs synchronized with code changes.
- Add comments only where the intent is not obvious from the code itself.
