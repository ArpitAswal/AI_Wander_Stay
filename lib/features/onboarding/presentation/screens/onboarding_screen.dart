import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';
import 'package:wanderstay/features/onboarding/presentation/viewmodels/onboarding_cubit.dart';
import 'package:wanderstay/features/onboarding/presentation/viewmodels/onboarding_state.dart';
import 'package:wanderstay/features/onboarding/presentation/views/onboarding_view.dart';

/// Route entry screen for onboarding.
///
/// Provides [OnboardingCubit] from [Injection], listens for completion to fade
/// into [AppRouteNames.auth], and delegates layout rendering to [OnboardingView].
class OnboardingScreen extends StatelessWidget {
  /// Creates the [OnboardingScreen].
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OnboardingCubit>(
      create: (_) => Injection.getIt<OnboardingCubit>(),
      child: BlocListener<OnboardingCubit, OnboardingState>(
        listenWhen: (OnboardingState prev, OnboardingState curr) =>
            !prev.isCompleted && curr.isCompleted,
        listener: (BuildContext context, OnboardingState state) {
          context.appNavigator.go(
            AppRouteNames.auth,
            transition: const AppFadeTransition(),
          );
        },
        child: const OnboardingView(),
      ),
    );
  }
}
