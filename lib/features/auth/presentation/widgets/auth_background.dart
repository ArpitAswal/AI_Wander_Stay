import 'dart:ui';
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
    
    // Light mode mesh approximation via LinearGradient
    final lightGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFFFFDF0), // mesh-start
        Color(0xFFFFF9D4), // mesh-mid
        Color(0xFFFFFFFF), // mesh-end
      ],
      stops: [0.0, 0.5, 1.0],
    );

    // Dark mode deep obsidian and midnight blue gradient
    final darkGradient = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        AppColors.midnightBlue,
        AppColors.charcoalBlack,
      ],
    );

    return Scaffold(
      body: Stack(
        children: [
          // ── Background Gradient ──
          Container(
            decoration: BoxDecoration(
              gradient: isDark ? darkGradient : lightGradient,
            ),
          ),

          // ── Dark Mode Ambient Glows ──
          if (isDark) ...[
            // Ambient Top-Left Yellow/Gold Glow
            Positioned(
              top: context.screenHeight * 0.1,
              left: -context.screenWidth * 0.2,
              child: Container(
                width: context.screenWidth * 0.8,
                height: context.screenWidth * 0.8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryContainerDark.withValues(alpha: 0.03),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
                  child: const SizedBox.shrink(),
                ),
              ),
            ),
            // Ambient Bottom-Right Blue/Cyan Glow
            Positioned(
              bottom: context.screenHeight * 0.1,
              right: -context.screenWidth * 0.2,
              child: Container(
                width: context.screenWidth * 0.8,
                height: context.screenWidth * 0.8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondaryDark.withValues(alpha: 0.02),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
                  child: const SizedBox.shrink(),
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
                        vertical: 24,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Optional back navigation header
                          if (onBack != null)
                            Align(
                              alignment: Alignment.topLeft,
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: IconButton(
                                  onPressed: onBack,
                                  icon: const Icon(Icons.arrow_back),
                                  style: IconButton.styleFrom(
                                    backgroundColor: isDark 
                                        ? AppColors.glassBgDark 
                                        : AppColors.glassBgLight,
                                    side: BorderSide(
                                      color: isDark 
                                          ? AppColors.glassBorderDark 
                                          : AppColors.glassBorderLight,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                          // Header (Logo and Titles)
                          if (header != null) ...[
                            header!,
                            const SizedBox(height: 32),
                          ],

                          // Reusable Premium Glassmorphic Card
                          Center(
                            child: Container(
                              constraints: const BoxConstraints(maxWidth: 440),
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
                                    color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
                                    blurRadius: 32,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: isDark ? 20.0 : 15.0,
                                    sigmaY: isDark ? 20.0 : 15.0,
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(
                                      context.responsive(mobile: 20.0, tablet: 32.0),
                                    ),
                                    child: child,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Footer (Sign Up / Sign In Links)
                          if (footer != null) ...[
                            const SizedBox(height: 32),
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
