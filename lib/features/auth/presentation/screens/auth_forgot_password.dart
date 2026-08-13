import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/routing/app_routes/route_config.dart';

import '../../../../core/extensions/app_strings.dart';
import '../../../../core/utils/validators.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_events.dart';
import '../bloc/auth_states.dart';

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
    return Scaffold(
      // App bar with localized Reset Password title
      appBar: AppBar(title: Text(context.strings.resetPassword)),
      // Consume AuthBloc states and build UI
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          // Listen for failure state and display localized error message
          if (state is AuthFailureState) {
            // Show snackbar displaying localized error resolved from messageKey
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
          // Display progress indicator while recovery request is loading
          if (state is AuthLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Lock icon indicator
                  const Icon(
                    Icons.lock_reset,
                    size: 64,
                    color: Colors.blueGrey,
                  ),
                  const SizedBox(height: 24),
                  // Localized reset password instructions text
                  Text(
                    context.strings.resetPasswordInstructions,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 32),
                  // Target email address input field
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
                    textInputAction: TextInputAction.done,
                    // onFieldSubmitted: (_) => _submitForm(),
                  ),
                  const SizedBox(height: 24),
                  // Submit action button to dispatch recovery link
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _submitForm,
                      child: Text(context.strings.sendRecoveryLink),
                    ),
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
