import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/utils/app_validators.dart';
import 'package:wanderstay/core/utils/loading_overlay.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/forgot_password_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/forgot_password_state.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_back_button.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_glass_card.dart';
import 'package:wanderstay/features/auth/presentation/widgets/forgot_password_cards.dart';

/// Password reset screen supporting request & anti-enumeration confirmation
/// states in a centered, width-constrained glassmorphism column across phone
/// and tablet viewports.
class ForgotPasswordScreen extends StatelessWidget {
  /// Creates a [ForgotPasswordScreen].
  const ForgotPasswordScreen({
    this.initialEmail,
    super.key,
  });

  /// Optional email carried from `SignInScreen` via `AppNavigationOptions` to
  /// prefill the email input without auto-submitting.
  final String? initialEmail;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ForgotPasswordCubit>(
      create: (_) => Injection.getIt<ForgotPasswordCubit>(),
      child: _ForgotPasswordView(initialEmail: initialEmail),
    );
  }
}

class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView({this.initialEmail});

  final String? initialEmail;

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView>
    with WidgetsBindingObserver {
  static const double _mobileCardMaxWidth = 440.0;
  static const double _tabletCardMaxWidth = 520.0;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  final FocusNode _emailFocus = FocusNode();

  bool _submittedOnce = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _emailController = TextEditingController(
      text: widget.initialEmail?.trim() ?? '',
    );
  }

  @override
  void dispose() {
    LoadingOverlay.hide();
    WidgetsBinding.instance.removeObserver(this);
    _emailFocus.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<ForgotPasswordCubit>().onAppResumed();
    }
  }

  void _clearFocus() {
    _emailFocus.unfocus();
    context.unfocusKeyboard();
  }

  void _handleBack() {
    _clearFocus();
    if (context.appNavigator.canPop) {
      context.appNavigator.pop();
    } else {
      context.appNavigator.go(AppRouteNames.signIn);
    }
  }

  void _onSubmit(AppLocalizations l10n) {
    if (!_submittedOnce) {
      setState(() => _submittedOnce = true);
    }

    final bool isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      _emailFocus.requestFocus();
      return;
    }

    _clearFocus();
    final String languageCode = Localizations.localeOf(context).languageCode;
    context.read<ForgotPasswordCubit>().submit(
          _emailController.text,
          languageCode: languageCode,
        );
  }

  void _onResend() {
    final String languageCode = Localizations.localeOf(context).languageCode;
    context.read<ForgotPasswordCubit>().resend(languageCode: languageCode);
  }

  void _onTryDifferentEmail() {
    setState(() => _submittedOnce = false);
    _emailController.clear();
    context.read<ForgotPasswordCubit>().tryDifferentEmail();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _emailFocus.requestFocus();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final bool isCompact = context.isCompact;
    final bool isShort = context.isShortViewport;

    return BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
      listenWhen: (
        ForgotPasswordState previous,
        ForgotPasswordState current,
      ) =>
          previous.isBusy != current.isBusy ||
          previous.status != current.status ||
          previous.sentNoticeSequence != current.sentNoticeSequence,
      listener: (BuildContext context, ForgotPasswordState state) {
        if (state.isBusy) {
          context.showLoading(message: l10n.sendingResetLink);
        } else {
          context.hideLoading();
        }
        if (state.status == ForgotPasswordStatus.sent &&
            !state.isBusy &&
            state.bannerKind == null &&
            state.emailErrorKey == null) {
          if (state.sentNoticeSequence > 0) {
            context.showSuccessToast(l10n.verifyEmailStatusSent);
          } else {
            context.showSuccessToast(l10n.resetPasswordSentToast);
          }
        }
      },
      builder: (BuildContext context, ForgotPasswordState state) {
        final double horizontalPadding = isCompact
            ? AppConstants.pagePadding
            : AppConstants.pagePadding * 1.5;
        final double topClearance =
            AppConstants.minTapTargetSize + AppConstants.sectionSpacing;
        final double bottomPadding = isShort
            ? AppConstants.sectionSpacing
            : AppConstants.pagePadding * 1.5;

        return Scaffold(
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _clearFocus,
            child: AuthBackdrop(
              child: SafeArea(
                child: Stack(
                  children: <Widget>[
                    LayoutBuilder(
                      builder: (
                        BuildContext context,
                        BoxConstraints constraints,
                      ) {
                        return SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            topClearance,
                            horizontalPadding,
                            bottomPadding,
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: (constraints.maxHeight -
                                      topClearance -
                                      bottomPadding)
                                  .clamp(0.0, double.infinity),
                            ),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: isCompact
                                      ? _mobileCardMaxWidth
                                      : _tabletCardMaxWidth,
                                ),
                                child: AuthGlassCard(
                                  padding: EdgeInsets.all(
                                    isShort
                                        ? AppConstants.sectionSpacing
                                        : AppConstants.pagePadding *
                                            (isCompact ? 1.0 : 1.5),
                                  ),
                                  child: state.isSuccessView
                                      ? ForgotPasswordSentCard(
                                          state: state,
                                          l10n: l10n,
                                          onResend: _onResend,
                                          onRetry: _onResend,
                                          onTryDifferentEmail:
                                              _onTryDifferentEmail,
                                          onBackToLogin: _handleBack,
                                          isTablet: !isCompact,
                                          isCompactShort: isShort,
                                        )
                                      : ForgotPasswordRequestCard(
                                          formKey: _formKey,
                                          submittedOnce: _submittedOnce,
                                          state: state,
                                          l10n: l10n,
                                          emailController: _emailController,
                                          emailFocus: _emailFocus,
                                          validateEmail: (String? v) =>
                                              AppValidators.email(v, l10n),
                                          onEmailChanged: () => context
                                              .read<ForgotPasswordCubit>()
                                              .clearEmailError(),
                                          onSubmit: () => _onSubmit(l10n),
                                          onRetry: () => _onSubmit(l10n),
                                          isTablet: !isCompact,
                                          isCompactShort: isShort,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppConstants.itemSpacing),
                      child: AuthBackButton(onPressed: _handleBack),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
