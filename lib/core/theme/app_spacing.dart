import 'package:flutter/material.dart';

/// App spacing constants with responsive sizing
class AppSpacing {
  AppSpacing._();

  // Spacing values (responsive with sizer - more compact)
  static double get spacing2 => 2.0;
  static double get spacing4 => 4.0;
  static double get spacing6 => 6.0;
  static double get spacing8 => 8.0;
  static double get spacing10 => 10.0;
  static double get spacing12 => 12.0;
  static double get spacing16 => 16.0;
  static double get spacing20 => 20.0;
  static double get spacing24 => 24.0;
  static double get spacing28 => 28.0;
  static double get spacing32 => 32.0;
  static double get spacing40 => 40.0;
  static double get spacing48 => 48.0;
  static double get spacing64 => 64.0;

  // Edge Insets (responsive getters)
  static EdgeInsets get paddingXS => EdgeInsets.all(spacing4);
  static EdgeInsets get paddingSM => EdgeInsets.all(spacing8);
  static EdgeInsets get paddingMD => EdgeInsets.all(spacing16);
  static EdgeInsets get paddingLG => EdgeInsets.all(spacing24);
  static EdgeInsets get paddingXL => EdgeInsets.all(spacing32);

  // Horizontal padding
  static EdgeInsets get paddingH4 => EdgeInsets.symmetric(horizontal: spacing4);
  static EdgeInsets get paddingH8 => EdgeInsets.symmetric(horizontal: spacing8);
  static EdgeInsets get paddingH12 =>
      EdgeInsets.symmetric(horizontal: spacing12);
  static EdgeInsets get paddingH16 =>
      EdgeInsets.symmetric(horizontal: spacing16);
  static EdgeInsets get paddingH24 =>
      EdgeInsets.symmetric(horizontal: spacing24);
  static EdgeInsets get paddingH32 =>
      EdgeInsets.symmetric(horizontal: spacing32);

  // Vertical padding
  static EdgeInsets get paddingV4 => EdgeInsets.symmetric(vertical: spacing4);
  static EdgeInsets get paddingV8 => EdgeInsets.symmetric(vertical: spacing8);
  static EdgeInsets get paddingV12 => EdgeInsets.symmetric(vertical: spacing12);
  static EdgeInsets get paddingV16 => EdgeInsets.symmetric(vertical: spacing16);
  static EdgeInsets get paddingV24 => EdgeInsets.symmetric(vertical: spacing24);
  static EdgeInsets get paddingV32 => EdgeInsets.symmetric(vertical: spacing32);

  // Gap (SizedBox) - responsive getters
  static SizedBox get gapXS => SizedBox(width: spacing4, height: spacing4);
  static SizedBox get gapSM => SizedBox(width: spacing8, height: spacing8);
  static SizedBox get gapMD => SizedBox(width: spacing16, height: spacing16);
  static SizedBox get gapLG => SizedBox(width: spacing24, height: spacing24);
  static SizedBox get gapXL => SizedBox(width: spacing32, height: spacing32);

  // Horizontal gap
  static SizedBox get gapH4 => SizedBox(width: spacing4);
  static SizedBox get gapH8 => SizedBox(width: spacing8);
  static SizedBox get gapH12 => SizedBox(width: spacing12);
  static SizedBox get gapH16 => SizedBox(width: spacing16);
  static SizedBox get gapH24 => SizedBox(width: spacing24);
  static SizedBox get gapH32 => SizedBox(width: spacing32);

  // Vertical gap
  static SizedBox get gapV4 => SizedBox(height: spacing4);
  static SizedBox get gapV6 => SizedBox(height: spacing6);
  static SizedBox get gapV8 => SizedBox(height: spacing8);
  static SizedBox get gapV12 => SizedBox(height: spacing12);
  static SizedBox get gapV16 => SizedBox(height: spacing16);
  static SizedBox get gapV20 => SizedBox(height: spacing20);
  static SizedBox get gapV24 => SizedBox(height: spacing24);
  static SizedBox get gapV32 => SizedBox(height: spacing32);
  static SizedBox get gapV48 => SizedBox(height: spacing48);

  // Border Radius (fixed values - more compact)
  static double get radiusXS => 4.0;
  static double get radiusSM => 8.0;
  static double get radiusMD => 12.0;
  static double get radiusLG => 16.0;
  static double get radiusXL => 20.0;
  static double get radius2XL => 24.0;
  static double get radiusFull => 9999.0;

  // BorderRadius objects (responsive getters)
  static BorderRadius get borderRadiusXS => BorderRadius.circular(radiusXS);
  static BorderRadius get borderRadiusSM => BorderRadius.circular(radiusSM);
  static BorderRadius get borderRadiusMD => BorderRadius.circular(radiusMD);
  static BorderRadius get borderRadiusLG => BorderRadius.circular(radiusLG);
  static BorderRadius get borderRadiusXL => BorderRadius.circular(radiusXL);
  static BorderRadius get borderRadius2XL => BorderRadius.circular(radius2XL);
  static BorderRadius get borderRadiusFull => BorderRadius.circular(radiusFull);

  // Icon Sizes (fixed values - more compact)
  static double get iconSizeXS => 16.0;
  static double get iconSizeSM => 20.0;
  static double get iconSizeMD => 24.0;
  static double get iconSizeLG => 32.0;
  static double get iconSizeXL => 48.0;
  static double get iconSize2XL => 64.0;

  // Avatar Sizes (fixed values - more compact)
  static double get avatarSizeXS => 24.0;
  static double get avatarSizeSM => 32.0;
  static double get avatarSizeMD => 40.0;
  static double get avatarSizeLG => 48.0;
  static double get avatarSizeXL => 56.0;
  static double get avatarSize2XL => 64.0;
  static double get avatarSize3XL => 96.0;
}
