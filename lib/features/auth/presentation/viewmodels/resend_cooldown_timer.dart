import 'dart:async';

import 'package:wanderstay/core/constants/app_constants.dart';

/// Immutable snapshot computed by [ResendCooldownTimer].
class CooldownSnapshot {
  /// Creates a [CooldownSnapshot].
  const CooldownSnapshot({
    required this.cooldownRemainingSeconds,
    required this.helpHintElapsed,
  });

  /// Remaining cooldown seconds before another email send is allowed.
  final int cooldownRemainingSeconds;

  /// Whether the post-send help delay has elapsed.
  final bool helpHintElapsed;
}

/// Shared wall-clock 1-second timer helper backing email resend cooldowns in
/// `EmailVerificationCubit` and `ForgotPasswordCubit`.
///
/// Computes remaining time from [DateTime] deltas rather than decrementing an
/// integer counter so mobile OS backgrounding never drifts the countdown.
final class ResendCooldownTimer {
  /// Creates a [ResendCooldownTimer].
  ResendCooldownTimer({
    required this.onTick,
    this.trackHelpHint = false,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  /// Callback invoked once per second while active countdown work remains.
  final void Function() onTick;

  /// Whether to keep ticking past the 60s cooldown until the 3-minute
  /// verification help threshold elapses.
  final bool trackHelpHint;

  final DateTime Function() _now;
  Timer? _timer;

  /// Evaluates cooldown & optional help-hint state against [sentAt] and starts or
  /// stops the periodic 1-second ticker accordingly.
  CooldownSnapshot evaluate(DateTime? sentAt) {
    if (sentAt == null) {
      stop();
      return const CooldownSnapshot(
        cooldownRemainingSeconds: 0,
        helpHintElapsed: false,
      );
    }

    final int elapsedRaw = _now().difference(sentAt).inSeconds;
    final int elapsed = elapsedRaw < 0 ? 0 : elapsedRaw;
    final int cooldownRemaining =
        (AppConstants.verificationResendCooldownSeconds - elapsed)
            .clamp(0, AppConstants.verificationResendCooldownSeconds);
    final bool helpElapsed =
        elapsed >= AppConstants.verificationHelpHintDelaySeconds;

    final bool keepRunning =
        cooldownRemaining > 0 || (trackHelpHint && !helpElapsed);
    if (keepRunning) {
      _ensureRunning();
    } else {
      stop();
    }

    return CooldownSnapshot(
      cooldownRemainingSeconds: cooldownRemaining,
      helpHintElapsed: helpElapsed,
    );
  }

  void _ensureRunning() {
    if (_timer != null) return;
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => onTick(),
    );
  }

  /// Cancels any active periodic timer.
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Formats [totalSeconds] into `m:ss` (for example `0:42`) for cooldown buttons.
  static String formatCooldown(int totalSeconds) {
    final int safe = totalSeconds < 0 ? 0 : totalSeconds;
    final int minutes = safe ~/ 60;
    final int seconds = safe % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}
