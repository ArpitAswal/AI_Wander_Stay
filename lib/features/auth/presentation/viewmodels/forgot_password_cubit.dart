import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/forgot_password_state.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/resend_cooldown_timer.dart';

/// Route-scoped [Cubit] orchestrating password-reset requests, anti-enumeration
/// `"Check your email"` transitions, and a persistent 60-second cooldown timer.
class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  /// Creates a [ForgotPasswordCubit].
  ForgotPasswordCubit(
    this._authRepository, {
    DateTime Function()? now,
  })  : _now = now ?? DateTime.now,
        super(const ForgotPasswordState()) {
    _cooldownTimer = ResendCooldownTimer(
      onTick: _onTimerTick,
      now: _now,
    );
    _syncCooldown(overrideSentAt: _authRepository.lastPasswordResetSentAt);
  }

  final AuthRepository _authRepository;
  final DateTime Function() _now;
  late final ResendCooldownTimer _cooldownTimer;
  DateTime? _fallbackSentAt;

  /// Submits a password-reset email request for [rawEmail].
  Future<void> submit(
    String rawEmail, {
    String? languageCode,
  }) async {
    final String normalizedEmail = rawEmail.trim().toLowerCase();
    if (!state.canSend || normalizedEmail.isEmpty) return;

    emit(
      state.copyWith(
        status: ForgotPasswordStatus.submitting,
        submittedEmail: normalizedEmail,
        clearEmailError: true,
        clearBanner: true,
        sentNoticeSequence: 0,
      ),
    );

    await _dispatchReset(
      email: normalizedEmail,
      languageCode: languageCode,
      isResend: false,
    );
  }

  /// Resends the password-reset link to `state.submittedEmail` and restarts the
  /// 60-second cooldown.
  Future<void> resend({String? languageCode}) async {
    if (!state.canSend || state.submittedEmail.isEmpty) return;

    emit(
      state.copyWith(
        status: ForgotPasswordStatus.resending,
        clearEmailError: true,
        clearBanner: true,
      ),
    );

    await _dispatchReset(
      email: state.submittedEmail,
      languageCode: languageCode,
      isResend: true,
    );
  }

  /// Returns to the request form while preserving any active cooldown timer so
  /// changing email addresses cannot bypass rate limits.
  void tryDifferentEmail() {
    if (state.isBusy) return;
    emit(
      state.copyWith(
        status: ForgotPasswordStatus.idle,
        clearEmailError: true,
        clearBanner: true,
        sentNoticeSequence: 0,
      ),
    );
  }

  /// Clears server-returned field/banner errors when the user edits the email.
  void clearEmailError() {
    if (state.emailErrorKey == null && state.bannerKind == null) return;
    emit(state.copyWith(clearEmailError: true, clearBanner: true));
  }

  /// Re-evaluates wall-clock cooldown when the app resumes from background.
  void onAppResumed() {
    if (isClosed) return;
    _syncCooldown();
  }

  Future<void> _dispatchReset({
    required String email,
    required String? languageCode,
    required bool isResend,
  }) async {
    try {
      if (languageCode != null && languageCode.isNotEmpty) {
        await _authRepository.setLanguageCode(languageCode);
      }
      await _authRepository.sendPasswordResetEmail(email);
      if (isClosed) return;

      final DateTime sentAt = _authRepository.lastPasswordResetSentAt ?? _now();
      _fallbackSentAt = sentAt;
      _syncCooldown(
        overrideSentAt: sentAt,
        nextStatus: ForgotPasswordStatus.sent,
        nextSentNoticeSequence: isResend ? state.sentNoticeSequence + 1 : 0,
      );
    } on InvalidEmailAuthException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: isResend
              ? ForgotPasswordStatus.sent
              : ForgotPasswordStatus.failure,
          emailErrorKey: error.errorKey,
          clearBanner: true,
        ),
      );
    } on TooManyRequestsAuthException {
      if (isClosed) return;
      final DateTime sentAt = _authRepository.lastPasswordResetSentAt ?? _now();
      _fallbackSentAt = sentAt;
      _syncCooldown(
        overrideSentAt: sentAt,
        nextStatus:
            isResend ? ForgotPasswordStatus.sent : ForgotPasswordStatus.failure,
        bannerKind: ForgotPasswordBannerKind.tooManyRequests,
        isRetryable: false,
      );
    } on NetworkAuthException {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: isResend
              ? ForgotPasswordStatus.sent
              : ForgotPasswordStatus.failure,
          bannerKind: ForgotPasswordBannerKind.networkError,
          isRetryable: true,
        ),
      );
    } on AuthException {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: isResend
              ? ForgotPasswordStatus.sent
              : ForgotPasswordStatus.failure,
          bannerKind: ForgotPasswordBannerKind.genericError,
          isRetryable: true,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: isResend
              ? ForgotPasswordStatus.sent
              : ForgotPasswordStatus.failure,
          bannerKind: ForgotPasswordBannerKind.genericError,
          isRetryable: true,
        ),
      );
    }
  }

  DateTime? get _effectiveSentAt =>
      _authRepository.lastPasswordResetSentAt ?? _fallbackSentAt;

  void _onTimerTick() {
    if (isClosed) {
      _cooldownTimer.stop();
      return;
    }
    _syncCooldown();
  }

  void _syncCooldown({
    DateTime? overrideSentAt,
    ForgotPasswordStatus? nextStatus,
    int? nextSentNoticeSequence,
    ForgotPasswordBannerKind? bannerKind,
    bool? isRetryable,
  }) {
    final CooldownSnapshot snapshot = _cooldownTimer.evaluate(
      overrideSentAt ?? _effectiveSentAt,
    );

    if (state.cooldownRemainingSeconds != snapshot.cooldownRemainingSeconds ||
        nextStatus != null ||
        nextSentNoticeSequence != null ||
        bannerKind != null) {
      emit(
        state.copyWith(
          status: nextStatus,
          cooldownRemainingSeconds: snapshot.cooldownRemainingSeconds,
          sentNoticeSequence: nextSentNoticeSequence,
          bannerKind: bannerKind,
          isRetryable: isRetryable,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _cooldownTimer.stop();
    return super.close();
  }
}
