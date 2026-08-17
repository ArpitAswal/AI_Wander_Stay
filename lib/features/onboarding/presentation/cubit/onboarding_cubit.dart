import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/storage_service.dart';
import '../../domain/repositories/onboarding_repository.dart';
import 'onboarding_state.dart';

/// ViewModel for the onboarding flow, implemented as a Cubit.
///
/// Responsibilities:
/// - Owns all business logic for the onboarding feature.
/// - Talks exclusively to the [OnboardingRepository] abstract contract — never
///   to a concrete data source directly.
/// - Emits [OnboardingState] subclasses that the View (OnboardingScreen)
///   listens to via BlocBuilder.
/// - Has zero Flutter widget imports — making it fully unit-testable without
///   a widget tree or BuildContext.
///
/// Lifecycle:
///   1. Created by BlocProvider in the onboarding route builder.
///   2. [loadPages] is called immediately via the `..loadPages()` cascade in
///      BlocProvider.create — initiating the first state transition.
///   3. Closed automatically when the route is popped (BlocProvider scope).
class OnboardingCubit extends Cubit<OnboardingState> {
  // ── Dependencies ──────────────────────────────────────────────────────────

  final OnboardingRepository _repository;
  final LocalStorageService _storageService;

  /// Constructs the Cubit with its dependencies.
  OnboardingCubit(this._repository, this._storageService)
    : super(const OnboardingInitial());

  // ── Public intent handlers ────────────────────────────────────────────────

  /// Fetches the list of onboarding pages from the repository and emits the
  /// appropriate state on success or failure.
  ///
  /// State transitions:
  ///   [OnboardingInitial] → [OnboardingLoading] → [OnboardingLoaded]
  ///                                            ↘ [OnboardingFailure]
  ///
  /// async/try/catch/finally pattern is mandatory for error handling:
  /// - try   → attempt the operation and emit success state.
  /// - catch → log the failure, emit OnboardingFailure with user-friendly text.
  /// - finally → always log completion (useful for timing diagnostics).
  Future<void> loadPages() async {
    try {
      // Signal to the View that a fetch is in progress — triggers a loading UI.
      emit(const OnboardingLoading());

      debugPrint(
        '[OnboardingCubit] loadPages — starting fetch from repository',
      );

      // Delegate to the repository; the Cubit does not know the data source.
      final pages = await _repository.getPages();

      debugPrint(
        '[OnboardingCubit] loadPages — success: ${pages.length} pages received',
      );

      // Emit loaded state carrying the domain-entity list.
      // The View maps these to flutter_overboard PageModel instances.
      emit(OnboardingLoaded(pages: pages));
    } catch (e, stackTrace) {
      // Log both the error and the full stack trace for easier debugging.
      debugPrint('[OnboardingCubit] loadPages — failure: $e\n$stackTrace');

      // Emit a user-friendly failure message — never a raw exception string.
      emit(
        const OnboardingFailure(
          message: 'Unable to load onboarding content. Please try again.',
        ),
      );
    } finally {
      // Always reached — confirms the async operation has settled.
      debugPrint('[OnboardingCubit] loadPages — complete');
    }
  }

  /// Marks onboarding as complete on the device.
  Future<void> completeOnboarding() async {
    try {
      await _storageService.setHasSeenOnboarding();
    } catch (e) {
      debugPrint('[OnboardingCubit] completeOnboarding failed: $e');
    }
  }
}
