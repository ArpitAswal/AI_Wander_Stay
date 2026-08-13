import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/routing/app_routes/route_config.dart';

import '../../../../core/extensions/app_strings.dart';
import '../../../../core/extensions/inbuilt_widget_extension.dart';
import '../../../../core/extensions/media_query_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/loading_overlay.dart';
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

  @override
  void dispose() {
    // Clean up email controller when screen is disposed
    _emailController.dispose();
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
    final isDark = context.isDark;

    // Header builder containing lock icon container, title, and instruction text
    final headerWidget = Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: isDark ? AppColors.glassBgDark : const Color(0xFFEFEEEB),
            shape: BoxShape.circle,
            border: Border.all(
              color: isDark ? AppColors.glassBorderDark : Colors.white.withValues(alpha: 0.5),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
              ),
            ],
          ),
          child: Icon(
            Icons.lock_reset,
            size: 32,
            color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          context.strings.resetPassword,
          style: context.theme.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          context.strings.resetPasswordInstructions,
          textAlign: TextAlign.center,
          style: context.theme.textTheme.bodyMedium?.copyWith(
            color: isDark ? AppColors.mutedMetallic : context.theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );

    // Footer containing link to return to Sign In
    final footerWidget = GestureDetector(
      onTap: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(signInRoute);
        }
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.arrow_back,
            size: 16,
            color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
          ),
          const SizedBox(width: 8),
          Text(
            'Back to Sign In',
            style: context.theme.textTheme.titleSmall?.copyWith(
              color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
              fontWeight: FontWeight.bold,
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

        // Listen for failure state and display localized error message
        if (state is AuthFailureState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.strings[state.messageKey]),
              backgroundColor: Colors.red,
            ),
          );
        }
        // Listen for password reset email sent confirmation state
        if (state is PasswordResetEmailSent) {
          // Display localized success confirmation toast
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.strings.passwordResetSent),
              backgroundColor: Colors.green,
            ),
          );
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
          onBack: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(signInRoute);
            }
          },
          header: headerWidget,
          footer: footerWidget,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Email input title label
                Text(
                  context.strings.emailAddress,
                  style: context.theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                // Target email address input field
                context.themedTextField(
                  controller: _emailController,
                  hint: 'nomad@wanderstay.com',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) {
                    final key = Validators.validateEmail(val);
                    return key != null ? context.strings[key] : null;
                  },
                ),
                const SizedBox(height: 24),

                // Submit action button to dispatch recovery link
                context.themedElevatedButton(
                  label: context.strings.sendRecoveryLink,
                  onPressed: _submitForm,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
