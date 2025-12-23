import 'package:flutter/material.dart';

/// App color palette
class AppColors {
  AppColors._();

  // Solana Brand Colors
  static const Color solanaPurple = Color(0xFF9945FF); // Solana primary purple
  static const Color solanaBlue = Color(0xFF19FB9B); // Solana cyan/green
  static const Color solanaGreen = Color(0xFF14F195); // Solana bright green

  // Primary Colors (Phantom-inspired)
  static const Color primary = Color(0xFFAB9FF2); // Phantom purple
  static const Color primaryDark = Color(0xFF9945FF);
  static const Color primaryLight = Color(0xFFC7B9FF);

  // Secondary Colors
  static const Color secondary = Color(0xFF14F195); // Solana green
  static const Color secondaryDark = Color(0xFF00D9A5);
  static const Color secondaryLight = Color(0xFF19FB9B);

  // Accent Colors
  static const Color accent = Color(0xFFDC1FFF); // Bright purple accent
  static const Color accentDark = Color(0xFFAB00E5);
  static const Color accentLight = Color(0xFFE87BFF);

  // Neutral Colors (Light Mode)
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey50 = Color(0xFFFAFAFA);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey200 = Color(0xFFEEEEEE);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color grey400 = Color(0xFFBDBDBD);
  static const Color grey500 = Color(0xFF9E9E9E);
  static const Color grey600 = Color(0xFF757575);
  static const Color grey700 = Color(0xFF616161);
  static const Color grey800 = Color(0xFF424242);
  static const Color grey900 = Color(0xFF212121);

  // Dark Mode Colors (Binance-inspired)
  static const Color darkBackground = Color(
    0xFF181A20,
  ); // Charcoal background (like Binance)
  static const Color darkSurface = Color(0xFF2B3139); // Medium dark surface
  static const Color darkSurfaceLight = Color(0xFF373D47); // Lighter surface
  static const Color darkBorder = Color(0xFF2B3139); // Subtle border

  // Message Bubble Colors
  static const Color messageSent = Color(0xFF9945FF); // Solana purple
  static const Color messageReceived = Color(0xFFF5F5F5);
  static const Color messageSentDark = Color(0xFFAB9FF2);
  static const Color messageReceivedDark = Color(
    0xFF2B3139,
  ); // Updated to match surface

  // Status Colors
  static const Color success = Color(0xFF00D9A5);
  static const Color error = Color(0xFFFF6584);
  static const Color warning = Color(0xFFFFB800);
  static const Color info = Color(0xFF00B8FF);

  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textDisabled = Color(0xFFE0E0E0);

  // Text Colors (Dark Mode - Binance-inspired)
  static const Color textPrimaryDark = Color(
    0xFFEAECEF,
  ); // Soft white (like Binance)
  static const Color textSecondaryDark = Color(0xFFB7BDC6); // Light gray
  static const Color textHintDark = Color(0xFF848E9C); // Medium gray
  static const Color textDisabledDark = Color(0xFF5E6673); // Darker gray

  // Online/Offline Status
  static const Color online = Color(0xFF00D9A5);
  static const Color offline = Color(0xFF9E9E9E);
  static const Color away = Color(0xFFFFB800);

  // Special
  static const Color transparent = Colors.transparent;
  static const Color divider = Color(0xFFE0E0E0);
  static const Color dividerDark = Color(0xFF2B3139); // Match with darkBorder

  // Gradient Colors (Solana-inspired)
  static const LinearGradient solanaGradient = LinearGradient(
    colors: [solanaPurple, solanaBlue, solanaGreen],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryDark, primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondaryDark, secondary, secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accentDark, accent, accentLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Shadows (Phantom-inspired glow effects)
  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.2),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> buttonShadow = [
    BoxShadow(
      color: solanaPurple.withValues(alpha: 0.4),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> glowShadow = [
    BoxShadow(
      color: solanaPurple.withValues(alpha: 0.5),
      blurRadius: 30,
      spreadRadius: -5,
    ),
    BoxShadow(
      color: solanaGreen.withValues(alpha: 0.3),
      blurRadius: 40,
      spreadRadius: -10,
    ),
  ];
}
