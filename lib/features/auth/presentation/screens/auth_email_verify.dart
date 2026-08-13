import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/routing/app_routes/route_config.dart';

import '../../../../core/extensions/app_strings.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_events.dart';
import '../bloc/auth_states.dart';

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
    return Scaffold(
      // App bar with localized Verify Email title
      appBar: AppBar(title: Text(context.strings.verifyEmail)),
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
          // Listen for verification email resent confirmation state
          if (state is VerificationEmailSent) {
            // Show localized snackbar confirming email resend
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.strings.verificationEmailResent)),
            );
          }
          // Listen for AuthSuccess state when user's email is verified
          if (state is AuthSuccess && state.user.emailVerified) {
            // Route user directly to home page
            context.go(homeRoute);
          }
        },
        builder: (context, state) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Mail icon indicator
                  const Icon(
                    Icons.mark_email_unread_outlined,
                    size: 64,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 16),
                  // Display target user email with localized prefix
                  Text(
                    '${context.strings.verificationLinkSentTo}\n${widget.email ?? ""}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Localized verification instructions body text
                  Text(
                    context.strings.verifyEmailInstructions,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 32),
                  // Action button to resend verification email
                  TextButton(
                    onPressed: () => context.read<AuthBloc>().add(
                      ResendVerificationRequested(),
                    ),
                    child: Text(context.strings.resendEmail),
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
