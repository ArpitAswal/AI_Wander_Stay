import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/routing/app_routes/route_config.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/extensions/app_strings.dart';
import '../../../../core/extensions/inbuilt_widget_extension.dart';
import '../../../../core/extensions/media_query_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/loading_overlay.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/models/image_view_model.dart';
import '../../../../shared/widgets/image_view.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_events.dart';
import '../bloc/auth_states.dart';
import '../widgets/auth_background.dart';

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
  bool _obscurePassword = true;

  /// Local state representing confirm password visibility toggle.
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    // Release controllers when screen state is disposed
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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
    final isDark = context.isDark;

    // Header builder containing brand logo and titles
    final headerWidget = Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: isDark 
                    ? const Color(0xFFF2C200).withValues(alpha: 0.05) 
                    : Colors.black.withValues(alpha: 0.03),
                blurRadius: 20,
              ),
            ],
          ),
          padding: const EdgeInsets.all(6),
          child: ImageView(
            image: ImageViewData.asset(AppAssets.APP_LOGO),
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          context.strings.createAccount,
          style: context.theme.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Start exploring unique stays around the world.',
          style: context.theme.textTheme.bodyMedium?.copyWith(
            color: isDark ? AppColors.mutedMetallic : context.theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );

    // Footer builder containing link to navigate back to sign in
    final footerWidget = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          context.strings.alreadyHaveAccount,
          style: context.theme.textTheme.bodyMedium?.copyWith(
            color: isDark ? AppColors.mutedMetallic : context.theme.colorScheme.secondary,
          ),
        ),
        TextButton(
          onPressed: () => context.go(signInRoute),
          child: Text(
            context.strings.signIn,
            style: context.theme.textTheme.titleSmall?.copyWith(
              color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
              fontWeight: FontWeight.bold,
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

        // Handle failure state and display localized error toast
        if (state is AuthFailureState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                context.strings[state.messageKey],
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        // Handle success state
        if (state is AuthSuccess) {
          // Verify context is mounted before performing navigation
          if (context.mounted) {
            context.go('$verifyEmailRoute?email=${state.user.email}');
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
                  style: context.theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                context.themedTextField(
                  controller: _nameController,
                  hint: 'John Doe',
                  prefixIcon: Icons.person_outline,
                  validator: (val) {
                    final key = Validators.validateName(val);
                    return key != null ? context.strings[key] : null;
                  },
                ),
                const SizedBox(height: 20),

                // Email address input label
                Text(
                  context.strings.emailAddress,
                  style: context.theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                context.themedTextField(
                  controller: _emailController,
                  hint: 'john@example.com',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) {
                    final key = Validators.validateEmail(val);
                    return key != null ? context.strings[key] : null;
                  },
                ),
                const SizedBox(height: 20),

                // Password input label
                Text(
                  context.strings.password,
                  style: context.theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                context.themedTextField(
                  controller: _passwordController,
                  hint: '••••••••',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),
                  validator: (val) {
                    final key = Validators.validatePassword(val);
                    return key != null ? context.strings[key] : null;
                  },
                ),
                const SizedBox(height: 20),

                // Confirm password input label
                Text(
                  context.strings.confirmPassword,
                  style: context.theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                context.themedTextField(
                  controller: _confirmPasswordController,
                  hint: '••••••••',
                  prefixIcon: Icons.swipe_left_alt_outlined,
                  obscureText: _obscureConfirmPassword,
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                    icon: Icon(
                      _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),
                  validator: (val) {
                    final key = Validators.validateConfirmPassword(
                      _passwordController.text,
                      val,
                    );
                    return key != null ? context.strings[key] : null;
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
