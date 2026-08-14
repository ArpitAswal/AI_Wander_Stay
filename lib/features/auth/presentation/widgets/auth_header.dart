import 'package:flutter/material.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/extensions/media_query_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/image_view_model.dart';
import '../../../../shared/widgets/image_view.dart';

/// A reusable header component for authentication screens.
///
/// Standardizes the logo display with dynamic border radius, padding,
/// shadows, and title/subtitle texts matching the Stitch designs.
class AuthHeader extends StatelessWidget {
  /// The title text to display (e.g., 'Welcome back' or 'Create Account')
  final String title;

  /// The subtitle text helper/description
  final String subtitle;

  /// The logo size dimension (defaults to 80px, matches Sign In design; Sign Up uses 64px)
  final double logoSize;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.logoSize = 80,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final borderRadius = logoSize * 0.25;

    return Column(
      children: [
        Container(
          width: logoSize,
          height: logoSize,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? AppColors.primaryContainerDark.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.05),
                blurRadius: 30,
              ),
            ],
          ),
          padding: EdgeInsets.all(logoSize * 0.1),
          child: ImageView(
            image: ImageViewData.asset(AppAssets.APP_LOGO),
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: context.theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.02,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: context.theme.textTheme.bodyMedium?.copyWith(
            color: isDark
                ? AppColors.mutedMetallic
                : context.theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
