# WanderStay — Project Roadmap & Implementation Plan
 
## Phase 0: Foundations & Project Setup
- [ ] Initialize clean Flutter project (`wanderstay`)
- [ ] Configure `pubspec.yaml` with commented dependencies (Dio, flutter_bloc, go_router, get_it, flutter_native_splash, etc.)
- [ ] Set up `assets/` directory structure (`assets/icons/`, `assets/images/`, `assets/fonts/roboto/`)
- [ ] Configure native splash screen (`flutter_native_splash.yaml`)
- [ ] Implement centralized core utils in `lib/core/`:
    - [ ] `AppTheme` & `AppColors`
    - [ ] `AppTextStyles` (Roboto font integration)
    - [ ] `AppConstants` (paddings, durations, API constants)
    - [ ] `AppExtensions` (BuildContext, string helpers)
    - [ ] `AppLocalization` / string constants
- [ ] Configure `GoRouter` skeleton with shell navigation (Mobile BottomNav vs Tablet NavigationRail)
 