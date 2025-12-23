import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import '../platform/platform_detector.dart';
import '../theme/app_theme.dart';
import 'app_svg_icon.dart';

/// Modern, professional, platform-adaptive button
///
/// Displays CupertinoButton on iOS and ElevatedButton/OutlinedButton on other platforms.
/// Features:
/// - Platform-specific styling
/// - Haptic feedback
/// - Multiple variants (primary, outline, ghost, destructive)
/// - Compact and visually appealing design
/// - Built-in icon and text support
///
/// Usage:
/// ```dart
/// // With icon and text
/// AppButton(
///   icon: AppIcons.send,
///   text: 'Send',
///   onPressed: () {},
/// )
///
/// // With custom child (backward compatible)
/// AppButton(
///   child: Text('Custom'),
///   onPressed: () {},
/// )
/// ```
class AppButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget? child;
  final String? text;
  final String? icon;
  final bool enabled;
  final bool enableHaptic;
  final AppButtonSize size;
  final AppButtonVariant variant;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? iconColor;
  final double? iconSize;

  const AppButton({
    super.key,
    required this.onPressed,
    this.child,
    this.text,
    this.icon,
    this.enabled = true,
    this.enableHaptic = true,
    this.size = AppButtonSize.medium,
    this.variant = AppButtonVariant.primary,
    this.padding,
    this.width,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.iconSize,
  }) : assert(
          child != null || text != null || icon != null,
          'Either child, text, or icon must be provided',
        );

  /// Primary button (filled, solid background)
  const AppButton.primary({
    super.key,
    required this.onPressed,
    this.child,
    this.text,
    this.icon,
    this.enabled = true,
    this.enableHaptic = true,
    this.size = AppButtonSize.medium,
    this.padding,
    this.width,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.iconSize,
  })  : variant = AppButtonVariant.primary,
        assert(
          child != null || text != null || icon != null,
          'Either child, text, or icon must be provided',
        );

  /// Outline button (border, transparent background)
  const AppButton.outline({
    super.key,
    required this.onPressed,
    this.child,
    this.text,
    this.icon,
    this.enabled = true,
    this.enableHaptic = true,
    this.size = AppButtonSize.medium,
    this.padding,
    this.width,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.iconSize,
  })  : variant = AppButtonVariant.outline,
        assert(
          child != null || text != null || icon != null,
          'Either child, text, or icon must be provided',
        );

  /// Ghost button (text only, no background or border)
  const AppButton.ghost({
    super.key,
    required this.onPressed,
    this.child,
    this.text,
    this.icon,
    this.enabled = true,
    this.enableHaptic = true,
    this.size = AppButtonSize.medium,
    this.padding,
    this.width,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.iconSize,
  })  : variant = AppButtonVariant.ghost,
        assert(
          child != null || text != null || icon != null,
          'Either child, text, or icon must be provided',
        );

  /// Destructive button (for dangerous actions, like delete)
  const AppButton.destructive({
    super.key,
    required this.onPressed,
    this.child,
    this.text,
    this.icon,
    this.enabled = true,
    this.enableHaptic = true,
    this.size = AppButtonSize.medium,
    this.padding,
    this.width,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.iconSize,
  })  : variant = AppButtonVariant.destructive,
        assert(
          child != null || text != null || icon != null,
          'Either child, text, or icon must be provided',
        );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Wrap onPressed with haptic feedback
    final VoidCallback? handlePress = onPressed != null && enabled
        ? () {
            if (enableHaptic) {
              HapticFeedback.lightImpact();
            }
            onPressed!();
          }
        : null;

    Widget button = PlatformDetector.isIOS
        ? _buildCupertinoButton(context, theme, handlePress)
        : _buildMaterialButton(context, theme, handlePress);

    if (width != null) {
      button = SizedBox(width: width, child: button);
    }

    if (padding != null) {
      button = Padding(padding: padding!, child: button);
    }

    return button;
  }

  /// Build button content from icon and text
  Widget _buildButtonContent(Color? textColor) {
    // If custom child is provided, use it
    if (child != null) {
      return child!;
    }

    // Get effective icon size
    final effectiveIconSize = iconSize ?? _getIconSize();

    // If only icon
    if (icon != null && text == null) {
      return AppSvgIcon(
        iconName: icon!,
        size: effectiveIconSize,
        color: iconColor ?? textColor,
      );
    }

    // If only text
    if (text != null && icon == null) {
      return Text(text!);
    }

    // If both icon and text
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSvgIcon(
          iconName: icon!,
          size: effectiveIconSize,
          color: iconColor ?? textColor,
        ),
        SizedBox(width: _getIconTextSpacing()),
        Text(text!),
      ],
    );
  }

  /// Build Cupertino button for iOS
  Widget _buildCupertinoButton(
    BuildContext context,
    ThemeData theme,
    VoidCallback? handlePress,
  ) {
    final buttonPadding = _getButtonPadding();
    final borderRadius = BorderRadius.circular(10); // iOS standard radius

    switch (variant) {
      case AppButtonVariant.primary:
        final bgColor = backgroundColor ?? theme.colorScheme.primary;
        final fgColor = foregroundColor ?? Colors.white;
        return CupertinoButton(
          onPressed: handlePress,
          color: bgColor,
          borderRadius: borderRadius,
          padding: buttonPadding,
          minimumSize: Size(_getMinHeight(), _getMinHeight()),
          child: DefaultTextStyle(
            style: TextStyle(
              color: fgColor,
              fontSize: _getFontSize(),
              fontWeight: FontWeight.w600,
            ),
            child: _buildButtonContent(fgColor),
          ),
        );

      case AppButtonVariant.outline:
        final primaryColor = foregroundColor ?? theme.colorScheme.primary;
        return Container(
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.08),
            border: Border.all(
              color: primaryColor.withValues(alpha: 0.5),
              width: 1,
            ),
            borderRadius: borderRadius,
          ),
          child: CupertinoButton(
            onPressed: handlePress,
            color: Colors.transparent,
            borderRadius: borderRadius,
            padding: buttonPadding,
            minimumSize: Size(_getMinHeight(), _getMinHeight()),
            child: DefaultTextStyle(
              style: TextStyle(
                color: primaryColor,
                fontSize: _getFontSize(),
                fontWeight: FontWeight.w600,
              ),
              child: _buildButtonContent(primaryColor),
            ),
          ),
        );

      case AppButtonVariant.ghost:
        final primaryColor = foregroundColor ?? theme.colorScheme.primary;
        return CupertinoButton(
          onPressed: handlePress,
          padding: buttonPadding,
          minimumSize: Size(_getMinHeight(), _getMinHeight()),
          child: DefaultTextStyle(
            style: TextStyle(
              color: primaryColor,
              fontSize: _getFontSize(),
              fontWeight: FontWeight.w600,
            ),
            child: _buildButtonContent(primaryColor),
          ),
        );

      case AppButtonVariant.destructive:
        final bgColor = backgroundColor ?? CupertinoColors.destructiveRed;
        final fgColor = foregroundColor ?? Colors.white;
        return CupertinoButton(
          onPressed: handlePress,
          color: bgColor,
          borderRadius: borderRadius,
          padding: buttonPadding,
          minimumSize: Size(_getMinHeight(), _getMinHeight()),
          child: DefaultTextStyle(
            style: TextStyle(
              color: fgColor,
              fontSize: _getFontSize(),
              fontWeight: FontWeight.w600,
            ),
            child: _buildButtonContent(fgColor),
          ),
        );
    }
  }

  /// Build Material button for Android/Web/Desktop
  Widget _buildMaterialButton(
    BuildContext context,
    ThemeData theme,
    VoidCallback? handlePress,
  ) {
    final buttonPadding = _getButtonPadding();
    final borderRadius = BorderRadius.circular(8); // Material radius

    switch (variant) {
      case AppButtonVariant.primary:
        final bgColor = backgroundColor ?? theme.colorScheme.primary;
        final fgColor = foregroundColor ?? theme.colorScheme.onPrimary;
        return ElevatedButton(
          onPressed: handlePress,
          style: ElevatedButton.styleFrom(
            backgroundColor: bgColor,
            foregroundColor: fgColor,
            elevation: 0,
            padding: buttonPadding,
            minimumSize: Size(0, _getMinHeight()),
            shape: RoundedRectangleBorder(borderRadius: borderRadius),
            textStyle: TextStyle(
              fontSize: _getFontSize(),
              fontWeight: FontWeight.w600,
            ),
          ),
          child: _buildButtonContent(fgColor),
        );

      case AppButtonVariant.outline:
        final primaryColor = foregroundColor ?? theme.colorScheme.primary;
        return OutlinedButton(
          onPressed: handlePress,
          style: OutlinedButton.styleFrom(
            foregroundColor: primaryColor,
            backgroundColor:
                backgroundColor ?? primaryColor.withValues(alpha: 0.08),
            padding: buttonPadding,
            minimumSize: Size(0, _getMinHeight()),
            side: BorderSide(
              color: primaryColor.withValues(alpha: 0.5),
              width: 1,
            ),
            shape: RoundedRectangleBorder(borderRadius: borderRadius),
            textStyle: TextStyle(
              fontSize: _getFontSize(),
              fontWeight: FontWeight.w600,
            ),
          ),
          child: _buildButtonContent(primaryColor),
        );

      case AppButtonVariant.ghost:
        final primaryColor = foregroundColor ?? theme.colorScheme.primary;
        return TextButton(
          onPressed: handlePress,
          style: TextButton.styleFrom(
            foregroundColor: primaryColor,
            backgroundColor: backgroundColor ?? Colors.transparent,
            padding: buttonPadding,
            minimumSize: Size(0, _getMinHeight()),
            shape: RoundedRectangleBorder(borderRadius: borderRadius),
            textStyle: TextStyle(
              fontSize: _getFontSize(),
              fontWeight: FontWeight.w600,
            ),
          ),
          child: _buildButtonContent(primaryColor),
        );

      case AppButtonVariant.destructive:
        final errorColor = backgroundColor ?? theme.colorScheme.error;
        final fgColor = foregroundColor ?? theme.colorScheme.onError;
        return ElevatedButton(
          onPressed: handlePress,
          style: ElevatedButton.styleFrom(
            backgroundColor: errorColor,
            foregroundColor: fgColor,
            elevation: 0,
            padding: buttonPadding,
            minimumSize: Size(0, _getMinHeight()),
            shape: RoundedRectangleBorder(borderRadius: borderRadius),
            textStyle: TextStyle(
              fontSize: _getFontSize(),
              fontWeight: FontWeight.w600,
            ),
          ),
          child: _buildButtonContent(fgColor),
        );
    }
  }

  /// Get button padding based on size
  EdgeInsetsGeometry _getButtonPadding() {
    switch (size) {
      case AppButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: 12, vertical: 8);
      case AppButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: 20, vertical: 12);
      case AppButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 24, vertical: 14);
    }
  }

  /// Get minimum button height based on size
  double _getMinHeight() {
    switch (size) {
      case AppButtonSize.small:
        return 32;
      case AppButtonSize.medium:
        return 44;
      case AppButtonSize.large:
        return 52;
    }
  }

  /// Get font size based on button size
  double _getFontSize() {
    switch (size) {
      case AppButtonSize.small:
        return 14;
      case AppButtonSize.medium:
        return 16;
      case AppButtonSize.large:
        return 18;
    }
  }

  /// Get icon size based on button size
  double _getIconSize() {
    switch (size) {
      case AppButtonSize.small:
        return 16;
      case AppButtonSize.medium:
        return 18;
      case AppButtonSize.large:
        return 20;
    }
  }

  /// Get spacing between icon and text
  double _getIconTextSpacing() {
    switch (size) {
      case AppButtonSize.small:
        return 6;
      case AppButtonSize.medium:
        return 8;
      case AppButtonSize.large:
        return 10;
    }
  }
}

/// Button size options
enum AppButtonSize { small, medium, large }

/// Button variant options
enum AppButtonVariant { primary, outline, ghost, destructive }
