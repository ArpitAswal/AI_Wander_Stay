import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_state.dart';
import 'package:wanderstay/features/cart/presentation/viewmodels/cart_cubit.dart';
import 'package:wanderstay/features/cart/presentation/viewmodels/cart_state.dart';
import 'package:wanderstay/features/cart/presentation/widgets/cart_guest_sign_in_sheet.dart';

/// Top-bar Cart icon with a Material 3 count badge.
///
/// The badge count is hidden for guests and when `itemCount == 0`, while the
/// button remains accessible so signed-in users open `/cart` and guests see the
/// Cart sign-in prompt.
class CartIconBadge extends StatelessWidget {
  /// Creates a [CartIconBadge].
  const CartIconBadge({
    this.cartCubit,
    this.sessionCubit,
    this.onTap,
    super.key,
  });

  /// Optional override for isolated widget tests.
  final CartCubit? cartCubit;

  /// Optional override for isolated widget tests.
  final SessionCubit? sessionCubit;

  /// Optional tap override; defaults to pushing [AppRouteNames.cart].
  final VoidCallback? onTap;

  T? _resolveCubit<T extends StateStreamableSource<Object?>>(
    BuildContext context,
    T? explicit,
  ) {
    if (explicit != null) return explicit;
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final SessionCubit? activeSession =
        _resolveCubit<SessionCubit>(context, sessionCubit);
    final CartCubit? activeCart = _resolveCubit<CartCubit>(context, cartCubit);

    Widget buildButton({required bool isGuest, required int count}) {
      final ColorScheme scheme = context.colorScheme;
      final Color badgeColor = Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFEF4444)
          : scheme.error;

      return Tooltip(
        message: l10n.cartIconSemantic,
        child: IconButton(
          onPressed: onTap ??
              () {
                if (isGuest) {
                  CartGuestSignInSheet.show(
                    context,
                    returnLocation: AppRoutes.cart,
                  );
                  return;
                }
                context.appNavigator.push<void>(AppRouteNames.cart);
              },
          icon: Badge.count(
            count: count,
            isLabelVisible: !isGuest && count > 0,
            backgroundColor: badgeColor,
            textColor: Colors.white,
            child: const Icon(Icons.shopping_cart_outlined),
          ),
        ),
      );
    }

    Widget withCartSelector(bool isGuest) {
      if (isGuest || activeCart == null) {
        return buildButton(isGuest: isGuest, count: 0);
      }
      // Subscribe directly via BlocSelector so explicit cartCubit instances
      // (like in ListingDetailScreen) also rebuild immediately on every add.
      return BlocSelector<CartCubit, CartState, int>(
        bloc: activeCart,
        selector: (CartState state) => state.itemCount,
        builder: (BuildContext context, int count) =>
            buildButton(isGuest: false, count: count),
      );
    }

    if (activeSession == null) {
      return buildButton(isGuest: true, count: 0);
    }

    return BlocSelector<SessionCubit, SessionState, AuthTier>(
      bloc: activeSession,
      selector: (SessionState state) => state.tier,
      builder: (BuildContext context, AuthTier tier) =>
          withCartSelector(tier == AuthTier.guest),
    );
  }
}
