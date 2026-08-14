import 'package:flutter/material.dart';

import '../../../../core/extensions/media_query_extension.dart';
import '../../../../core/theme/app_colors.dart';

/// A reusable premium background widget for authentication screens.
///
/// Implements responsive gradients and glassmorphism styling based on the active theme:
/// - Light mode uses a warm, golden-white mesh gradient.
/// - Dark mode uses a midnight-blue and charcoal-black gradient with subtle ambient gold dust glow circles.
class AuthBackground extends StatelessWidget {
  /// The main scrollable form child to place inside the glassmorphic card.
  final Widget child;

  /// Optional header widget (e.g., logo and title) displayed above the card.
  final Widget? header;

  /// Optional footer widget displayed below the card.
  final Widget? footer;

  /// Optional back button action
  final VoidCallback? onBack;

  const AuthBackground({
    super.key,
    required this.child,
    this.header,
    this.footer,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Scaffold(
      body: Stack(
        children: [
          // ── Background Gradient ──
          Container(
            decoration: BoxDecoration(
              gradient: isDark
                  ? AppColors.darkGradient
                  : AppColors.lightGradient,
            ),
          ),

          // ── Dark Mode Ambient Glows ──
          if (isDark) ...[
            // Ambient Top-Left Yellow/Gold Glow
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
            // Ambient Bottom-Right Blue/Cyan Glow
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

          // ── Content Layout ──
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.horizontalPadding,
                        vertical: context.verticalSpacing,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Header (Logo and Titles)
                          if (header != null) ...[
                            header!,
                            const SizedBox(height: 32),
                          ],

                          // Reusable Premium Glassmorphic Card
                          Container(
                            constraints: BoxConstraints(
                              maxWidth: context.screenWidth * 0.9,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.glassBgDark
                                  : AppColors.glassBgLight,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.glassBorderDark
                                    : AppColors.glassBorderLight,
                                width: 1.0,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(
                                    alpha: isDark ? 0.25 : 0.08,
                                  ),
                                  blurRadius: 32,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Padding(
                                padding: EdgeInsets.all(
                                  context.responsive(
                                    mobile: 20.0,
                                    tablet: 32.0,
                                  ),
                                ),
                                child: child,
                              ),
                            ),
                          ),

                          // Footer (Sign Up / Sign In Links)
                          if (footer != null) ...[
                            SizedBox(height: context.verticalSpacing),
                            footer!,
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
