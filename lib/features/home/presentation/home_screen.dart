import 'package:flutter/material.dart';

import '../../../core/extensions/app_strings.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/routing/app_routes/route_config.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../../auth/presentation/bloc/auth_events.dart';
import '../../auth/presentation/bloc/auth_states.dart';

/// Screen widget for the primary application Home view.
class HomeScreen extends StatelessWidget {
  /// Default constructor for Home screen.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSignedOut) {
          // Navigate to sign-in screen when sign-out is successful
          context.go(signInRoute);
        } else if (state is AuthFailureState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.strings[state.messageKey])),
          );
        }
      },
      child: Scaffold(
        // App bar displaying localized Home title and Sign Out action
        appBar: AppBar(
          title: Text(context.strings.homeTitle),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Sign Out',
              onPressed: () {
                // Dispatch SignOutRequested event to AuthBloc
                context.read<AuthBloc>().add(SignOutRequested());
              },
            ),
          ],
        ),
        // Body content displaying localized welcome message
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Home screen icon
              const Icon(Icons.home_outlined, size: 64, color: Colors.blue),
              const SizedBox(height: 16),
              // Localized welcome banner message
              Text(
                context.strings.welcomeMessage,
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
