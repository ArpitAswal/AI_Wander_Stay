import 'package:equatable/equatable.dart';

import '../../domain/entities/onboarding_page.dart';

/// Base class for all states emitted by [OnboardingCubit].
///
/// Extends [Equatable] (architecture.md §3, agents.md §3) so that identical
/// states are deduplicated — BlocBuilder will not rebuild the widget tree
/// when the Cubit emits the same state twice in succession.
///
/// State hierarchy:
///   [OnboardingState]
///     ├── [OnboardingInitial]   — before loadPages() is called
///     ├── [OnboardingLoading]   — pages are being fetched
///     ├── [OnboardingLoaded]    — pages fetched successfully; carries page list
///     └── [OnboardingFailure]   — fetch failed; carries a user-friendly message
abstract class OnboardingState extends Equatable {
  const OnboardingState();
}

// ── Initial state ─────────────────────────────────────────────────────────────

/// Emitted immediately after the Cubit is constructed, before any data fetch
/// begins. The View shows nothing (or a brief blank frame) in this state.
class OnboardingInitial extends OnboardingState {
  const OnboardingInitial();

  /// No fields → Equatable `props` is empty; all `OnboardingInitial` instances
  /// are equal to each other.
  @override
  List<Object?> get props => [];
}

// ── Loading state ─────────────────────────────────────────────────────────────

/// Emitted at the start of [OnboardingCubit.loadPages] before the async fetch
/// resolves. The View renders a loading indicator in this state.
class OnboardingLoading extends OnboardingState {
  const OnboardingLoading();

  @override
  List<Object?> get props => [];
}

// ── Loaded state ──────────────────────────────────────────────────────────────

/// Emitted when [OnboardingCubit.loadPages] completes successfully.
///
/// Carries the ordered list of [OnboardingPage] domain entities.
/// The View maps these entities to flutter_overboard [PageModel] instances,
/// resolving localization keys at build time via `context.strings[page.titleKey]`.
class OnboardingLoaded extends OnboardingState {
  /// Ordered list of pages to display; index 0 is the first slide.
  final List<OnboardingPage> pages;

  const OnboardingLoaded({required this.pages});

  /// The `pages` list participates in equality so BlocBuilder correctly
  /// determines whether a rebuild is needed when the list content changes.
  @override
  List<Object?> get props => [pages];
}

// ── Failure state ─────────────────────────────────────────────────────────────

/// Emitted when [OnboardingCubit.loadPages] throws an exception.
///
/// Carries a user-friendly message (never a raw exception string — agents.md §7)
/// that the View can display in an error widget or snackbar.
class OnboardingFailure extends OnboardingState {
  /// Human-readable description of what went wrong, safe to display in the UI.
  final String message;

  const OnboardingFailure({required this.message});

  @override
  List<Object?> get props => [message];
}
