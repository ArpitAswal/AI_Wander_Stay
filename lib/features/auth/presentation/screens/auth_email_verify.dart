import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/routing/app_routes/route_config.dart';

import '../../../../core/extensions/app_strings.dart';
import '../../../../core/extensions/inbuilt_widget_extension.dart';
import '../../../../core/extensions/media_query_extension.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/loading_overlay.dart';
import '../../../../core/utils/status_message.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_events.dart';
import '../bloc/auth_states.dart';
import '../widgets/auth_background.dart';
import '../../domain/repositories/auth_repository.dart';

/// Screen widget for user email verification awaiting link click.
class AuthEmailVerifyScreen extends StatefulWidget {
  /// Target user email address awaiting verification.
  final String? email;

  /// Whether the user arrived here directly after completing sign up or sign in.
  final bool fromAuth;

  /// Default constructor for Email Verification screen.
  const AuthEmailVerifyScreen({super.key, this.email, this.fromAuth = false});

  @override
  State<AuthEmailVerifyScreen> createState() => _AuthEmailVerifyScreenState();
}

class _AuthEmailVerifyScreenState extends State<AuthEmailVerifyScreen>
    with WidgetsBindingObserver {
  /// Helper to get target email either from constructor parameter or current user session.
  String? get _email =>
      widget.email ?? context.read<AuthRepository>().currentUserEmail;

  /// Cooldown seconds remaining before user can request another verification email resend.
  final ValueNotifier<int> _resendCountdown = ValueNotifier<int>(0);

  /// Periodic timer executing countdown updates.
  Timer? _timer;

  /// Starts the 30-second cooldown timer.
  void _startResendTimer() {
    _resendCountdown.value = 30;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown.value > 0) {
        _resendCountdown.value--;
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    // Register lifecycle observer to listen when user returns to app
    WidgetsBinding.instance.addObserver(this);

    // Show initial success toast only if arriving from sign in or sign up view
    if (widget.fromAuth) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.showSuccess(AppLocale.verificationEmailSent);
        }
      });
    }
  }

  @override
  void dispose() {
    // Unregister lifecycle observer on widget dispose
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _resendCountdown.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Check if app state resumed from background (e.g. after checking email app)
    if (state == AppLifecycleState.resumed) {
      // Trigger CheckVerificationStatus event to reload Firebase user metadata silently
      context.read<AuthBloc>().add(CheckVerificationStatus());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    // Header builder containing pulsing icon, title, and instruction text
    final headerWidget = Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // Outer glowing ring
            Container(
              width: context.screenWidth * 0.25,
              height: context.screenWidth * 0.25,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color:
                      (isDark ? AppColors.primaryDark : AppColors.primaryLight)
                          .withValues(alpha: 0.15),
                  width: 1.5,
                ),
              ),
            ),
            // Inner glowing ring
            Container(
              width: context.screenWidth * 0.2,
              height: context.screenWidth * 0.2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    (isDark
                            ? AppColors.primaryContainerDark
                            : AppColors.primaryContainerLight)
                        .withValues(alpha: 0.1),
                border: Border.all(
                  color:
                      (isDark ? AppColors.primaryDark : AppColors.primaryLight)
                          .withValues(alpha: 0.3),
                ),
              ),
              child: Icon(
                Icons.mark_email_unread,
                size: context.screenWidth * 0.1,
                color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          context.strings.verifyEmail,
          style: context.theme.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: isDark
                ? AppColors.primaryDark
                : context.theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: context.strings.verificationLinkSentTo),
              const TextSpan(text: ' '),
              TextSpan(
                text: _email ?? "",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? Colors.white
                      : context.theme.colorScheme.onSurface,
                ),
              ),
              const TextSpan(text: '. \n'),
              TextSpan(text: context.strings.verifyEmailInstructions),
            ],
          ),
          textAlign: TextAlign.center,
          style: context.theme.textTheme.bodySmall?.copyWith(
            color: isDark
                ? AppColors.mutedMetallic
                : context.theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );

    // Footer containing Cancel/Log Out trigger
    final footerWidget = TextButton(
      onPressed: () => context.read<AuthBloc>().add(SignOutRequested()),
      child: Text(
        context.strings.cancelLogOut,
        style: context.theme.textTheme.titleSmall?.copyWith(
          color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
          fontWeight: FontWeight.bold,
          decoration: TextDecoration.underline,
        ),
      ),
    );

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        // Manage loading overlay automatically
        if (state is AuthLoading) {
          context.showLoading();
        } else {
          context.hideLoading();
        }

        if (state is AuthFailureState) {
          context.showError(state.messageKey);
        }
        // Listen for verification email resent confirmation state
        if (state is VerificationEmailSent) {
          context.showSuccess(AppLocale.verificationEmailResent);
          _startResendTimer();
        }
        // Listen for AuthSuccess state when user's email is verified
        if (state is AuthSuccess && state.user.emailVerified) {
          context.go(homeRoute);
        }
        // Listen for log out success
        if (state is AuthSignedOut) {
          context.go(signInRoute);
        }
      },
      builder: (context, state) {
        return AuthBackground(
          footer: footerWidget,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              headerWidget,
              SizedBox(height: 24),
              // Verify Status Button
              context.themedElevatedButton(
                label: context.strings.checkVerificationStatus,
                icon: Icons.verified_user_outlined,
                onPressed: () => context.read<AuthBloc>().add(
                  CheckVerificationStatus(isSilent: false),
                ),
              ),
              const SizedBox(height: 16),

              // Resend Email Button
              ValueListenableBuilder<int>(
                valueListenable: _resendCountdown,
                builder: (context, seconds, child) {
                  final isButtonEnabled = seconds == 0;
                  return context.themedOutlinedButton(
                    label: isButtonEnabled
                        ? context.strings.resendEmail
                        : '${context.strings.resendEmail} (${seconds}s)',
                    icon: Icons.send_outlined,
                    onPressed: isButtonEnabled
                        ? () => context.read<AuthBloc>().add(
                            ResendVerificationRequested(),
                          )
                        : null,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
