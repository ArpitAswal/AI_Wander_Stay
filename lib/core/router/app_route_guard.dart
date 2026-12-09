import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';

/// Pure, unit-testable redirect guard enforcing WanderStay's access matrix.
///
/// Evaluated synchronously by `GoRouter.redirect` in strict rule order:
/// 1. `/` -> `/onboarding` if incomplete, else `/explore`.
/// 2. Signed-in user on guest-only route (`/onboarding`, `/auth*`) ->
///    `/verify-email?from=` when unverified on `/auth/sign-up`, else `from ?? /explore`
///    (with Rule 4 applied to that target).
/// 3. Guest on `/verify-email` -> `/auth`.
/// 4. Verified-only route (`/booking/summary`) -> `/auth?from=` for guests,
///    `/verify-email?from=` for unverified users.
/// 5. Verified user on `/verify-email` -> `from ?? /explore`.
final class AppRouteGuard {
  /// Creates an [AppRouteGuard] backed by [_preferencesService] and [_sessionCubit].
  const AppRouteGuard({
    required PreferencesService preferencesService,
    required SessionCubit sessionCubit,
  })  : _preferencesService = preferencesService,
        _sessionCubit = sessionCubit;

  final PreferencesService _preferencesService;
  final SessionCubit _sessionCubit;

  static const Set<String> _guestOnlyRoutes = <String>{
    AppRoutes.onboarding,
    AppRoutes.auth,
    AppRoutes.signIn,
    AppRoutes.forgotPassword,
    AppRoutes.signUp,
  };

  static const Set<String> _verifiedOnlyRoutes = <String>{
    AppRoutes.bookingSummary,
  };

  /// Evaluates the destination redirect for [matchedLocation] and [fullUri],
  /// returning `null` when navigation should proceed uninterrupted.
  String? evaluate({
    required String matchedLocation,
    required Uri fullUri,
  }) {
    if (matchedLocation == AppRoutes.splash) {
      return null;
    }

    // Rule 1: Root '/' delegates to onboarding or explore.
    if (matchedLocation == AppRoutes.root) {
      return _preferencesService.isOnboardingCompleted
          ? AppRoutes.explore
          : AppRoutes.onboarding;
    }

    final AuthTier tier = _sessionCubit.state.tier;
    final String? validFrom = AppRoutes.validateRedirectTarget(
      fullUri.queryParameters[AppRoutes.fromQueryParam],
    );

    // Rule 2: Authenticated (unverified or verified) user on guest-only routes.
    if (tier != AuthTier.guest && _guestOnlyRoutes.contains(matchedLocation)) {
      if (tier == AuthTier.unverified && matchedLocation == AppRoutes.signUp) {
        return _appendFrom(AppRoutes.verifyEmail, validFrom);
      }
      final String target = validFrom ?? AppRoutes.explore;
      if (tier == AuthTier.unverified && _isVerifiedOnly(target)) {
        return _appendFrom(AppRoutes.verifyEmail, target);
      }
      return target;
    }

    // Rule 3: Guest on /verify-email -> /auth/sign-up when discarding email,
    // otherwise -> /auth (preserving valid from).
    if (tier == AuthTier.guest && matchedLocation == AppRoutes.verifyEmail) {
      final String targetRoute = _sessionCubit.consumeRedirectVerifyToSignUp()
          ? AppRoutes.signUp
          : AppRoutes.auth;
      return _appendFrom(targetRoute, validFrom);
    }

    // Rule 4: Verified-only route protection.
    if (_verifiedOnlyRoutes.contains(matchedLocation)) {
      final String encodedTarget = fullUri.toString();
      if (tier == AuthTier.guest) {
        return _appendFrom(AppRoutes.auth, encodedTarget);
      }
      if (tier == AuthTier.unverified) {
        return _appendFrom(AppRoutes.verifyEmail, encodedTarget);
      }
    }

    // Rule 5: Verified user on /verify-email -> from ?? /explore.
    if (tier == AuthTier.verified && matchedLocation == AppRoutes.verifyEmail) {
      return validFrom ?? AppRoutes.explore;
    }

    return null;
  }

  static bool _isVerifiedOnly(String target) {
    final String path = Uri.tryParse(target)?.path ?? target;
    return _verifiedOnlyRoutes.contains(path);
  }

  static String _appendFrom(String basePath, String? from) {
    if (from == null || from.isEmpty) return basePath;
    return Uri(
      path: basePath,
      queryParameters: <String, String>{AppRoutes.fromQueryParam: from},
    ).toString();
  }
}
