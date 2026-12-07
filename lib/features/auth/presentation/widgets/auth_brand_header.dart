import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_assets.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/theme/app_colors.dart';

/// Brand emblem, wordmark, and tagline lockup used on the authentication gate.
///
/// Adapts across compact short viewports ([isCompactShort]), mobile portrait,
/// tablet portrait ([isTabletPortrait]), and tablet landscape ([isWideLandscape]).
class AuthBrandHeader extends StatelessWidget {
  /// Creates an [AuthBrandHeader].
  const AuthBrandHeader({
    required this.l10n,
    this.isWideLandscape = false,
    this.isTabletPortrait = false,
    this.isCompactShort = false,
    super.key,
  });

  /// Localized strings bundle.
  final AppLocalizations l10n;

  /// `true` when rendered inside the left pane of tablet/desktop landscape.
  final bool isWideLandscape;

  /// `true` when rendered on tablet portrait above the auth card.
  final bool isTabletPortrait;

  /// `true` when rendered on short landscape viewports (`height <= 550dp`).
  final bool isCompactShort;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;

    if (isCompactShort) {
      return Row(
        children: <Widget>[
          const _AuthLogoBadge(size: 48.0),
          const SizedBox(width: AppConstants.sectionSpacing),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  l10n.appTitle,
                  style: context.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                Text(
                  l10n.authBrandTagline,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final bool isTabletStyle = isWideLandscape || isTabletPortrait;
    final double logoSize = isTabletStyle
        ? 80.0
        : (context.screenSize.shortestSide * 0.16).clamp(48.0, 72.0);

    return Column(
      crossAxisAlignment: isWideLandscape
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _AuthLogoBadge(size: logoSize),
        SizedBox(
          height: isTabletStyle
              ? AppConstants.sectionSpacing
              : AppConstants.itemSpacing,
        ),
        Text(
          l10n.appTitle,
          textAlign: isWideLandscape ? TextAlign.start : TextAlign.center,
          style: (isTabletStyle
                  ? context.textTheme.displaySmall
                  : context.textTheme.headlineMedium)
              ?.copyWith(
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: AppConstants.itemSpacing / 2),
        Text(
          l10n.authBrandTagline,
          textAlign: isWideLandscape ? TextAlign.start : TextAlign.center,
          style: (isTabletStyle
                  ? context.textTheme.titleLarge
                  : context.textTheme.titleMedium)
              ?.copyWith(
            color: scheme.onSurface,
          ),
        ),
        if (isWideLandscape) ...<Widget>[
          const SizedBox(height: AppConstants.itemSpacing),
          Text(
            l10n.signUpHeroBody,
            style: context.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppConstants.pagePadding),
          AuthHighlightStrip(
            l10n: l10n,
            alignment: WrapAlignment.start,
          ),
        ],
      ],
    );
  }
}

/// Trust highlight strip displayed in the tablet landscape brand pane and
/// beneath the card on tablet portrait.
class AuthHighlightStrip extends StatelessWidget {
  /// Creates an [AuthHighlightStrip].
  const AuthHighlightStrip({
    required this.l10n,
    required this.alignment,
    super.key,
  });

  /// Localized strings bundle.
  final AppLocalizations l10n;

  /// Horizontal wrap alignment (`start` for split pane, `center` for portrait).
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: alignment,
      spacing: AppConstants.itemSpacing,
      runSpacing: AppConstants.itemSpacing,
      children: <Widget>[
        _AuthHighlightPill(
          icon: Icons.verified_outlined,
          label: l10n.authHighlightCurated,
        ),
        _AuthHighlightPill(
          icon: Icons.sell_outlined,
          label: l10n.authHighlightPricing,
        ),
        _AuthHighlightPill(
          icon: Icons.support_agent_outlined,
          label: l10n.authHighlightSupport,
        ),
      ],
    );
  }
}

class _AuthLogoBadge extends StatelessWidget {
  const _AuthLogoBadge({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        // Blends seamlessly with the white-backed PNG icon in Light and Dark.
        color: AppColors.lightColorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius - 2),
        border: Border.all(
          color: scheme.primaryContainer.withValues(alpha: 0.65),
          width: AppConstants.defaultBorderWidth,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color:
                scheme.shadow.withValues(alpha: context.isDark ? 0.35 : 0.10),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppConstants.cardRadius - 3),
        child: SizedBox(
          width: size,
          height: size,
          child: Padding(
            padding: EdgeInsets.all(size * 0.10),
            child: Image.asset(
              AppAssets.appLogo,
              fit: BoxFit.contain,
              semanticLabel: AppLocalization.of(context).appTitle,
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthHighlightPill extends StatelessWidget {
  const _AuthHighlightPill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest.withValues(
          alpha: context.isDark ? 0.35 : 0.72,
        ),
        borderRadius: BorderRadius.circular(AppConstants.chipRadius),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.7),
          width: AppConstants.defaultBorderWidth,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.itemSpacing * 1.5,
          vertical: AppConstants.itemSpacing * 0.75,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 16, color: scheme.primary),
            const SizedBox(width: AppConstants.itemSpacing * 0.75),
            Text(
              label,
              style: context.textTheme.labelMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
