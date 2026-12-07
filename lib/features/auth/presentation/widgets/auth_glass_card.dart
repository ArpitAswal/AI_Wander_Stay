import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/extensions/app_glass_theme.dart';

/// Frosted glassmorphism container styled from [AppGlassTheme] (`context.glassTheme`).
///
/// Wraps content in [ClipRRect] + [BackdropFilter] with a subtle specular
/// border gradient and zero M3 elevation tint.
class AuthGlassCard extends StatelessWidget {
  /// Creates an [AuthGlassCard] around [child].
  const AuthGlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(AppConstants.pagePadding),
    super.key,
  });

  /// Content displayed inside the frosted card.
  final Widget child;

  /// Inner padding around [child]; defaults to `AppConstants.pagePadding`.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final AppGlassTheme glass = context.glassTheme;
    final BorderRadius radius = BorderRadius.circular(AppConstants.cardRadius);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: glass.glassBorderGradient,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultBorderWidth),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: glass.blurSigma,
              sigmaY: glass.blurSigma,
            ),
            child: ColoredBox(
              color: glass.glassSurface,
              child: Padding(
                padding: padding,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ambient coastal-warm gradient backdrop behind frosted auth glass panels.
///
/// Uses layered theme-derived radial glows over `colorScheme.surface` so
/// frosted `AuthGlassCard` surfaces catch subtle gold and coastal-teal depth
/// in both Light and Dark themes without hardcoded hex values.
class AuthBackdrop extends StatelessWidget {
  /// Creates an [AuthBackdrop] behind [child].
  const AuthBackdrop({
    required this.child,
    super.key,
  });

  /// Foreground content rendered above the backdrop.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final bool isDark = context.isDark;

    return ColoredBox(
      color: scheme.surface,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          RepaintBoundary(
            child: Stack(
              fit: StackFit.expand,
              children: isDark
                  ? <Widget>[
                      _AmbientGlow(
                        alignment: const Alignment(-0.76, -0.76),
                        radius: 1.12,
                        color: scheme.primaryContainer.withValues(alpha: 0.90),
                      ),
                      _AmbientGlow(
                        alignment: const Alignment(0.76, 0.76),
                        radius: 1.15,
                        color: scheme.tertiaryContainer.withValues(alpha: 0.85),
                      ),
                    ]
                  : <Widget>[
                      _AmbientGlow(
                        alignment: const Alignment(-0.76, -0.80),
                        radius: 1.05,
                        color: scheme.primaryContainer.withValues(alpha: 0.55),
                      ),
                      _AmbientGlow(
                        alignment: const Alignment(0.76, -0.76),
                        radius: 1.10,
                        color:
                            scheme.secondaryContainer.withValues(alpha: 0.85),
                      ),
                      _AmbientGlow(
                        alignment: const Alignment(-0.72, 0.76),
                        radius: 1.10,
                        color: scheme.tertiaryContainer.withValues(alpha: 0.75),
                      ),
                    ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _AmbientGlow extends StatelessWidget {
  const _AmbientGlow({
    required this.alignment,
    required this.radius,
    required this.color,
  });

  final AlignmentGeometry alignment;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: alignment,
          radius: radius,
          colors: <Color>[color, color.withValues(alpha: 0.0)],
          stops: const <double>[0.0, 1.0],
        ),
      ),
    );
  }
}
