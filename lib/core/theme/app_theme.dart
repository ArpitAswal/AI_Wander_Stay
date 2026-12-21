import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_glass_theme.dart';
import 'package:wanderstay/core/theme/app_colors.dart';
import 'package:wanderstay/core/theme/app_text_styles.dart';

/// Central Material 3 theme builder for WanderStay.
///
/// Combines:
/// - Opaque M3 palettes from `AppColors` (`lightColorScheme` / `darkColorScheme`)
/// - Color-agnostic M3 type scale from `AppTextStyles.textTheme`
/// - Glassmorphism tokens from `AppGlassTheme` (`ThemeExtension`)
/// - Scalar dimensions and opacities from `AppConstants`
///
/// Consumed by `WanderStayApp` (`lib/app.dart`) in `MaterialApp.theme` and
/// `MaterialApp.darkTheme`.
abstract final class AppTheme {
  // Global font family registered in pubspec.yaml (`assets/app_fonts/plus_jakarta_sans/`)
  // with NotoSansDevanagari fallback (`assets/app_fonts/noto_sans_devanagari/`) for Hindi.
  static const String _fontFamily = 'Jakarta';
  static const String _devanagariFontFamily = 'NotoSansDevanagari';

  /// Light [ThemeData] used when `ThemeMode.light` (or light system mode) is active.
  static ThemeData get light => _buildTheme(
        colorScheme: AppColors.lightColorScheme,
        glassTheme: AppGlassTheme.light,
      );

  /// Dark [ThemeData] used when `ThemeMode.dark` (or dark system mode) is active.
  static ThemeData get dark => _buildTheme(
        colorScheme: AppColors.darkColorScheme,
        glassTheme: AppGlassTheme.dark,
      );

  /// Returns a high-contrast [SystemUiOverlayStyle] aligned with [brightness]
  /// so status-bar and navigation-bar icons remain legible across both `AppBar`
  /// and `AppBar`-free screens on Android and iOS.
  static SystemUiOverlayStyle systemOverlayStyle(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: isDark
          ? AppColors.darkColorScheme.surface
          : AppColors.lightColorScheme.surface,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );
  }

  /// Builds a unified Material 3 [ThemeData] from the supplied [colorScheme]
  /// and [glassTheme] extension so Light and Dark component styling stay in sync.
  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required AppGlassTheme glassTheme,
  }) {
    final bool isDark = colorScheme.brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      fontFamily: _fontFamily,
      fontFamilyFallback: const <String>[_devanagariFontFamily],
      colorScheme: colorScheme,
      textTheme: AppTextStyles.textTheme,
      scaffoldBackgroundColor: colorScheme.surface,
      extensions: <ThemeExtension<dynamic>>[glassTheme],

      // Transparent AppBar with zero scroll tint so frosted headers or hero
      // photography can extend edge-to-edge cleanly behind the toolbar.
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        systemOverlayStyle: systemOverlayStyle(colorScheme.brightness),
        elevation: AppConstants.zeroElevation,
        scrolledUnderElevation: AppConstants.zeroElevation,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),

      // Default surface card styling; glassmorphic cards wrap content with
      // BackdropFilter and read colors from context.glassTheme instead.
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
        // Disable M3 elevation tint so translucent/light cards stay neutral.
        surfaceTintColor: Colors.transparent,
        elevation: AppConstants.zeroElevation,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),

      // Primary pill CTA ("Book now", "Confirm stay").
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          disabledBackgroundColor: colorScheme.onSurface
              .withValues(alpha: AppConstants.disabledContainerOpacity),
          disabledForegroundColor: colorScheme.onSurface
              .withValues(alpha: AppConstants.disabledContentOpacity),
          elevation: AppConstants.zeroElevation,
          minimumSize: const Size(0, AppConstants.buttonHeight),
          textStyle:
              AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w500),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.buttonHorizontalPadding,
            vertical: AppConstants.buttonVerticalPadding,
          ),
          shape: const StadiumBorder(),
        ),
      ),

      // M3 FilledButton aligned with primary pill CTAs.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(0, AppConstants.buttonHeight),
          textStyle: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w500,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.buttonHorizontalPadding,
            vertical: AppConstants.buttonVerticalPadding,
          ),
          shape: const StadiumBorder(),
        ),
      ),

      // Secondary outlined actions ("Compare", "Enquire", cooldown "Resend").
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          disabledForegroundColor: colorScheme.onSurface
              .withValues(alpha: AppConstants.disabledContentOpacity),
          backgroundColor: colorScheme.surfaceContainerLowest.withValues(
            alpha: isDark ? 0.50 : 0.70,
          ),
          textStyle: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w500,
          ),
          minimumSize: const Size(0, AppConstants.buttonHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.buttonHorizontalPadding,
            vertical: AppConstants.buttonVerticalPadding,
          ),
          shape: const StadiumBorder(),
        ).copyWith(
          side: WidgetStateProperty.resolveWith<BorderSide?>(
            (Set<WidgetState> states) {
              final Color borderColor = states.contains(WidgetState.disabled)
                  ? colorScheme.onSurface
                      .withValues(alpha: AppConstants.disabledContainerOpacity)
                  : colorScheme.primary;
              return BorderSide(color: borderColor);
            },
          ),
        ),
      ),

      // Standard M3 IconButtons: constant 24dp glyph inside 48dp touch target,
      // while ThemeData.visualDensity adapts pointer padding on desktop.
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          iconSize: AppConstants.defaultIconSize,
          minimumSize: const Size(
            AppConstants.minTapTargetSize,
            AppConstants.minTapTargetSize,
          ),
        ),
      ),

      // Low-emphasis inline actions ("Details", "See all").
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          minimumSize: const Size(0, AppConstants.textButtonHeight),
          textStyle: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w500,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.textButtonHorizontalPadding,
            vertical: AppConstants.textButtonVerticalPadding,
          ),
          shape: const StadiumBorder(),
        ),
      ),

      iconTheme: IconThemeData(
        color: colorScheme.primary,
        size: AppConstants.defaultIconSize,
      ),

      // Search fields, date pickers, and guest/checkout form inputs.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLowest,
        hintStyle: AppTextStyles.bodyMedium
            .copyWith(color: colorScheme.onSurfaceVariant),
        labelStyle: AppTextStyles.bodyMedium
            .copyWith(color: colorScheme.onSurfaceVariant),
        errorStyle: AppTextStyles.bodySmall.copyWith(color: colorScheme.error),
        floatingLabelStyle: AppTextStyles.bodySmall
            .copyWith(color: colorScheme.primary, fontWeight: FontWeight.w500),
        prefixIconColor: colorScheme.onSurfaceVariant,
        suffixIconColor: colorScheme.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.inputHorizontalPadding,
          vertical: AppConstants.inputVerticalPadding,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.inputRadius),
          borderSide: BorderSide(
            color: colorScheme.outline,
            width: AppConstants.defaultBorderWidth,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.inputRadius),
          borderSide: BorderSide(
            color: colorScheme.outline,
            width: AppConstants.defaultBorderWidth,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.inputRadius),
          borderSide: BorderSide(
            color: colorScheme.primary,
            width: AppConstants.focusedBorderWidth,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.inputRadius),
          borderSide: BorderSide(
            color: colorScheme.error,
            width: AppConstants.defaultBorderWidth,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.inputRadius),
          borderSide: BorderSide(
            color: colorScheme.error,
            width: AppConstants.focusedBorderWidth,
          ),
        ),
      ),

      // Bottom navigation bar styled transparent so AppShell can host it inside
      // a frosted floating glass capsule with context.glassTheme.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: AppConstants.zeroElevation,
        indicatorColor: colorScheme.secondaryContainer,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final bool selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? colorScheme.onSecondaryContainer
                : colorScheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final bool selected = states.contains(WidgetState.selected);
          return AppTextStyles.labelMedium.copyWith(
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color:
                selected ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
          );
        }),
      ),

      // Floating inverse snackbars (e.g., "Added to saved stays" + UNDO).
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: AppTextStyles.bodyMedium
            .copyWith(color: colorScheme.onInverseSurface),
        actionTextColor: colorScheme.inversePrimary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.snackBarRadius),
        ),
      ),

      // Modal filter/booking bottom sheets with M3 scrim backdrop protection.
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor:
            isDark ? colorScheme.surfaceContainerHigh : colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor:
            colorScheme.scrim.withValues(alpha: AppConstants.modalScrimOpacity),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppConstants.bottomSheetRadius),
          ),
        ),
      ),

      // Filter and amenity chips ("Beachfront", "Pool", "Sea view").
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: colorScheme.secondaryContainer,
        labelStyle: AppTextStyles.labelMedium
            .copyWith(color: colorScheme.onSurfaceVariant),
        secondaryLabelStyle: AppTextStyles.labelMedium
            .copyWith(color: colorScheme.onSecondaryContainer),
        side: BorderSide(color: colorScheme.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.chipRadius),
        ),
      ),

      // Hairline horizontal/vertical dividers between list sections.
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: AppConstants.dividerThickness,
        space: AppConstants.dividerSpace,
      ),

      // Default Material 3 confirmation & alert dialogs.
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        elevation: AppConstants.zeroElevation,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        ),
        titleTextStyle:
            AppTextStyles.titleLarge.copyWith(color: colorScheme.onSurface),
        contentTextStyle: AppTextStyles.bodyMedium
            .copyWith(color: colorScheme.onSurfaceVariant),
      ),
    );
  }
}
