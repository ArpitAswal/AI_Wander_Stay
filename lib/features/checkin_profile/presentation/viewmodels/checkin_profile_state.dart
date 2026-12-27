import 'package:equatable/equatable.dart';
import 'package:wanderstay/features/checkin_profile/domain/entities/checkin_profile.dart';
import 'package:wanderstay/features/checkin_profile/domain/repositories/checkin_profile_repository.dart';

/// Immutable UI & sync state managed by `CheckinProfileCubit`.
final class CheckinProfileState extends Equatable {
  /// Creates a [CheckinProfileState].
  const CheckinProfileState({
    this.profiles = const <CheckinProfile>[],
    this.selectedIndex = 0,
    this.isLoading = false,
    this.isSaving = false,
    this.isOffline = false,
    this.hasError = false,
  });

  /// Saved check-in profiles for the signed-in user (max 2).
  final List<CheckinProfile> profiles;

  /// Currently active profile index selected on Checkout (`0` or `1`).
  final int selectedIndex;

  /// `true` while initial local DB / cloud sync is loading.
  final bool isLoading;

  /// `true` while persisting or deleting a profile.
  final bool isSaving;

  /// `true` when cloud sync failed/offline and cached local profiles are shown.
  final bool isOffline;

  /// `true` when the latest mutation failed.
  final bool hasError;

  /// Active profile selected on Checkout, or `null` when none saved yet.
  CheckinProfile? get activeProfile {
    if (profiles.isEmpty) return null;
    final int safeIndex =
        (selectedIndex >= 0 && selectedIndex < profiles.length)
            ? selectedIndex
            : 0;
    return profiles[safeIndex];
  }

  /// `true` when fewer than [CheckinProfileRepository.maxProfiles] are stored.
  bool get canAddMore => profiles.length < CheckinProfileRepository.maxProfiles;

  /// `true` when user has at least 2 saved profiles and can flip between them.
  bool get canAlternate => profiles.length > 1;

  /// Returns an updated immutable copy of [CheckinProfileState].
  CheckinProfileState copyWith({
    List<CheckinProfile>? profiles,
    int? selectedIndex,
    bool? isLoading,
    bool? isSaving,
    bool? isOffline,
    bool? hasError,
  }) {
    return CheckinProfileState(
      profiles: profiles ?? this.profiles,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isOffline: isOffline ?? this.isOffline,
      hasError: hasError ?? this.hasError,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        profiles,
        selectedIndex,
        isLoading,
        isSaving,
        isOffline,
        hasError,
      ];
}
