import 'package:flutter/material.dart';

/// App animation and other constants
class AppConstants {
  AppConstants._();

  // Animation Durations
  static const Duration durationInstant = Duration(milliseconds: 100);
  static const Duration durationFast = Duration(milliseconds: 200);
  static const Duration durationNormal = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 500);
  static const Duration durationVerySlow = Duration(milliseconds: 800);

  // Animation Curves
  static const Curve curveEaseIn = Curves.easeIn;
  static const Curve curveEaseOut = Curves.easeOut;
  static const Curve curveEaseInOut = Curves.easeInOut;
  static const Curve curveLinear = Curves.linear;
  static const Curve curveBounce = Curves.bounceOut;
  static const Curve curveElastic = Curves.elasticOut;

  // Elevation / Depth
  static const double elevationNone = 0.0;
  static const double elevationXS = 2.0;
  static const double elevationSM = 4.0;
  static const double elevationMD = 8.0;
  static const double elevationLG = 12.0;
  static const double elevationXL = 16.0;

  // Border Width
  static const double borderWidthThin = 1.0;
  static const double borderWidthMedium = 2.0;
  static const double borderWidthThick = 3.0;

  // Opacity
  static const double opacityDisabled = 0.5;
  static const double opacitySubtle = 0.6;
  static const double opacityMedium = 0.8;
  static const double opacityFull = 1.0;

  // App Bar Height
  static const double appBarHeight = 56.0;
  static const double appBarHeightLarge = 120.0;

  // Bottom Nav Bar Height
  static const double bottomNavBarHeight = 64.0;

  // FAB Size
  static const double fabSize = 56.0;
  static const double fabSizeSmall = 40.0;
  static const double fabSizeLarge = 64.0;

  // Max Width (for responsive design)
  static const double maxWidthMobile = 600.0;
  static const double maxWidthTablet = 900.0;
  static const double maxWidthDesktop = 1200.0;

  // Message Bubble Max Width
  static const double messageBubbleMaxWidth = 0.75; // 75% of screen width

  // Blur Radius
  static const double blurRadiusSM = 5.0;
  static const double blurRadiusMD = 10.0;
  static const double blurRadiusLG = 20.0;
  static const double blurRadiusXL = 30.0;

  // Spread Radius
  static const double spreadRadiusSM = -2.0;
  static const double spreadRadiusMD = -5.0;
  static const double spreadRadiusLG = -10.0;
}
