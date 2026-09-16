import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/routing/app_routes/route_config.dart';

import '../../../../core/extensions/app_strings.dart';
import '../../../../core/extensions/inbuilt_widget_extension.dart';
import '../../../../core/extensions/media_query_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/loading_overlay.dart';
import '../../../../core/utils/status_message.dart';
import '../../../../core/utils/validators.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_events.dart';
import '../bloc/auth_states.dart';
import '../widgets/auth_background.dart';
import '../widgets/auth_header.dart';

/// Screen widget for user account registration.
class AuthSignUpScreen extends StatefulWidget {
  /// Default constructor for Sign-Up screen.
  const AuthSignUpScreen({super.key});

  @override
  State<AuthSignUpScreen> createState() => _AuthSignUpScreenState();
}

class _AuthSignUpScreenState extends State<AuthSignUpScreen> {
  /// Global key for validating the form state.
  final _formKey = GlobalKey<FormState>();

  /// Text editing controller for full name input.
  final _nameController = TextEditingController();

  /// Text editing controller for email address input.
  final _emailController = TextEditingController();

  /// Text editing controller for password input.
  final _passwordController = TextEditingController();

  /// Text editing controller for password confirmation input.
  final _confirmPasswordController = TextEditingController();

  /// Local state representing password visibility toggle.
  final ValueNotifier<bool> _obscurePassword = ValueNotifier<bool>(true);

  /// Local state representing confirm password visibility toggle.
  final ValueNotifier<bool> _obscureConfirmPassword = ValueNotifier<bool>(true);

  @override
  void dispose() {
    // Release controllers and value notifiers when screen state is disposed
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _obscurePassword.dispose();
    _obscureConfirmPassword.dispose();
    super.dispose();
  }

  /// Validates form inputs and dispatches registration event to AuthBloc.
  void _submitForm() {
    // Execute validation checks on all form text fields
    if (_formKey.currentState?.validate() ?? false) {
      // Dispatch SignUpRequested event with user credentials to AuthBloc
      context.read<AuthBloc>().add(
        SignUpRequested(_emailController.text.trim(), _passwordController.text),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Header builder containing brand logo and titles
    final headerWidget = AuthHeader(
      title: context.strings.createAccount,
      subtitle: context.strings.signUpSubtitle,
      logoSize: context.screenWidth * 0.2,
    );

    // Footer builder containing link to navigate back to sign in
    final footerWidget = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          context.strings.alreadyHaveAccount,
          style: context.theme.textTheme.bodyMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        TextButton(
          onPressed: () => context.go(signInRoute),
          child: Text(
            context.strings.signIn,
            style: context.theme.textTheme.labelLarge?.copyWith(
              color: context.primaryColor,
            ),
          ),
        ),
      ],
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
        // Handle success state
        if (state is AuthSuccess) {
          // Verify context is mounted before performing navigation
          if (context.mounted) {
            context.go(
              '$verifyEmailRoute?email=${state.user.email}&fromAuth=true',
            );
          }
        }
      },
      builder: (context, state) {
        return AuthBackground(
          header: headerWidget,
          footer: footerWidget,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Full name input label
                Text(
                  context.strings.fullName,
                  style: context.theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                context.themedTextField(
                  controller: _nameController,
                  hint: context.strings.nameHint,
                  prefixIcon: Icon(Icons.person_outline),
                  inputAction: TextInputAction.next,
                  validator: (val) {
                    final key = Validators.validateName(val);
                    return key != null ? context.strings[key] : null;
                  },
                  fillColor: context.isDark
                      ? Colors.transparent
                      : Colors.white54,
                ),
                const SizedBox(height: 16),

                // Email address input label
                Text(
                  context.strings.emailAddress,
                  style: context.theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                context.themedTextField(
                  controller: _emailController,
                  hint: context.strings.emailHint,
                  prefixIcon: Icon(Icons.email_outlined),
                  keyboardType: TextInputType.emailAddress,
                  inputAction: TextInputAction.next,
                  validator: (val) {
                    final key = Validators.validateEmail(val);
                    return key != null ? context.strings[key] : null;
                  },
                  fillColor: context.isDark
                      ? Colors.transparent
                      : Colors.white54,
                ),
                const SizedBox(height: 16),

                // Password input label
                Text(
                  context.strings.password,
                  style: context.theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                ValueListenableBuilder<bool>(
                  valueListenable: _obscurePassword,
                  builder: (context, obscure, child) {
                    return context.themedTextField(
                      controller: _passwordController,
                      hint: '••••••••',
                      prefixIcon: Icon(Icons.lock_outline),
                      obscureText: obscure,
                      inputAction: TextInputAction.next,
                      suffixIcon: IconButton(
                        onPressed: () {
                          _obscurePassword.value = !_obscurePassword.value;
                        },
                        icon: Icon(
                          obscure ? Icons.visibility_off : Icons.visibility,
                        ),
                      ),
                      fillColor: context.isDark
                          ? Colors.transparent
                          : Colors.white54,
                      validator: (val) {
                        final key = Validators.validatePassword(val);
                        return key != null ? context.strings[key] : null;
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Confirm password input label
                Text(
                  context.strings.confirmPassword,
                  style: context.theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                ValueListenableBuilder<bool>(
                  valueListenable: _obscureConfirmPassword,
                  builder: (context, obscureConfirm, child) {
                    return context.themedTextField(
                      controller: _confirmPasswordController,
                      hint: '••••••••',
                      prefixIcon: Icon(Icons.swipe_left_alt_outlined),
                      inputAction: TextInputAction.done,
                      obscureText: obscureConfirm,
                      suffixIcon: IconButton(
                        onPressed: () {
                          _obscureConfirmPassword.value =
                              !_obscureConfirmPassword.value;
                        },
                        icon: Icon(
                          obscureConfirm
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                      fillColor: context.isDark
                          ? Colors.transparent
                          : Colors.white54,
                      validator: (val) {
                        final key = Validators.validateConfirmPassword(
                          _passwordController.text,
                          val,
                        );
                        return key != null ? context.strings[key] : null;
                      },
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Submit registration button
                context.themedElevatedButton(
                  label: context.strings.signUp,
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
