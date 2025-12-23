import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sotalk/core/theme/app_colors.dart';
import 'package:sotalk/core/theme/app_typography.dart';

// Export all theme modules
export 'app_colors.dart';
export 'app_typography.dart';
export 'app_spacing.dart';
export 'app_constants.dart';

/// App theme configuration - Dark mode only
class AppTheme {
  AppTheme._();

  // ==================== DARK THEME ====================
  /// Main app theme - Dark mode only
  static ThemeData get theme => darkTheme;

  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,

    // Color Scheme
    colorScheme: ColorScheme.dark(
      primary: AppColors.solanaPurple,
      primaryContainer: AppColors.primaryDark,
      onPrimary: AppColors.white,
      secondary: AppColors.solanaGreen,
      secondaryContainer: AppColors.secondaryDark,
      onSecondary: AppColors.white,
      tertiary: AppColors.accent,
      tertiaryContainer: AppColors.accentDark,
      onTertiary: AppColors.white,
      error: AppColors.error,
      errorContainer: AppColors.error.withValues(alpha: 0.2),
      onError: AppColors.white,
      surface: AppColors.darkSurface,
      onSurface: AppColors.textPrimaryDark,
      surfaceContainerHighest: AppColors.darkSurfaceLight,
      onSurfaceVariant: AppColors.textSecondaryDark,
      outline: AppColors.darkBorder,
      outlineVariant: AppColors.dividerDark,
      shadow: AppColors.black.withValues(alpha: 0.3),
    ),

    // Scaffold
    scaffoldBackgroundColor: AppColors.darkBackground,

    // AppBar Theme
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.darkBackground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize20,
        fontWeight: AppTypography.bold,
        color: AppColors.textPrimaryDark,
      ),
      iconTheme: IconThemeData(color: AppColors.textPrimaryDark, size: 24),
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),

    // Text Theme
    textTheme: _buildTextTheme(),

    // Button Themes
    elevatedButtonTheme: _buildElevatedButtonTheme(),
    outlinedButtonTheme: _buildOutlinedButtonTheme(),
    textButtonTheme: _buildTextButtonTheme(),

    // Input Decoration Theme
    inputDecorationTheme: _buildInputDecorationTheme(),

    // Card Theme
    cardTheme: CardThemeData(
      color: AppColors.darkSurface.withValues(alpha: 0.3),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.darkBorder, width: 1),
      ),
      margin: const EdgeInsets.all(0),
    ),

    // Dialog Theme
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.darkSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titleTextStyle: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize20,
        fontWeight: AppTypography.bold,
        color: AppColors.textPrimaryDark,
      ),
    ),

    // Divider Theme
    dividerTheme: DividerThemeData(
      color: AppColors.dividerDark,
      thickness: 1,
      space: 1,
    ),

    // Switch Theme
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.solanaPurple;
        }
        return AppColors.grey600;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.solanaPurple.withValues(alpha: 0.5);
        }
        return AppColors.darkBorder;
      }),
    ),

    // Icon Theme
    iconTheme: IconThemeData(color: AppColors.textPrimaryDark, size: 24),

    // FloatingActionButton Theme
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.solanaPurple,
      foregroundColor: AppColors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );

  // ==================== TEXT THEME ====================
  static TextTheme _buildTextTheme() {
    const textColor = AppColors.textPrimaryDark;
    const textSecondary = AppColors.textSecondaryDark;

    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize48,
        fontWeight: AppTypography.black,
        color: textColor,
        height: 1.2,
      ),
      displayMedium: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize36,
        fontWeight: AppTypography.bold,
        color: textColor,
        height: 1.2,
      ),
      displaySmall: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize32,
        fontWeight: AppTypography.bold,
        color: textColor,
        height: 1.2,
      ),
      headlineLarge: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize28,
        fontWeight: AppTypography.bold,
        color: textColor,
        height: 1.2,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize24,
        fontWeight: AppTypography.semiBold,
        color: textColor,
        height: 1.2,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize20,
        fontWeight: AppTypography.semiBold,
        color: textColor,
        height: 1.2,
      ),
      titleLarge: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize18,
        fontWeight: AppTypography.semiBold,
        color: textColor,
        height: 1.2,
      ),
      titleMedium: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize16,
        fontWeight: AppTypography.medium,
        color: textColor,
        height: 1.5,
      ),
      titleSmall: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize14,
        fontWeight: AppTypography.medium,
        color: textColor,
        height: 1.5,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize18,
        fontWeight: AppTypography.regular,
        color: textColor,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize16,
        fontWeight: AppTypography.regular,
        color: textColor,
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize14,
        fontWeight: AppTypography.regular,
        color: textSecondary,
        height: 1.5,
      ),
      labelLarge: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize16,
        fontWeight: AppTypography.semiBold,
        color: textColor,
        height: 1,
      ),
      labelMedium: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize14,
        fontWeight: AppTypography.medium,
        color: textColor,
        height: 1,
      ),
      labelSmall: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize12,
        fontWeight: AppTypography.medium,
        color: textSecondary,
        height: 1,
      ),
    );
  }

  // ==================== BUTTON THEMES ====================
  static ElevatedButtonThemeData _buildElevatedButtonTheme() {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.solanaPurple,
        foregroundColor: AppColors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: TextStyle(
          fontFamily: 'SF Pro Display',
          fontSize: AppTypography.fontSize16,
          fontWeight: AppTypography.semiBold,
        ),
      ),
    );
  }

  static OutlinedButtonThemeData _buildOutlinedButtonTheme() {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.solanaPurple,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: const BorderSide(color: AppColors.solanaPurple, width: 1.5),
        textStyle: TextStyle(
          fontFamily: 'SF Pro Display',
          fontSize: AppTypography.fontSize16,
          fontWeight: AppTypography.semiBold,
        ),
      ),
    );
  }

  static TextButtonThemeData _buildTextButtonTheme() {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.solanaPurple,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: TextStyle(
          fontFamily: 'SF Pro Display',
          fontSize: AppTypography.fontSize16,
          fontWeight: AppTypography.semiBold,
        ),
      ),
    );
  }

  // ==================== INPUT THEME ====================
  static InputDecorationTheme _buildInputDecorationTheme() {
    return InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.darkBorder, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.darkBorder, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.solanaPurple, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      hintStyle: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize14,
        fontWeight: AppTypography.regular,
        color: AppColors.textHintDark,
      ),
      labelStyle: TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: AppTypography.fontSize14,
        fontWeight: AppTypography.medium,
        color: AppColors.textPrimaryDark,
      ),
    );
  }
}
