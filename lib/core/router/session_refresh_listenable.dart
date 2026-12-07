import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_state.dart';

/// Adapts [SessionCubit] into a [Listenable] for `GoRouter.refreshListenable`.
///
/// Notifies listeners **only** when `(tier, uid)` changes so transient profile
/// updates or `isSigningOut` spinners never trigger redundant route redirects.
final class SessionRefreshListenable extends ChangeNotifier {
  /// Subscribes to distinct `(tier, uid)` transitions on [sessionCubit].
  SessionRefreshListenable(SessionCubit sessionCubit) {
    _subscription = sessionCubit.stream
        .map((SessionState state) => (state.tier, state.user?.uid))
        .distinct()
        .listen((_) => notifyListeners());
  }

  late final StreamSubscription<(AuthTier, String?)> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
