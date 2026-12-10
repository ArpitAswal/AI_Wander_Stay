import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/email_verification_state.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/resend_cooldown_timer.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';

/// Route-scoped [Cubit] orchestrating email verification checks, resend
/// cooldowns, background resume refreshes, 3-minute spam hint elevation, and
/// unverified account disposal on `EmailVerificationScreen`.
class EmailVerificationCubit extends Cubit<EmailVerificationState> {
  /// Creates an [EmailVerificationCubit].
  EmailVerificationCubit(
    this._authRepository,
    this._sessionCubit, {
    DateTime Function()? now,
  })  : _now = now ?? DateTime.now,
        super(
          EmailVerificationState(
            email: _resolveInitialEmail(_sessionCubit, _authRepository),
          ),
        ) {
    _cooldownTimer = ResendCooldownTimer(
      onTick: _onTimerTick,
      trackHelpHint: true,
      now: _now,
    );
    _syncTiming(overrideSentAt: _authRepository.lastVerificationSentAt);
  }

  final AuthRepository _authRepository;
  final SessionCubit _sessionCubit;
  final DateTime Function() _now;

  late final ResendCooldownTimer _cooldownTimer;
  DateTime? _fallbackSentAt;
  bool _resumeCheckInFlight = false;

  static String _resolveInitialEmail(
    SessionCubit sessionCubit,
    AuthRepository authRepository,
  ) {
    return sessionCubit.state.user?.email ??
        authRepository.currentUser?.email ??
        '';
  }

  /// Checks with Firebase Auth whether the user has verified their email.
  ///
  /// When verified, `SessionCubit.refreshUser()` emits [AuthTier.verified] so
  /// `AppRouteGuard` navigates onward without imperative routing in the Cubit.
  Future<void> checkVerified() async {
    if (state.isBusy) return;
    emit(
      state.copyWith(
        status: EmailVerificationStatus.checking,
        clearNotice: true,
      ),
    );

    try {
      final AuthUser? refreshed = await _sessionCubit.refreshUser();
      if (isClosed) return;

      if (refreshed == null || refreshed.emailVerified) {
        emit(state.copyWith(status: EmailVerificationStatus.idle));
        return;
      }

      emit(
        state.copyWith(
          email: refreshed.email.isNotEmpty ? refreshed.email : state.email,
          status: EmailVerificationStatus.idle,
          noticeKind: EmailVerificationNoticeKind.notVerifiedYet,
          noticeType: EmailVerificationNoticeType.warning,
          noticeSequence: state.noticeSequence + 1,
          isRetryable: false,
        ),
      );
    } on AuthException catch (error) {
      if (isClosed) return;
      _emitErrorNotice(error);
    } catch (_) {
      if (isClosed) return;
      _emitNotice(
        kind: EmailVerificationNoticeKind.genericError,
        type: EmailVerificationNoticeType.error,
        isRetryable: true,
      );
    }
  }

  /// Sends a new verification link in [languageCode] and starts the 60-second
  /// resend cooldown timer.
  Future<void> resendEmail({String? languageCode}) async {
    if (!state.canResend) return;
    emit(
      state.copyWith(
        status: EmailVerificationStatus.resending,
        clearNotice: true,
      ),
    );

    try {
      if (languageCode != null && languageCode.isNotEmpty) {
        await _authRepository.setLanguageCode(languageCode);
      }
      await _authRepository.sendEmailVerification();
      if (isClosed) return;

      final DateTime sentAt = _authRepository.lastVerificationSentAt ?? _now();
      _fallbackSentAt = sentAt;
      _syncTiming(
          overrideSentAt: sentAt, nextStatus: EmailVerificationStatus.idle);
      emit(
        state.copyWith(
          status: EmailVerificationStatus.idle,
          noticeKind: EmailVerificationNoticeKind.sent,
          noticeType: EmailVerificationNoticeType.info,
          noticeSequence: state.noticeSequence + 1,
          isRetryable: false,
        ),
      );
    } on TooManyRequestsAuthException {
      if (isClosed) return;
      final DateTime sentAt = _authRepository.lastVerificationSentAt ?? _now();
      _fallbackSentAt = sentAt;
      _syncTiming(
          overrideSentAt: sentAt, nextStatus: EmailVerificationStatus.idle);
      _emitNotice(
        kind: EmailVerificationNoticeKind.tooManyRequests,
        type: EmailVerificationNoticeType.error,
      );
    } on UserNotFoundAuthException {
      if (isClosed) return;
      await _safeRefreshAfterMissingUser();
    } on AuthException catch (error) {
      if (isClosed) return;
      _emitErrorNotice(error);
    } catch (_) {
      if (isClosed) return;
      _emitNotice(
        kind: EmailVerificationNoticeKind.genericError,
        type: EmailVerificationNoticeType.error,
        isRetryable: true,
      );
    }
  }

  /// Silent background-resume handler called from `WidgetsBindingObserver`.
  ///
  /// Resynchronizes the wall-clock cooldown/hint state and quietly checks
  /// `SessionCubit.refreshUser()` without displaying errors if offline.
  Future<void> onAppResumed() async {
    if (isClosed) return;
    _syncTiming(overrideSentAt: _effectiveSentAt);

    if (state.isBusy ||
        _resumeCheckInFlight ||
        _sessionCubit.state.tier != AuthTier.unverified) {
      return;
    }

    _resumeCheckInFlight = true;
    try {
      await _sessionCubit.refreshUser();
    } catch (_) {
      // Background resume checks fail silently to avoid noisy resume banners.
    } finally {
      _resumeCheckInFlight = false;
    }
  }

  /// Reloads and discards the unverified account (with sign-out fallback if
  /// Firebase requires re-authentication) so the user can re-register with a
  /// different email.
  Future<DiscardAccountOutcome?> discardAccountForDifferentEmail() async {
    if (state.isBusy) return null;
    emit(
      state.copyWith(
        status: EmailVerificationStatus.discarding,
        clearNotice: true,
      ),
    );

    try {
      final DiscardAccountOutcome outcome =
          await _sessionCubit.discardUnverifiedAccount();
      if (!isClosed) {
        emit(state.copyWith(status: EmailVerificationStatus.idle));
      }
      return outcome;
    } on NetworkAuthException {
      if (!isClosed) {
        _emitNotice(
          kind: EmailVerificationNoticeKind.networkError,
          type: EmailVerificationNoticeType.error,
          isRetryable: true,
        );
      }
      return null;
    } catch (_) {
      if (!isClosed) {
        _emitNotice(
          kind: EmailVerificationNoticeKind.discardFailed,
          type: EmailVerificationNoticeType.error,
          isRetryable: true,
        );
      }
      return null;
    }
  }

  DateTime? get _effectiveSentAt =>
      _authRepository.lastVerificationSentAt ?? _fallbackSentAt;

  void _onTimerTick() {
    if (isClosed) {
      _cooldownTimer.stop();
      return;
    }
    _syncTiming();
  }

  void _syncTiming({
    DateTime? overrideSentAt,
    EmailVerificationStatus? nextStatus,
  }) {
    final CooldownSnapshot snapshot = _cooldownTimer.evaluate(
      overrideSentAt ?? _effectiveSentAt,
    );

    if (state.cooldownRemainingSeconds != snapshot.cooldownRemainingSeconds ||
        state.showProminentHelpHint != snapshot.helpHintElapsed ||
        nextStatus != null) {
      emit(
        state.copyWith(
          status: nextStatus,
          cooldownRemainingSeconds: snapshot.cooldownRemainingSeconds,
          showProminentHelpHint: snapshot.helpHintElapsed,
        ),
      );
    }
  }

  Future<void> _safeRefreshAfterMissingUser() async {
    try {
      await _sessionCubit.refreshUser();
    } catch (_) {}
    if (!isClosed) {
      emit(state.copyWith(status: EmailVerificationStatus.idle));
    }
  }

  void _emitErrorNotice(AuthException error) {
    switch (error) {
      case TooManyRequestsAuthException():
        _emitNotice(
          kind: EmailVerificationNoticeKind.tooManyRequests,
          type: EmailVerificationNoticeType.error,
        );
      case NetworkAuthException():
        _emitNotice(
          kind: EmailVerificationNoticeKind.networkError,
          type: EmailVerificationNoticeType.error,
          isRetryable: true,
        );
      case UserNotFoundAuthException():
        _safeRefreshAfterMissingUser();
      case InvalidCredentialsAuthException():
      case EmailAlreadyInUseAuthException():
      case WeakPasswordAuthException():
      case InvalidEmailAuthException():
      case UserDisabledAuthException():
      case OperationNotAllowedAuthException():
      case AccountExistsWithDifferentCredentialAuthException():
      case CredentialAlreadyInUseAuthException():
      case CancelledAuthException():
      case ProviderUnavailableAuthException():
      case RequiresRecentLoginAuthException():
      case EmailSendFailedAuthException():
      case UnknownAuthException():
        _emitNotice(
          kind: EmailVerificationNoticeKind.genericError,
          type: EmailVerificationNoticeType.error,
          isRetryable: true,
        );
    }
  }

  void _emitNotice({
    required EmailVerificationNoticeKind kind,
    required EmailVerificationNoticeType type,
    bool isRetryable = false,
  }) {
    emit(
      state.copyWith(
        status: EmailVerificationStatus.idle,
        noticeKind: kind,
        noticeType: type,
        noticeSequence: state.noticeSequence + 1,
        isRetryable: isRetryable,
      ),
    );
  }

  @override
  Future<void> close() {
    _cooldownTimer.stop();
    return super.close();
  }
}
