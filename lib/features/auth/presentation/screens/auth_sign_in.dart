import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/routing/app_routes/route_config.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/extensions/app_strings.dart';
import '../../../../core/extensions/inbuilt_widget_extension.dart';
import '../../../../core/extensions/media_query_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/utils/loading_overlay.dart';
import '../../../../core/utils/status_message.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/models/image_view_model.dart';
import '../../../../shared/widgets/image_view.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_events.dart';
import '../bloc/auth_states.dart';
import '../widgets/auth_background.dart';
import '../widgets/auth_header.dart';

/// Screen widget for email/password and social Google/Apple Sign-In.
class AuthSignInScreen extends StatefulWidget {
  /// Default constructor for Sign-In screen.
  const AuthSignInScreen({super.key});

  @override
  State<AuthSignInScreen> createState() => _AuthSignInScreenState();
}

class _AuthSignInScreenState extends State<AuthSignInScreen> {
  /// Global key identifying the sign in Form widget state.
  final _formKey = GlobalKey<FormState>();

  /// Text editing controller managing email input state.
  final _emailController = TextEditingController();

  /// Text editing controller managing password input state.
  final _passwordController = TextEditingController();

  /// Local state representing "Remember Me" preference.
  final ValueNotifier<bool> _rememberMe = ValueNotifier<bool>(false);

  /// Local state representing password visibility toggle.
  final ValueNotifier<bool> _obscurePassword = ValueNotifier<bool>(true);

  @override
  void initState() {
    super.initState();
    // Safely load saved credentials after the initial frame renders
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _loadSavedCredentials(),
    );
  }

  /// Loads saved credentials from secure storage if Remember Me is active.
  Future<void> _loadSavedCredentials() async {
    final storage = context.read<LocalStorageService>();
    if (storage.isRememberMe) {
      final credentials = await storage.getCredentials();
      if (credentials != null && mounted) {
        _emailController.text = credentials['email'] ?? '';
        _passwordController.text = credentials['password'] ?? '';
        _rememberMe.value = true;
      }
    }
  }

  @override
  void dispose() {
    // Dispose text editing controllers and value notifiers to release resources
    _emailController.dispose();
    _passwordController.dispose();
    _rememberMe.dispose();
    _obscurePassword.dispose();
    super.dispose();
  }

  /// Validates input form and dispatches sign in event to AuthBloc.
  void _submitForm() {
    // Validate form input fields
    if (_formKey.currentState?.validate() ?? false) {
      // Dispatch sign in requested event to AuthBloc
      context.read<AuthBloc>().add(
        SignInRequested(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    // Header builder containing brand logo and titles
    final headerWidget = AuthHeader(
      title: context.strings.welcomeTitle,
      subtitle: context.strings.helperText,
      logoSize: context.screenWidth * 0.2,
    );

    // Footer builder containing sign up link switcher
    final footerWidget = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          context.strings.dontHaveAccount,
          style: context.theme.textTheme.bodyMedium?.copyWith(
            color: isDark
                ? AppColors.mutedMetallic
                : context.theme.colorScheme.secondary,
          ),
        ),
        TextButton(
          onPressed: () => context.go(signUpRoute),
          child: Text(
            context.strings.signUp,
            style: context.theme.textTheme.titleSmall?.copyWith(
              color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) async {
        // Manage loading overlay automatically
        if (state is AuthLoading) {
          context.showLoading();
        } else {
          context.hideLoading();
        }

        if (state is AuthFailureState) {
          context.showError(state.messageKey);
        }
        // Listen for authentication success state
        if (state is AuthSuccess) {
          final storage = context.read<LocalStorageService>();
          if (_rememberMe.value) {
            await storage.setRememberMe(true);
            await storage.saveCredentials(
              _emailController.text.trim(),
              _passwordController.text.trim(),
            );
          } else {
            await storage.setRememberMe(false);
            await storage.clearCredentials();
          }

          // Verify if context is still mounted before navigating
          if (context.mounted) {
            if (state.user.emailVerified) {
              context.go(homeRoute);
            } else {
              context.go('$verifyEmailRoute?email=${state.user.email}&fromAuth=true');
            }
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
                // Email input field title label
                Text(
                  context.strings.emailAddress,
                  style: context.theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                // Email Input
                context.themedTextField(
                  controller: _emailController,
                  hint: context.strings.emailHint,
                  prefixIcon: Icon(Icons.email_outlined),
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) {
                    final key = Validators.validateEmail(val);
                    return key != null ? context.strings[key] : null;
                  },
                ),
                const SizedBox(height: 20),

                // Password input field title label with Forgot Password link
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.strings.password,
                      style: context.theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.push(forgotRoute),
                      child: Text(
                        context.strings.forgotPassword,
                        style: context.theme.textTheme.labelSmall?.copyWith(
                          color: isDark
                              ? AppColors.primaryDark
                              : AppColors.primaryLight,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Password Input
                ValueListenableBuilder<bool>(
                  valueListenable: _obscurePassword,
                  builder: (context, obscure, child) {
                    return context.themedTextField(
                      controller: _passwordController,
                      hint: '••••••••',
                      prefixIcon: Icon(Icons.lock_outline),
                      obscureText: obscure,
                      suffixIcon: IconButton(
                        onPressed: () {
                          _obscurePassword.value = !_obscurePassword.value;
                        },
                        icon: Icon(
                          obscure ? Icons.visibility_off : Icons.visibility,
                        ),
                      ),
                      validator: (val) {
                        final key = Validators.validatePassword(val);
                        return key != null ? context.strings[key] : null;
                      },
                    );
                  },
                ),
                const SizedBox(height: 12),

                // Remember Me checkbox
                ValueListenableBuilder<bool>(
                  valueListenable: _rememberMe,
                  builder: (context, remember, child) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(width: 12),
                        SizedBox(
                          height: context.screenWidth * 0.04,
                          width: context.screenWidth * 0.04,
                          child: Checkbox(
                            value: remember,
                            activeColor: isDark
                                ? AppColors.primaryContainerDark
                                : AppColors.primaryContainerLight,
                            onChanged: (val) {
                              _rememberMe.value = val ?? false;
                            },
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadiusGeometry.circular(
                                context.screenWidth * 0.01,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          context.strings.rememberMe,
                          style: context.theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Primary Sign In action button
                context.themedElevatedButton(
                  label: context.strings.signIn,
                  onPressed: _submitForm,
                ),

                // Social Login Divider
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: context.verticalSpacing,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: isDark
                              ? AppColors.glassBorderDark
                              : AppColors.outlineLight.withValues(alpha: 0.2),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          context.strings.continueWith.toUpperCase(),
                          style: context.theme.textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppColors.mutedMetallic
                                : context.theme.colorScheme.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: isDark
                              ? AppColors.glassBorderDark
                              : AppColors.outlineLight.withValues(alpha: 0.2),
                        ),
                      ),
                    ],
                  ),
                ),

                // Social Login buttons row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.read<AuthBloc>().add(
                          GoogleSignInRequested(),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: ImageView(
                                image: ImageViewData.asset(
                                  AppAssets.GOOGLE_LOGO,
                                ),
                                width: 24,
                                height: 24,
                                errorBuilder: (ctx, err, stack) =>
                                    const Icon(Icons.g_mobiledata, size: 24),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(context.strings.google),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.read<AuthBloc>().add(
                          AppleSignInRequested(),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: ImageView(
                                image: ImageViewData.asset(
                                  AppAssets.APPLE_LOGO,
                                ),
                                width: 24,
                                height: 24,
                                color: isDark ? Colors.white : Colors.black,
                                errorBuilder: (ctx, err, stack) =>
                                    const Icon(Icons.apple, size: 24),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(context.strings.apple),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
