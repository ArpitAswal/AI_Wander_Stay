import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/routing/app_routes/route_config.dart';

import '../../../../core/extensions/app_strings.dart';
import '../../../../core/extensions/inbuilt_widget_extension.dart';
import '../../../../core/extensions/media_query_extension.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/utils/loading_overlay.dart';
import '../../../../core/utils/status_message.dart';
import '../../../../core/utils/validators.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_events.dart';
import '../bloc/auth_states.dart';
import '../widgets/auth_background.dart';

/// Screen widget for requesting password recovery email links.
class AuthForgotPasswordScreen extends StatefulWidget {
  /// Default constructor for Forgot Password screen.
  const AuthForgotPasswordScreen({super.key});

  @override
  State<AuthForgotPasswordScreen> createState() =>
      _AuthForgotPasswordScreenState();
}

class _AuthForgotPasswordScreenState extends State<AuthForgotPasswordScreen> {
  /// Global key validating the forgot password form.
  final _formKey = GlobalKey<FormState>();

  /// Text editing controller managing email address input.
  final _emailController = TextEditingController();

  /// Cooldown seconds remaining before user can request another password reset email.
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
  void dispose() {
    // Clean up email controller and timer resources when screen is disposed
    _emailController.dispose();
    _timer?.cancel();
    _resendCountdown.dispose();
    super.dispose();
  }

  /// Validates email input and dispatches ForgotPasswordRequested event to AuthBloc.
  void _submitForm() {
    // Validate form input state
    if (_formKey.currentState?.validate() ?? false) {
      // Dispatch recovery email request event to AuthBloc
      context.read<AuthBloc>().add(
        ForgotPasswordRequested(_emailController.text.trim()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Header builder containing lock icon container, title, and instruction text
    final headerWidget = Column(
      children: [
        Container(
          width: context.screenWidth * 0.2,
          height: context.screenWidth * 0.2,
          decoration: BoxDecoration(
            color: context.colorScheme.primaryContainer.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: context.isDark
                  ? context.colorScheme.primaryContainer
                  : context.colorScheme.primary,
            ),
          ),
          child: Icon(
            Icons.lock_reset,
            size: context.screenWidth * 0.1,
            color: context.isDark
                ? context.colorScheme.primaryContainer
                : context.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          context.strings.resetPassword,
          style: context.theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          context.strings.resetPasswordInstructions,
          textAlign: TextAlign.center,
          style: context.theme.textTheme.bodyMedium?.copyWith(
            color: context.theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );

    // Footer containing link to return to Sign In
    final footerWidget = TextButton(
      onPressed: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(signInRoute);
        }
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.arrow_back, color: context.colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            context.strings.backToSignIn,
            style: context.theme.textTheme.labelLarge?.copyWith(
              color: context.colorScheme.primary,
            ),
          ),
        ],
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
        // Listen for password reset email sent confirmation state
        if (state is PasswordResetEmailSent) {
          // Display localized success confirmation toast
          context.showSuccess(AppLocale.passwordResetSent);
          _startResendTimer();
          // Navigate back if possible, or route to sign in page
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(signInRoute);
          }
        }
      },
      builder: (context, state) {
        return AuthBackground(
          footer: footerWidget,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                headerWidget,
                SizedBox(height: 16),
                // Email input title label
                Text(
                  context.strings.emailAddress,
                  style: context.theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                // Target email address input field
                context.themedTextField(
                  controller: _emailController,
                  hint: context.strings.emailHint,
                  prefixIcon: Icon(Icons.email_outlined),
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) {
                    final key = Validators.validateEmail(val);
                    return key != null ? context.strings[key] : null;
                  },
                  fillColor: context.isDark
                      ? Colors.transparent
                      : Colors.white54,
                ),
                const SizedBox(height: 18),

                // Submit action button to dispatch recovery link
                ValueListenableBuilder<int>(
                  valueListenable: _resendCountdown,
                  builder: (context, seconds, child) {
                    final isButtonEnabled = seconds == 0;
                    return context.themedElevatedButton(
                      label: isButtonEnabled
                          ? context.strings.sendRecoveryLink
                          : '${context.strings.sendRecoveryLink} (${seconds}s)',
                      onPressed: isButtonEnabled ? _submitForm : null,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
