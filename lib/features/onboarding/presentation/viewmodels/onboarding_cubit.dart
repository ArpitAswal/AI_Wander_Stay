import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:wanderstay/features/onboarding/presentation/viewmodels/onboarding_state.dart';

/// State manager for the onboarding carousel and completion persistence.
///
/// Coordinates hero swipes ([onPageChanged]), primary CTA progression
/// ([nextOrComplete]), and skipping ([skip]) without holding any `BuildContext`
/// or `PageController` references.
class OnboardingCubit extends Cubit<OnboardingState> {
  /// Creates an [OnboardingCubit] seeded with slides from [_repository].
  OnboardingCubit(this._repository)
      : super(OnboardingState(pages: _repository.getPages()));

  final OnboardingRepository _repository;

  /// Updates [OnboardingState.currentPage] when the user swipes the hero pager.
  void onPageChanged(int index) {
    if (index < 0 ||
        index >= state.pages.length ||
        index == state.currentPage) {
      return;
    }
    emit(state.copyWith(currentPage: index));
  }

  /// Advances to the next slide, or persists completion when on the last slide.
  Future<void> nextOrComplete() async {
    if (state.isCompleting || state.isCompleted) return;
    if (!state.isLastPage) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      return;
    }
    await _completeOnboarding();
  }

  /// Skips remaining slides and persists onboarding completion immediately.
  Future<void> skip() async {
    if (state.isCompleting || state.isCompleted) return;
    await _completeOnboarding();
  }

  Future<void> _completeOnboarding() async {
    emit(state.copyWith(isCompleting: true));
    try {
      await _repository.completeOnboarding();
      emit(state.copyWith(isCompleting: false, isCompleted: true));
    } catch (_) {
      emit(state.copyWith(isCompleting: false));
      rethrow;
    }
  }
}
