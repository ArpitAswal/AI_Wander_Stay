import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';
import 'package:wanderstay/core/utils/loading_overlay.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/core/shared_widgets/app_confirm_dialog.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/email_verification_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/email_verification_state.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_glass_card.dart';
import 'package:wanderstay/features/auth/presentation/widgets/email_verification_card.dart';

enum _VerificationAction { check, resend, discard }

/// Email verification flow screen aligned with WanderStay's Material 3
/// glassmorphism design.
///
/// Renders a single centered, width-constrained column across all mobile and
/// tablet breakpoints with no `AppBar` or back button (`PopScope` maps Android
/// Back to `"Continue browsing"`).
class EmailVerificationScreen extends StatelessWidget {
  /// Creates an [EmailVerificationScreen].
  const EmailVerificationScreen({
    this.redirectFrom,
    super.key,
  });

  /// Optional validated internal destination preserved across verification.
  final String? redirectFrom;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<EmailVerificationCubit>(
      create: (_) => Injection.getIt<EmailVerificationCubit>(),
      child: _EmailVerificationView(redirectFrom: redirectFrom),
    );
  }
}

class _EmailVerificationView extends StatefulWidget {
  const _EmailVerificationView({this.redirectFrom});

  final String? redirectFrom;

  @override
  State<_EmailVerificationView> createState() => _EmailVerificationViewState();
}

class _EmailVerificationViewState extends State<_EmailVerificationView>
    with WidgetsBindingObserver {
  static const double _mobileCardMaxWidth = 440.0;
  static const double _tabletCardMaxWidth = 520.0;

  _VerificationAction _lastAction = _VerificationAction.check;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    LoadingOverlay.hide();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<EmailVerificationCubit>().onAppResumed();
    }
  }

  void _handleContinueBrowsing() {
    if (context.appNavigator.canPop) {
      context.appNavigator.pop();
    } else {
      context.appNavigator.go(
        AppRouteNames.explore,
        transition: const AppFadeTransition(),
      );
    }
  }

  void _handleCheckVerified() {
    _lastAction = _VerificationAction.check;
    context.read<EmailVerificationCubit>().checkVerified();
  }

  void _handleResendEmail() {
    _lastAction = _VerificationAction.resend;
    final String languageCode = Localizations.localeOf(context).languageCode;
    context
        .read<EmailVerificationCubit>()
        .resendEmail(languageCode: languageCode);
  }

  Future<void> _executeDiscard(EmailVerificationCubit cubit) async {
    _lastAction = _VerificationAction.discard;
    await cubit.discardAccountForDifferentEmail();
  }

  Future<void> _confirmAndDiscardAccount(
    AppLocalizations l10n,
    String email,
  ) async {
    final EmailVerificationCubit cubit = context.read<EmailVerificationCubit>();
    if (cubit.state.isBusy) return;

    final bool confirmed = await AppConfirmDialog.show(
      context,
      routeName: AppRouteNames.discardAccountConfirmDialog,
      title: l10n.discardAccountDialogTitle,
      message: l10n.discardAccountDialogBody(email),
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.removeAccountConfirm,
    );

    if (confirmed && mounted) {
      await _executeDiscard(cubit);
    }
  }

  void _handleRetryNotice(
    AppLocalizations l10n,
    EmailVerificationState state,
  ) {
    switch (_lastAction) {
      case _VerificationAction.check:
        _handleCheckVerified();
      case _VerificationAction.resend:
        if (state.canResend) {
          _handleResendEmail();
        } else {
          _handleCheckVerified();
        }
      case _VerificationAction.discard:
        _confirmAndDiscardAccount(l10n, state.email);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final bool showBookingChip =
        AppRoutes.isBookingDestination(widget.redirectFrom);
    final bool isCompact = context.isCompact;
    final bool isShort = context.isShortViewport;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          _handleContinueBrowsing();
        }
      },
      child: BlocConsumer<EmailVerificationCubit, EmailVerificationState>(
        listenWhen: (
          EmailVerificationState previous,
          EmailVerificationState current,
        ) =>
            previous.status != current.status ||
            previous.noticeSequence != current.noticeSequence,
        listener: (BuildContext context, EmailVerificationState state) {
          switch (state.status) {
            case EmailVerificationStatus.idle:
              context.hideLoading();
            case EmailVerificationStatus.checking:
              context.showLoading(message: l10n.verifyEmailCheckingOverlay);
            case EmailVerificationStatus.resending:
              context.showLoading(message: l10n.verifyEmailResendingOverlay);
            case EmailVerificationStatus.discarding:
              context.showLoading(message: l10n.verifyEmailDiscardingOverlay);
          }
          if (state.noticeKind == EmailVerificationNoticeKind.sent &&
              !state.isBusy) {
            context.showSuccessToast(l10n.verifyEmailStatusSent);
          }
        },
        builder: (BuildContext context, EmailVerificationState state) {
          return Scaffold(
            body: AuthBackdrop(
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    return SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact
                            ? AppConstants.pagePadding
                            : AppConstants.pagePadding * 1.5,
                        vertical: isShort
                            ? AppConstants.sectionSpacing
                            : AppConstants.pagePadding,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (constraints.maxHeight -
                                  (isShort
                                      ? AppConstants.sectionSpacing * 2
                                      : AppConstants.pagePadding * 2))
                              .clamp(0.0, double.infinity),
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: isCompact
                                  ? _mobileCardMaxWidth
                                  : _tabletCardMaxWidth,
                            ),
                            child: EmailVerificationCard(
                              state: state,
                              l10n: l10n,
                              showBookingContextChip: showBookingChip,
                              isTablet: !isCompact,
                              isCompactShort: isShort,
                              onCheckVerified: _handleCheckVerified,
                              onResendEmail: _handleResendEmail,
                              onRetryNotice: () =>
                                  _handleRetryNotice(l10n, state),
                              onContinueBrowsing: _handleContinueBrowsing,
                              onUseDifferentEmail: () =>
                                  _confirmAndDiscardAccount(l10n, state.email),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
