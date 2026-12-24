import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';

/// Material 3 modal bottom sheet prompting guest users to sign in before
/// using gated Cart or Checkout actions, forwarding [returnLocation] via `?from=`
/// so `AppRouteGuard` returns them directly to the triggering step after login.
class CartGuestSignInSheet extends StatelessWidget {
  /// Creates a [CartGuestSignInSheet].
  const CartGuestSignInSheet({
    required this.onSignInTap,
    super.key,
  });

  /// Invoked when the user chooses to proceed to Sign In.
  final VoidCallback onSignInTap;

  /// Presents the sheet cleanly and navigates to `AppRouteNames.auth` with
  /// [returnLocation] preserved if the user taps `"Sign in"`.
  static Future<bool> show(
    BuildContext context, {
    required String returnLocation,
  }) async {
    final bool? accepted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(
        maxWidth: AppConstants.filterSheetMaxWidth,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.bottomSheetRadius),
        ),
      ),
      builder: (BuildContext sheetContext) => CartGuestSignInSheet(
        onSignInTap: () => Navigator.of(sheetContext).pop(true),
      ),
    );

    if (accepted != true || !context.mounted) return false;

    final String safeReturn =
        AppRoutes.validateRedirectTarget(returnLocation) ?? AppRoutes.cart;
    await context.appNavigator.push<void>(
      AppRouteNames.auth,
      queryParameters: <String, String>{
        AppRoutes.fromQueryParam: safeReturn,
      },
    );
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.pagePadding,
        AppConstants.itemSpacing,
        AppConstants.pagePadding,
        AppConstants.pagePadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.shopping_cart_outlined,
                color: scheme.onPrimaryContainer,
                size: 28,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.cartSheetTitle,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.cartSheetSubtitle,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          context.themedElevatedButton(
            label: l10n.cartGuestSignInCta,
            onPressed: onSignInTap,
          ),
          const SizedBox(height: 8),
          context.themedTextButton(
            label: l10n.cancel,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}
