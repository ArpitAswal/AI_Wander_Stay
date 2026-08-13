import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/routing/app_routes/route_config.dart';

import '../../../../core/extensions/app_strings.dart';
import '../../../../core/utils/validators.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_events.dart';
import '../bloc/auth_states.dart';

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
    return Scaffold(
      // App bar with localized Create Account title
      appBar: AppBar(title: Text(context.strings.createAccount)),
      // Consume AuthBloc states and build corresponding UI
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          // Handle failure state and display localized error toast
          if (state is AuthFailureState) {
            // Show snackbar displaying localized error resolved from messageKey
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
              // Navigate to email verification screen passing user email
              context.go('$verifyEmailRoute?email=${state.user.email}');
            }
          }
        },
        builder: (context, state) {
          // Display progress indicator while registration request is loading
          if (state is AuthLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  // Full name input field
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: context.strings.fullName,
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                    validator: (val) {
                      final key = Validators.validateName(val);
                      return key != null ? context.strings[key] : null;
                    },
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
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
                    decoration: InputDecoration(
                      labelText: context.strings.password,
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                    obscureText: true,
                    validator: (val) {
                      final key = Validators.validatePassword(val);
                      return key != null ? context.strings[key] : null;
                    },
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  // Confirm password input field
                  TextFormField(
                    controller: _confirmPasswordController,
                    decoration: InputDecoration(
                      labelText: context.strings.confirmPassword,
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                    obscureText: true,
                    validator: (val) {
                      final key = Validators.validateConfirmPassword(
                        _passwordController.text,
                        val,
                      );
                      return key != null ? context.strings[key] : null;
                    },
                    textInputAction: TextInputAction.done,
                    // onFieldSubmitted: (_) => _submitForm(),
                  ),
                  const SizedBox(height: 32),
                  // Submit registration button
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _submitForm,
                      child: Text(context.strings.signUp),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Switch to sign in view button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(context.strings.alreadyHaveAccount),
                      TextButton(
                        onPressed: () => context.go(signInRoute),
                        child: Text(context.strings.signIn),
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
