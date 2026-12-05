import 'package:equatable/equatable.dart';
import 'package:wanderstay/features/onboarding/domain/entities/onboarding_page.dart';

/// Immutable UI state managed by `OnboardingCubit`.
class OnboardingState extends Equatable {
  /// Creates an [OnboardingState].
  const OnboardingState({
    required this.pages,
    this.currentPage = 0,
    this.isCompleting = false,
    this.isCompleted = false,
  });

  /// Ordered onboarding slides loaded from `OnboardingRepository`.
  final List<OnboardingPage> pages;

  /// Zero-based index of the currently active slide.
  final int currentPage;

  /// `true` while persisting onboarding completion to avoid double taps.
  final bool isCompleting;

  /// `true` once persistence succeeds and the screen should navigate to Auth.
  final bool isCompleted;

  /// `true` when [currentPage] points to the final slide (hides Skip button).
  bool get isLastPage => pages.isNotEmpty && currentPage >= pages.length - 1;

  /// Currently visible [OnboardingPage].
  OnboardingPage get activePage => pages[currentPage];

  /// Returns an updated immutable copy of this state.
  OnboardingState copyWith({
    List<OnboardingPage>? pages,
    int? currentPage,
    bool? isCompleting,
    bool? isCompleted,
  }) {
    return OnboardingState(
      pages: pages ?? this.pages,
      currentPage: currentPage ?? this.currentPage,
      isCompleting: isCompleting ?? this.isCompleting,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        pages,
        currentPage,
        isCompleting,
        isCompleted,
      ];
}
