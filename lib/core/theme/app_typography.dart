import 'package:flutter/material.dart';

/// App typography constants with responsive sizing
class AppTypography {
  AppTypography._();

  // Font Sizes (fixed values for better control)
  static double get fontSize10 => 12.0;
  static double get fontSize12 => 14.0;
  static double get fontSize14 => 16.0;
  static double get fontSize16 => 18.0;
  static double get fontSize18 => 20.0;
  static double get fontSize20 => 22.0;
  static double get fontSize24 => 26.0;
  static double get fontSize28 => 32.0;
  static double get fontSize32 => 36.0;
  static double get fontSize36 => 40.0;
  static double get fontSize48 => 54.0;

  // Font Weights
  static const FontWeight thin = FontWeight.w100;
  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  static const FontWeight extraBold = FontWeight.w800;
  static const FontWeight black = FontWeight.w900;

  // Line Heights
  static const double lineHeight1 = 1.0;
  static const double lineHeight1_2 = 1.2;
  static const double lineHeight1_5 = 1.5;
  static const double lineHeight2 = 2.0;

  // Text Styles (responsive getters)
  static TextStyle get h1 => TextStyle(
        fontFamily: 'Saira',
        fontSize: fontSize48,
        fontWeight: black,
        height: lineHeight1_2,
      );

  static TextStyle get h2 => TextStyle(
        fontFamily: 'Saira',
        fontSize: fontSize36,
        fontWeight: bold,
        height: lineHeight1_2,
      );

  static TextStyle get h3 => TextStyle(
        fontFamily: 'Saira',
        fontSize: fontSize28,
        fontWeight: bold,
        height: lineHeight1_2,
      );

  static TextStyle get h4 => TextStyle(
        fontFamily: 'Saira',
        fontSize: fontSize24,
        fontWeight: semiBold,
        height: lineHeight1_2,
      );

  static TextStyle get h5 => TextStyle(
        fontFamily: 'Saira',
        fontSize: fontSize20,
        fontWeight: semiBold,
        height: lineHeight1_2,
      );

  static TextStyle get h6 => TextStyle(
        fontFamily: 'Saira',
        fontSize: fontSize18,
        fontWeight: semiBold,
        height: lineHeight1_2,
      );

  static TextStyle get bodyLarge => TextStyle(
        fontFamily: 'Saira',
        fontSize: fontSize18,
        fontWeight: regular,
        height: lineHeight1_5,
      );

  static TextStyle get bodyMedium => TextStyle(
        fontFamily: 'Saira',
        fontSize: fontSize16,
        fontWeight: regular,
        height: lineHeight1_5,
      );

  static TextStyle get bodySmall => TextStyle(
        fontFamily: 'Saira',
        fontSize: fontSize14,
        fontWeight: regular,
        height: lineHeight1_5,
      );

  static TextStyle get caption => TextStyle(
        fontFamily: 'Saira',
        fontSize: fontSize12,
        fontWeight: regular,
        height: lineHeight1_5,
      );

  static TextStyle get overline => TextStyle(
        fontFamily: 'Saira',
        fontSize: fontSize10,
        fontWeight: medium,
        height: lineHeight1_5,
      );

  static TextStyle get button => TextStyle(
        fontFamily: 'Saira',
        fontSize: fontSize16,
        fontWeight: semiBold,
        height: lineHeight1,
      );
}
