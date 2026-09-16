import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:wander_stay/core/extensions/inbuilt_widget_extension.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';

import '../../core/constants/app_dimens.dart';
import '../../core/theme/app_colors.dart';

/// A reusable, responsive, and animated empty state widget inspired by the Google Stitch design system.
///
/// Adheres strictly to the architectural standards defined in `.ai/agents.md`:
/// - Responsive dimension calculations using [context.screenWidth] and [context.screenHeight].
/// - Lifecycle-bound AnimationController management with safe disposal in [dispose].
/// - Reuses predefined themed buttons via [context.themedElevatedButton] and [context.themedOutlinedButton].
class EmptyStateView extends StatefulWidget {
  /// The title displayed in bold headline typography.
  final String title;

  /// Explanatory subtitle describing why no items are available.
  final String? subtitle;

  /// Optional icon or custom widget displayed inside the central floating glassmorphic badge.
  final Widget? iconChild;

  /// Optional primary button label (e.g. "Reset Filters", "Search Again").
  final String? primaryButtonLabel;

  /// Optional icon for the primary button.
  final IconData? primaryButtonIcon;

  /// Callback executed when the primary button is tapped.
  final VoidCallback? onPrimaryAction;

  /// Optional secondary button label (e.g. "Explore Destinations").
  final String? secondaryButtonLabel;

  /// Optional icon for the secondary button.
  final IconData? secondaryButtonIcon;

  /// Callback executed when the secondary button is tapped.
  final VoidCallback? onSecondaryAction;

  const EmptyStateView({
    super.key,
    required this.title,
    this.subtitle,
    this.iconChild,
    this.primaryButtonLabel,
    this.primaryButtonIcon,
    this.onPrimaryAction,
    this.secondaryButtonLabel,
    this.secondaryButtonIcon,
    this.onSecondaryAction,
  });

  @override
  State<EmptyStateView> createState() => _EmptyStateViewState();
}

class _EmptyStateViewState extends State<EmptyStateView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;
  late final Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    // Smooth, snappier floating micro-animation cycle
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -12.0, end: 12.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = context.isDark;

    // Responsive dimensions based on MediaQuery extensions
    final screenWidth = context.screenWidth;
    final screenHeight = context.screenHeight;
    final isTablet = context.isTablet;

    final badgeSize = isTablet ? screenWidth * 0.16 : screenWidth * 0.25;
    final buttonWidth = isTablet ? screenWidth * 0.40 : screenWidth * 0.65;
    final maxSubtitleWidth = isTablet ? screenWidth * 0.60 : screenWidth * 0.82;

    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.06,
          vertical: screenHeight * 0.03,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Floating Glassmorphic Icon Badge with Ambient Glow ──
            if (widget.iconChild != null) ...[
              AnimatedBuilder(
                animation: _floatAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _floatAnimation.value),
                    child: child,
                  );
                },
                child: Container(
                  width: badgeSize,
                  height: badgeSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? AppColors.primaryContainerDark.withValues(
                                alpha: 0.22,
                              )
                            : AppColors.primaryContainerLight.withValues(
                                alpha: 0.35,
                              ),
                        blurRadius: isTablet ? 44 : 32,
                        spreadRadius: isTablet ? 8 : 5,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(badgeSize / 2),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: colorScheme.surface.withValues(
                            alpha: isDark ? 0.45 : 0.72,
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colorScheme.surface.withValues(
                              alpha: isDark ? 0.3 : 0.8,
                            ),
                            width: 1.5,
                          ),
                        ),
                        padding: EdgeInsets.all(AppDimens.spacingSmall),
                        child: Center(child: widget.iconChild!),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
            ],

            // ── Headline Title ──
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: colorScheme.onSurface,
                letterSpacing: -0.2,
              ),
            ),

            // ── Contextual Subtitle ──
            if (widget.subtitle != null) ...[
              const SizedBox(height: AppDimens.spacingSmall),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxSubtitleWidth),
                child: Text(
                  widget.subtitle!,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ),
            ],

            // ── Action Buttons (Themed) ──
            if (widget.primaryButtonLabel != null) ...[
              SizedBox(height: screenHeight * 0.035),
              context.themedElevatedButton(
                label: widget.primaryButtonLabel!,
                onPressed: widget.onPrimaryAction,
                icon: widget.primaryButtonIcon ?? Icons.refresh_rounded,
                width: buttonWidth,
                foreground: colorScheme.onSecondary,
              ),
            ],

            if (widget.secondaryButtonLabel != null) ...[
              const SizedBox(height: AppDimens.spacingHeader),
              context.themedElevatedButton(
                label: widget.secondaryButtonLabel!,
                onPressed: widget.onSecondaryAction,
                icon: widget.secondaryButtonIcon,
                width: buttonWidth,
                background: Colors.white,
                foreground: context.colorScheme.primary,
                shapeBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                  side: BorderSide(color: context.colorScheme.primary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
