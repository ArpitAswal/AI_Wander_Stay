import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/core/widgets/app_confirm_dialog.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';

/// Account profile tab hosted inside `AppShell`.
///
/// Shows a width-constrained centered column with a primary `"Log in"` button
/// to open [AppRouteNames.auth] when browsing as a guest (`AuthTier.guest`),
/// and a confirmed `"Sign out"` action when authenticated.
class ProfileScreen extends StatelessWidget {
  /// Creates the [ProfileScreen].
  const ProfileScreen({super.key});

  static const double _contentMaxWidth = 460.0;

  void _onGuestLogInTap(BuildContext context) {
    context.appNavigator.push<void>(AppRouteNames.auth);
  }

  Future<void> _onSignOutTap(
      BuildContext context, AppLocalizations l10n) async {
    final SessionCubit sessionCubit = context.read<SessionCubit>();
    if (sessionCubit.state.isSigningOut) return;

    final bool confirmed = await AppConfirmDialog.show(
      context,
      routeName: AppRouteNames.signOutConfirmDialog,
      title: l10n.signOutDialogTitle,
      message: l10n.signOutDialogBody,
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.signOut,
    );

    if (!confirmed || !context.mounted) return;

    try {
      await sessionCubit.signOut();
      if (!context.mounted) return;
      context.showSuccessToast(l10n.signOutSuccessToast);
      context.appNavigator.go(
        AppRouteNames.explore,
        transition: const AppFadeTransition(),
      );
    } catch (_) {
      if (!context.mounted) return;
      context.showError(l10n.signOutFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAuthenticated = context.select(
      (SessionCubit cubit) => cubit.state.isAuthenticated,
    );
    final bool isSigningOut = context.select(
      (SessionCubit cubit) => cubit.state.isSigningOut,
    );

    final AppLocalizations l10n = AppLocalization.of(context);
    final bool isCompact = context.isCompact;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double horizontalPadding = isCompact
                ? AppConstants.pagePadding
                : AppConstants.pagePadding * 1.5;

            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: AppConstants.pagePadding,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      (constraints.maxHeight - AppConstants.pagePadding * 2)
                          .clamp(0.0, double.infinity),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: _contentMaxWidth,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          l10n.profileTitle,
                          textAlign: TextAlign.center,
                          style: (isCompact
                                  ? context.textTheme.headlineSmall
                                  : context.textTheme.headlineMedium)
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: AppConstants.pagePadding),
                        if (isAuthenticated)
                          context.themedElevatedButton(
                            onPressed: isSigningOut
                                ? null
                                : () => _onSignOutTap(context, l10n),
                            label: l10n.signOut,
                          )
                        else
                          context.themedElevatedButton(
                            onPressed: () => _onGuestLogInTap(context),
                            label: l10n.logIn,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
