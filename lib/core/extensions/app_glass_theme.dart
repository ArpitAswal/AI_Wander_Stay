import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/theme/app_colors.dart';

/// Custom [ThemeExtension] providing translucent glassmorphism tokens for
/// WanderStay.
///
/// Material 3's [ColorScheme] only represents opaque semantic colors, so
/// frosted surfaces, specular borders, blur strength, and photo-protection
/// scrims live here and are attached to [ThemeData.extensions] in `AppTheme`.
///
/// Access inside widgets via `context.glassTheme`.
@immutable
class AppGlassTheme extends ThemeExtension<AppGlassTheme> {
  /// Creates a glassmorphism token set for a given theme brightness.
  const AppGlassTheme({
    required this.glassSurface,
    required this.glassElevatedSurface,
    required this.glassBorderGradient,
    required this.blurSigma,
    required this.photoScrim,
    required this.onPhoto,
  });

  /// Translucent fill used on standard frosted property cards and panels
  /// backed by `BackdropFilter`.
  ///
  /// Uses `AppConstants.glassLightSurfaceOpacity` (`0.86`) and
  /// `AppConstants.glassDarkSurfaceOpacity` (`0.78`) so supporting text clears
  /// WCAG 4.5:1 even over bright or dark photography.
  final Color glassSurface;

  /// Higher-opacity frosted fill used on floating navigation bars, price
  /// badges, and top-level glass overlays that sit above scrolling content.
  final Color glassElevatedSurface;

  /// Diagonal 1px specular border gradient separating glass panels from both
  /// vibrant imagery and flat page backgrounds.
  final LinearGradient glassBorderGradient;

  /// Gaussian blur radius (`sigmaX` / `sigmaY`) passed to `ImageFilter.blur`
  /// behind frosted cards and navigation shells.
  final double blurSigma;

  /// Bottom-to-top dark gradient applied over property hero photos so white
  /// titles and subtitles ([onPhoto]) remain legible across bright scenes.
  final LinearGradient photoScrim;

  /// Foreground text/icon color rendered directly on top of [photoScrim].
  final Color onPhoto;

  /// Light-mode glass tokens derived from [AppColors.lightColorScheme] and
  /// [AppConstants], tuned for neutral-alabaster surfaces and bright imagery.
  static final AppGlassTheme light = AppGlassTheme(
    glassSurface: AppColors.lightColorScheme.surfaceContainerLowest
        .withValues(alpha: AppConstants.glassLightSurfaceOpacity),
    glassElevatedSurface: AppColors.lightColorScheme.surfaceContainerLowest
        .withValues(alpha: AppConstants.glassLightElevatedOpacity),
    // Blends white highlight to outlineVariant so edges stay visible on #F8FAFC.
    glassBorderGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        AppColors.lightColorScheme.surfaceContainerLowest
            .withValues(alpha: AppConstants.glassLightBorderStartOpacity),
        AppColors.lightColorScheme.outlineVariant
            .withValues(alpha: AppConstants.glassLightBorderEndOpacity),
      ],
    ),
    blurSigma: AppConstants.glassBlurSigma,
    photoScrim: LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [
        AppColors.lightColorScheme.scrim
            .withValues(alpha: AppConstants.photoScrimOpacity),
        AppColors.lightColorScheme.scrim
            .withValues(alpha: AppConstants.transparentOpacity),
      ],
    ),
    onPhoto: AppColors.lightColorScheme.onPrimary,
  );

  /// Dark-mode glass tokens derived from [AppColors.darkColorScheme] and
  /// [AppConstants], built on deep slate surfaces with crisp white specular edges.
  static final AppGlassTheme dark = AppGlassTheme(
    glassSurface: AppColors.darkColorScheme.surfaceContainerLow
        .withValues(alpha: AppConstants.glassDarkSurfaceOpacity),
    glassElevatedSurface: AppColors.darkColorScheme.surfaceContainerHighest
        .withValues(alpha: AppConstants.glassDarkElevatedOpacity),
    glassBorderGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        AppColors.lightColorScheme.surfaceContainerLowest
            .withValues(alpha: AppConstants.glassDarkBorderStartOpacity),
        AppColors.lightColorScheme.surfaceContainerLowest
            .withValues(alpha: AppConstants.glassDarkBorderEndOpacity),
      ],
    ),
    blurSigma: AppConstants.glassBlurSigma,
    photoScrim: LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [
        AppColors.darkColorScheme.scrim
            .withValues(alpha: AppConstants.photoScrimOpacity),
        AppColors.darkColorScheme.scrim
            .withValues(alpha: AppConstants.transparentOpacity),
      ],
    ),
    onPhoto: AppColors.lightColorScheme.onPrimary,
  );

  @override
  AppGlassTheme copyWith({
    Color? glassSurface,
    Color? glassElevatedSurface,
    LinearGradient? glassBorderGradient,
    double? blurSigma,
    LinearGradient? photoScrim,
    Color? onPhoto,
  }) {
    return AppGlassTheme(
      glassSurface: glassSurface ?? this.glassSurface,
      glassElevatedSurface: glassElevatedSurface ?? this.glassElevatedSurface,
      glassBorderGradient: glassBorderGradient ?? this.glassBorderGradient,
      blurSigma: blurSigma ?? this.blurSigma,
      photoScrim: photoScrim ?? this.photoScrim,
      onPhoto: onPhoto ?? this.onPhoto,
    );
  }

  /// Smoothly interpolates glass tokens when switching between Light and Dark
  /// themes via `AnimatedTheme` / `MaterialApp`.
  @override
  AppGlassTheme lerp(covariant AppGlassTheme? other, double t) {
    if (other is! AppGlassTheme) return this;
    return AppGlassTheme(
      glassSurface: Color.lerp(glassSurface, other.glassSurface, t)!,
      glassElevatedSurface:
          Color.lerp(glassElevatedSurface, other.glassElevatedSurface, t)!,
      glassBorderGradient: LinearGradient.lerp(
        glassBorderGradient,
        other.glassBorderGradient,
        t,
      )!,
      blurSigma: lerpDouble(blurSigma, other.blurSigma, t)!,
      photoScrim: LinearGradient.lerp(photoScrim, other.photoScrim, t)!,
      onPhoto: Color.lerp(onPhoto, other.onPhoto, t)!,
    );
  }
}

/// Convenience getter on [BuildContext] for reading [AppGlassTheme] tokens
/// without repeating `Theme.of(context).extension<AppGlassTheme>()!`.
extension AppGlassThemeContext on BuildContext {
  /// Returns the active [AppGlassTheme] from the nearest [Theme] ancestor.
  AppGlassTheme get glassTheme => Theme.of(this).extension<AppGlassTheme>()!;
}
