import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/routing/app_routes/route_config.dart';

import '../../../../core/extensions/app_strings.dart';
import '../../../../core/extensions/inbuilt_widget_extension.dart';
import '../../../../core/extensions/media_query_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/loading_overlay.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_events.dart';
import '../bloc/auth_states.dart';
import '../widgets/auth_background.dart';

/// Screen widget for user email verification awaiting link click.
class AuthEmailVerifyScreen extends StatefulWidget {
  /// Target user email address awaiting verification.
  final String? email;

  /// Default constructor for Email Verification screen.
  const AuthEmailVerifyScreen({super.key, this.email});

  @override
  State<AuthEmailVerifyScreen> createState() => _AuthEmailVerifyScreenState();
}

class _AuthEmailVerifyScreenState extends State<AuthEmailVerifyScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    // Register lifecycle observer to listen when user returns to app
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    // Unregister lifecycle observer on widget dispose
    WidgetsBinding.instance.removeObserver(this);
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
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: (isDark ? AppColors.primaryDark : AppColors.primaryLight).withValues(alpha: 0.15),
                  width: 1.5,
                ),
              ),
            ),
            // Inner glowing ring
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (isDark ? AppColors.primaryContainerDark : AppColors.primaryContainerLight).withValues(alpha: 0.1),
                border: Border.all(
                  color: (isDark ? AppColors.primaryDark : AppColors.primaryLight).withValues(alpha: 0.3),
                ),
              ),
              child: Icon(
                Icons.mark_email_unread,
                size: 36,
                color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          context.strings.verifyEmail,
          style: context.theme.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '${context.strings.verificationLinkSentTo} ${widget.email ?? ""}',
          textAlign: TextAlign.center,
          style: context.theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          context.strings.verifyEmailInstructions,
          textAlign: TextAlign.center,
          style: context.theme.textTheme.bodyMedium?.copyWith(
            color: isDark ? AppColors.mutedMetallic : context.theme.colorScheme.onSurfaceVariant,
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

        // Listen for failure state and display localized error message
        if (state is AuthFailureState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.strings[state.messageKey]),
              backgroundColor: Colors.red,
            ),
          );
        }
        // Listen for verification email resent confirmation state
        if (state is VerificationEmailSent) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.strings.verificationEmailResent),
              backgroundColor: Colors.green,
            ),
          );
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
          header: headerWidget,
          footer: footerWidget,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Verify Status Button
              context.themedElevatedButton(
                label: 'Check Verification Status',
                icon: Icons.verified_user_outlined,
                onPressed: () => context.read<AuthBloc>().add(CheckVerificationStatus()),
              ),
              const SizedBox(height: 16),

              // Resend Email Button
              context.themedOutlinedButton(
                label: context.strings.resendEmail,
                icon: Icons.send_outlined,
                onPressed: () => context.read<AuthBloc>().add(ResendVerificationRequested()),
              ),
            ],
          ),
        );
      },
    );
  }
}
