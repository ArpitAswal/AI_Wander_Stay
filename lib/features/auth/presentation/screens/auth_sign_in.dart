import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/routing/app_routes/route_config.dart';

import '../../../../core/extensions/app_strings.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/utils/validators.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_events.dart';
import '../bloc/auth_states.dart';

/// Screen widget for email/password and social Google Sign-In.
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
    return Scaffold(
      // App bar with localized Sign In title
      appBar: AppBar(title: Text(context.strings.signIn)),
      // Consume AuthBloc states and build corresponding UI
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) async {
          // Listen for failure state and display localized error message
          if (state is AuthFailureState) {
            // Display snackbar with localized error string resolved from messageKey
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
              // Check if user's email has been verified
              if (state.user.emailVerified) {
                // Navigate to home route
                context.go(homeRoute);
              } else {
                // Navigate to email verification screen passing user email
                context.go('$verifyEmailRoute?email=${state.user.email}');
              }
            }
          }
        },
        builder: (context, state) {
          // Render progress indicator while authentication is loading
          if (state is AuthLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 24),
                  // Welcome header title
                  Text(
                    context.strings.welcomeTitle,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  // Helper subtitle text
                  Text(
                    context.strings.helperText,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 32),
                  // Email address input field
                  TextFormField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      labelText: context.strings.emailAddress,
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) {
                      final key = Validators.validateEmail(val);
                      return key != null ? context.strings[key] : null;
                    },
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  // Password input field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: context.strings.password,
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                    validator: (val) {
                      final key = Validators.validatePassword(val);
                      return key != null ? context.strings[key] : null;
                    },
                    textInputAction: TextInputAction.done,
                    // onFieldSubmitted: (_) => _submitForm(),
                  ),
                  const SizedBox(height: 12),
                  // Remember Me & Forgot Password controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            onChanged: (val) {
                              setState(() {
                                _rememberMe = val ?? false;
                              });
                            },
                          ),
                          Text(context.strings.rememberMe),
                        ],
                      ),
                      // Forgot password button
                      TextButton(
                        onPressed: () => context.push(forgotRoute),
                        child: Text(context.strings.forgotPassword),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Primary Sign In action button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _submitForm,
                      child: Text(context.strings.signIn),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Divider line with localized continue text
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          context.strings.continueWith,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Google Sign In button
                  OutlinedButton.icon(
                    onPressed: () =>
                        context.read<AuthBloc>().add(GoogleSignInRequested()),
                    icon: const Icon(Icons.g_mobiledata, size: 28),
                    label: Text(context.strings.signInWithGoogle),
                  ),
                  const SizedBox(height: 24),
                  // Sign Up navigation text button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(context.strings.dontHaveAccount),
                      TextButton(
                        onPressed: () => context.go(signUpRoute),
                        child: Text(context.strings.signUp),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
