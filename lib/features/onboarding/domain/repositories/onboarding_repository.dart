import '../entities/onboarding_page.dart';

/// Abstract contract defining what the onboarding data layer must provide.
///
/// Why abstract:
/// - The Cubit depends on this interface, not on any concrete implementation.
///   This is the "depend on abstractions" SOLID principle in practice.
/// - Swapping the data source (static → CMS → Firestore) means writing a new
///   class that implements this contract — no Cubit changes required.
/// - Unit tests can inject a fake/mock `OnboardingRepository` without touching
///   networking, storage, or the real data source.
///
/// Implementors: [OnboardingRepositoryImpl] in
/// `features/onboarding/data/repositoryImpl/`.
abstract class OnboardingRepository {
  /// Returns the ordered list of [OnboardingPage] domain entities to display
  /// during the onboarding flow.
  ///
  /// The list order is the slide order — first element is slide 1.
  /// Each entity carries localization keys (not resolved strings), so this
  /// method is locale-agnostic and can be called before a BuildContext is
  /// available.
  ///
  /// Throws a typed [Exception] on failure (mapped to user-friendly messages
  /// by the Cubit's catch block — never surfaced as a raw exception in the UI).
  Future<List<OnboardingPage>> getPages();
}
