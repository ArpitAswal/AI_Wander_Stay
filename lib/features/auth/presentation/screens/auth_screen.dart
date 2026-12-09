import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_brand_header.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_gate_card.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_glass_card.dart';

/// Adaptive Material 3 glassmorphic authentication gate.
///
/// Serves as the decision hub between social sign-in (Phase 3), email login
/// ([AppRouteNames.signIn]), account registration ([AppRouteNames.signUp]), and
/// guest browsing ([AppRouteNames.explore] or popping when pushed modally).
class AuthScreen extends StatelessWidget {
  /// Creates the [AuthScreen].
  const AuthScreen({this.redirectFrom, super.key});

  /// Optional validated destination preserved when opening sign-in or sign-up.
  final String? redirectFrom;

  static const double _cardMaxWidth = 440.0;
  static const double _tabletCardMaxWidth = 380.0;
  static const double _tabletPortraitMaxWidth = 520.0;
  static const double _wideContainerMaxWidth = 920.0;
  static const double _landscapeCopyMaxWidth = 400.0;
  static const int _brandPaneFlex = 1;
  static const int _cardPaneFlex = 1;

  Map<String, dynamic> get _fromQuery =>
      (redirectFrom != null && redirectFrom!.isNotEmpty)
          ? <String, dynamic>{AppRoutes.fromQueryParam: redirectFrom}
          : const <String, dynamic>{};

  void _continueWithEmail(BuildContext context) {
    context.appNavigator.push<void>(
      AppRouteNames.signIn,
      queryParameters: _fromQuery,
    );
  }

  void _createAccount(BuildContext context) {
    context.appNavigator.push<void>(
      AppRouteNames.signUp,
      queryParameters: _fromQuery,
    );
  }

  void _continueAsGuest(BuildContext context) {
    if (context.appNavigator.canPop) {
      context.appNavigator.pop();
    } else {
      context.appNavigator.go(
        AppRouteNames.explore,
        transition: const AppFadeTransition(),
      );
    }
  }

  void _onSocialTap(BuildContext context, String provider) {
    final AppLocalizations l10n = AppLocalization.of(context);
    context.showWarning(l10n.socialSignInComingSoon(provider));
  }

  bool get _hasFrom => redirectFrom != null && redirectFrom!.isNotEmpty;

  AuthGateCard _buildGateCardContent(
    BuildContext context,
    AppLocalizations l10n, {
    bool isTablet = false,
  }) {
    return AuthGateCard(
      l10n: l10n,
      showGuestButton: !_hasFrom,
      isTablet: isTablet,
      onGoogleTap: () => _onSocialTap(context, 'Google'),
      onAppleTap: () => _onSocialTap(context, 'Apple'),
      onEmailTap: () => _continueWithEmail(context),
      onCreateAccountTap: () => _createAccount(context),
      onGuestTap: () => _continueAsGuest(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final bool canDismiss = context.appNavigator.canPop || _hasFrom;

    // Tablet / wide landscape unified split frosted container.
    if (!context.isCompactLayout && context.isLandscape) {
      final ColorScheme scheme = context.colorScheme;
      final bool isDark = context.isDark;

      return Scaffold(
        body: AuthBackdrop(
          child: SafeArea(
            child: Stack(
              children: <Widget>[
                Center(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding:
                        const EdgeInsets.all(AppConstants.pagePadding * 1.5),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: _wideContainerMaxWidth,
                      ),
                      child: AuthGlassCard(
                        padding: EdgeInsets.zero,
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Expanded(
                                flex: _brandPaneFlex,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: <Color>[
                                        scheme.primaryContainer.withValues(
                                          alpha: isDark ? 0.28 : 0.24,
                                        ),
                                        scheme.tertiaryContainer.withValues(
                                          alpha: isDark ? 0.22 : 0.18,
                                        ),
                                      ],
                                    ),
                                    border: BorderDirectional(
                                      end: BorderSide(
                                        color: scheme.outlineVariant
                                            .withValues(alpha: 0.45),
                                        width: AppConstants.defaultBorderWidth,
                                      ),
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(
                                      AppConstants.pagePadding * 1.5,
                                    ),
                                    child: Align(
                                      alignment:
                                          AlignmentDirectional.centerStart,
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: _landscapeCopyMaxWidth,
                                        ),
                                        child: AuthBrandHeader(
                                          l10n: l10n,
                                          isWideLandscape: true,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: _cardPaneFlex,
                                child: Padding(
                                  padding: const EdgeInsets.all(
                                    AppConstants.pagePadding * 1.5,
                                  ),
                                  child: Center(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: _tabletCardMaxWidth,
                                      ),
                                      child: _buildGateCardContent(
                                        context,
                                        l10n,
                                        isTablet: true,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (canDismiss)
                  PositionedDirectional(
                    top: AppConstants.itemSpacing,
                    end: AppConstants.itemSpacing,
                    child: _DismissGateButton(
                      onPressed: () => _continueAsGuest(context),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    // Tablet portrait: centered header + glass card + footer trust strip.
    if (!context.isCompactLayout && context.isPortrait) {
      return Scaffold(
        body: AuthBackdrop(
          child: SafeArea(
            child: Stack(
              children: <Widget>[
                Center(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding:
                        const EdgeInsets.all(AppConstants.pagePadding * 1.5),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: _tabletPortraitMaxWidth,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          AuthBrandHeader(
                            l10n: l10n,
                            isTabletPortrait: true,
                          ),
                          const SizedBox(
                            height: AppConstants.pagePadding * 1.25,
                          ),
                          AuthGlassCard(
                            padding: const EdgeInsets.all(
                              AppConstants.pagePadding * 1.5,
                            ),
                            child: _buildGateCardContent(
                              context,
                              l10n,
                              isTablet: true,
                            ),
                          ),
                          const SizedBox(height: AppConstants.pagePadding),
                          AuthHighlightStrip(
                            l10n: l10n,
                            alignment: WrapAlignment.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (canDismiss)
                  PositionedDirectional(
                    top: AppConstants.itemSpacing,
                    end: AppConstants.itemSpacing,
                    child: _DismissGateButton(
                      onPressed: () => _continueAsGuest(context),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    // Mobile portrait and short landscape single-column flow.
    final bool isShort = context.isShortViewport;
    final bool isCompactPhone = context.isCompact;

    return Scaffold(
      body: AuthBackdrop(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              if (canDismiss)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppConstants.sectionSpacing,
                    AppConstants.itemSpacing / 2,
                    AppConstants.sectionSpacing,
                    0,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _DismissGateButton(
                      onPressed: () => _continueAsGuest(context),
                    ),
                  ),
                ),
              Expanded(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final double verticalMargin = isShort || isCompactPhone
                        ? AppConstants.itemSpacing * 2
                        : AppConstants.sectionSpacing * 2;

                    return SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: isShort
                            ? AppConstants.sectionSpacing
                            : AppConstants.pagePadding,
                        vertical: verticalMargin / 2,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (constraints.maxHeight - verticalMargin)
                              .clamp(0.0, double.infinity),
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints:
                                const BoxConstraints(maxWidth: _cardMaxWidth),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppConstants.itemSpacing / 2,
                                  ),
                                  child: AuthBrandHeader(
                                    l10n: l10n,
                                    isCompactShort: isShort,
                                  ),
                                ),
                                const SizedBox(
                                  height: AppConstants.pagePadding,
                                ),
                                AuthGlassCard(
                                  child: _buildGateCardContent(context, l10n),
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
            ],
          ),
        ),
      ),
    );
  }
}

class _DismissGateButton extends StatelessWidget {
  const _DismissGateButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;

    return IconButton(
      onPressed: onPressed,
      icon: const Icon(Icons.close),
      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
      constraints: const BoxConstraints(
        minWidth: AppConstants.minTapTargetSize,
        minHeight: AppConstants.minTapTargetSize,
      ),
      style: IconButton.styleFrom(
        backgroundColor: scheme.surfaceContainerLowest.withValues(alpha: 0.65),
        foregroundColor: scheme.onSurface,
      ),
    );
  }
}
