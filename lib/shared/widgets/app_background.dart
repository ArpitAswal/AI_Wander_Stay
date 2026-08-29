import 'package:flutter/material.dart';

import '../../core/extensions/media_query_extension.dart';
import '../../core/theme/app_colors.dart';

/// A reusable premium background widget that mirrors the aesthetic of AuthScreens.
///
/// Features:
/// - Light mode uses the signature WanderStay warm golden-white mesh gradient.
/// - Dark mode uses the midnight-blue/charcoal gradient with subtle ambient glowing circles.
class AppBackground extends StatelessWidget {
  /// The child widget placed on top of the ambient background.
  final Widget child;

  /// Whether to render the ambient blur glowing circles in dark mode.
  final bool showAmbientGlows;

  const AppBackground({
    super.key,
    required this.child,
    this.showAmbientGlows = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Stack(
      children: [
        // ── Base Gradient Background ──
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: isDark
                  ? AppColors.darkGradient
                  : AppColors.lightGradient,
            ),
          ),
        ),

        // ── Dark Mode Ambient Glows ──
        if (isDark && showAmbientGlows) ...[
          // Ambient Top-Left Gold Glow
          Positioned(
            top: -150,
            left: -150,
            child: Container(
              width: context.screenWidth * 0.7,
              height: context.screenWidth * 0.7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryContainerDark.withValues(
                      alpha: 0.12,
                    ),
                    blurRadius: 150,
                    spreadRadius: 80,
                  ),
                ],
              ),
            ),
          ),

          // Ambient Bottom-Right Blue Glow
          Positioned(
            bottom: -150,
            right: -150,
            child: Container(
              width: context.screenWidth * 0.7,
              height: context.screenWidth * 0.7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondaryDark.withValues(alpha: 0.08),
                    blurRadius: 150,
                    spreadRadius: 80,
                  ),
                ],
              ),
            ),
          ),
        ],

        // ── Screen Content ──
        child,
      ],
    );
  }
}
