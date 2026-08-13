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
import '../../../../core/utils/validators.dart';
import '../../../../shared/models/image_view_model.dart';
import '../../../../shared/widgets/image_view.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_events.dart';
import '../bloc/auth_states.dart';
import '../widgets/auth_background.dart';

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
  bool _rememberMe = false;

  /// Local state representing password visibility toggle.
  bool _obscurePassword = true;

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
      if (credentials != null) {
        setState(() {
          _emailController.text = credentials['email'] ?? '';
          _passwordController.text = credentials['password'] ?? '';
          _rememberMe = true;
        });
      }
    }
  }

  @override
  void dispose() {
    // Dispose text editing controllers to release resources
    _emailController.dispose();
    _passwordController.dispose();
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
    final headerWidget = Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: isDark 
                    ? const Color(0xFFF2C200).withValues(alpha: 0.1) 
                    : Colors.black.withValues(alpha: 0.05),
                blurRadius: 30,
              ),
            ],
          ),
          padding: const EdgeInsets.all(8),
          child: ImageView(
            image: ImageViewData.asset(AppAssets.APP_LOGO),
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          context.strings.appTitle,
          style: context.theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.02,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.strings.helperText,
          style: context.theme.textTheme.bodyMedium?.copyWith(
            color: isDark ? AppColors.mutedMetallic : context.theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );

    // Footer builder containing sign up link switcher
    final footerWidget = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          context.strings.dontHaveAccount,
          style: context.theme.textTheme.bodyMedium?.copyWith(
            color: isDark ? AppColors.mutedMetallic : context.theme.colorScheme.secondary,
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

        // Listen for failure state and display localized error message
        if (state is AuthFailureState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.strings[state.messageKey]),
              backgroundColor: Colors.red,
            ),
          );
        }
        // Listen for authentication success state
        if (state is AuthSuccess) {
          final storage = context.read<LocalStorageService>();
          if (_rememberMe) {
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
              context.go('$verifyEmailRoute?email=${state.user.email}');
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
                  hint: 'nomad@wanderstay.com',
                  prefixIcon: Icons.email_outlined,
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
                        style: context.theme.textTheme.labelMedium?.copyWith(
                          color: isDark ? AppColors.primaryDark : AppColors.tertiaryLight,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Password Input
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
                const SizedBox(height: 12),

                // Remember Me checkbox
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 24,
                      width: 24,
                      child: Checkbox(
                        value: _rememberMe,
                        activeColor: isDark ? AppColors.primaryContainerDark : AppColors.primaryContainerLight,
                        onChanged: (val) {
                          setState(() {
                            _rememberMe = val ?? false;
                          });
                        },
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
                ),
                const SizedBox(height: 24),

                // Primary Sign In action button
                context.themedElevatedButton(
                  label: context.strings.signIn,
                  onPressed: _submitForm,
                ),
                const SizedBox(height: 24),

                // Social Login Divider
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: isDark 
                            ? AppColors.glassBorderDark 
                            : const Color(0x33807660),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        context.strings.continueWith.toUpperCase(),
                        style: context.theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.mutedMetallic,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: isDark 
                            ? AppColors.glassBorderDark 
                            : const Color(0x33807660),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Social Login buttons row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.read<AuthBloc>().add(GoogleSignInRequested()),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ImageView(
                              image: ImageViewData.asset(AppAssets.GOOGLE_LOGO),
                              width: 20,
                              height: 20,
                              errorBuilder: (ctx, err, stack) => const Icon(
                                Icons.g_mobiledata,
                                size: 24,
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
                        onPressed: () => context.read<AuthBloc>().add(AppleSignInRequested()),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ImageView(
                              image: ImageViewData.asset(AppAssets.APPLE_LOGO),
                              width: 20,
                              height: 20,
                              errorBuilder: (ctx, err, stack) => const Icon(
                                Icons.apple,
                                size: 24,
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
