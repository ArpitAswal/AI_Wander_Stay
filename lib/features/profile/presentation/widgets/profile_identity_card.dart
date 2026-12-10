import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_assets.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/profile/domain/entities/user_profile.dart';

/// Guest identity prompt card rendered on `ProfileScreen` when signed out.
class ProfileGuestCard extends StatelessWidget {
  /// Creates a [ProfileGuestCard].
  const ProfileGuestCard({
    required this.l10n,
    required this.onLogInTap,
    super.key,
  });

  /// Localized strings bundle.
  final AppLocalizations l10n;

  /// Pushes `AuthScreen` (`from=/profile`) when tapping `"Log in or sign up"`.
  final VoidCallback onLogInTap;

  static const double _avatarSize = 56.0;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Center(
              child: Container(
                width: _avatarSize,
                height: _avatarSize,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_outline,
                  size: 28,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: AppConstants.sectionSpacing),
            Text(
              l10n.profileGuestTitle,
              textAlign: TextAlign.center,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppConstants.itemSpacing),
            Text(
              l10n.profileGuestSubtitle,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppConstants.sectionSpacing * 1.25),
            context.themedElevatedButton(
              onPressed: onLogInTap,
              label: l10n.profileGuestCta,
            ),
          ],
        ),
      ),
    );
  }
}

/// Signed-in account summary card showing avatar (`photoUrl` with initials
/// fallback), display name, email, verification status chip, and linked auth
/// provider chips.
class ProfileUserCard extends StatelessWidget {
  /// Creates a [ProfileUserCard].
  const ProfileUserCard({
    required this.profile,
    required this.isVerified,
    required this.l10n,
    super.key,
  });

  /// Synced user profile entity (local SQLite cache / Cloud Firestore).
  final UserProfile profile;

  /// Whether the active user's email is verified.
  final bool isVerified;

  /// Localized strings bundle.
  final AppLocalizations l10n;

  static const double _avatarRadius = 28.0;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final String displayName = profile.effectiveDisplayName;
    final String initials = _resolveInitials(displayName, profile.email);
    final String? photoUrl = profile.photoUrl?.trim();
    final bool hasPhotoUrl = photoUrl != null && photoUrl.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.sectionSpacing * 1.25),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Render initials underneath so missing or offline network images
            // fall back smoothly without flashing broken-image placeholders.
            SizedBox(
              width: _avatarRadius * 2,
              height: _avatarRadius * 2,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  CircleAvatar(
                    radius: _avatarRadius,
                    backgroundColor: scheme.primaryContainer,
                    foregroundColor: scheme.onPrimaryContainer,
                    child: Text(
                      initials,
                      style: context.textTheme.titleMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (hasPhotoUrl)
                    ClipOval(
                      child: Image.network(
                        photoUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppConstants.sectionSpacing),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (displayName.isNotEmpty) ...<Widget>[
                    Text(
                      displayName,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  if (profile.email.isNotEmpty) ...<Widget>[
                    Text(
                      profile.email,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppConstants.itemSpacing * 1.25),
                  ],
                  Wrap(
                    spacing: AppConstants.itemSpacing,
                    runSpacing: AppConstants.itemSpacing * 0.75,
                    children: <Widget>[
                      _ProfileStatusChip(
                        icon: isVerified
                            ? Icons.verified_outlined
                            : Icons.mark_email_unread_outlined,
                        label: isVerified
                            ? l10n.profileEmailVerifiedChip
                            : l10n.profileEmailUnverifiedChip,
                        backgroundColor: isVerified
                            ? scheme.secondaryContainer
                            : scheme.surfaceContainerHighest,
                        foregroundColor: isVerified
                            ? scheme.onSecondaryContainer
                            : scheme.onSurfaceVariant,
                      ),
                      for (final AuthProviderType provider in profile.providers)
                        _ProfileProviderChip(
                          provider: provider,
                          l10n: l10n,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _resolveInitials(String name, String email) {
    final List<String> words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String w) => w.isNotEmpty)
        .toList(growable: false);
    if (words.length >= 2) {
      final int first = words[0].runes.first;
      final int second = words[1].runes.first;
      return '${String.fromCharCode(first)}${String.fromCharCode(second)}'
          .toUpperCase();
    }
    if (words.length == 1) {
      return String.fromCharCode(words[0].runes.first).toUpperCase();
    }
    final String fallback = email.trim();
    if (fallback.isNotEmpty) {
      return String.fromCharCode(fallback.runes.first).toUpperCase();
    }
    return '?';
  }
}

class _ProfileStatusChip extends StatelessWidget {
  const _ProfileStatusChip({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.itemSpacing * 1.25,
        vertical: AppConstants.itemSpacing * 0.6,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppConstants.chipRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: foregroundColor),
          const SizedBox(width: AppConstants.itemSpacing * 0.75),
          Flexible(
            child: Text(
              label,
              style: context.textTheme.labelMedium?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileProviderChip extends StatelessWidget {
  const _ProfileProviderChip({
    required this.provider,
    required this.l10n,
  });

  final AuthProviderType provider;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final bool isGoogle = provider == AuthProviderType.google;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.itemSpacing * 1.1,
        vertical: AppConstants.itemSpacing * 0.55,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppConstants.chipRadius),
        border: Border.all(
          color: scheme.outlineVariant,
          width: AppConstants.defaultBorderWidth,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (isGoogle)
            Image.asset(
              AppAssets.googleLogo,
              width: 14,
              height: 14,
              excludeFromSemantics: true,
            )
          else
            Icon(
              Icons.mail_outline,
              size: 14,
              color: scheme.onSurfaceVariant,
            ),
          const SizedBox(width: AppConstants.itemSpacing * 0.6),
          Text(
            isGoogle ? l10n.profileProviderGoogle : l10n.profileProviderEmail,
            style: context.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Inline reminder banner prompting unverified signed-in users to complete
/// verification before requesting bookings.
class ProfileVerifyBanner extends StatelessWidget {
  /// Creates a [ProfileVerifyBanner].
  const ProfileVerifyBanner({
    required this.l10n,
    required this.onVerifyTap,
    super.key,
  });

  /// Localized strings bundle.
  final AppLocalizations l10n;

  /// Navigates to `/verify-email?from=/profile`.
  final VoidCallback onVerifyTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.sectionSpacing,
        vertical: AppConstants.itemSpacing * 1.25,
      ),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(AppConstants.inputRadius),
        border: Border.all(
          color: scheme.outlineVariant,
          width: AppConstants.defaultBorderWidth,
        ),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.info_outline,
            size: 20,
            color: scheme.onSecondaryContainer,
          ),
          const SizedBox(width: AppConstants.itemSpacing * 1.25),
          Expanded(
            child: Text(
              l10n.profileVerifyBannerBody,
              style: context.textTheme.bodyMedium?.copyWith(
                color: scheme.onSecondaryContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: AppConstants.itemSpacing),
          context.themedTextButton(
            onPressed: onVerifyTap,
            label: l10n.profileVerifyAction,
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.itemSpacing * 1.25,
              vertical: AppConstants.itemSpacing / 2,
            ),
          ),
        ],
      ),
    );
  }
}
