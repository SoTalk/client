import 'package:flutter/material.dart';

/// Modern, compact badge component for SoTalk
///
/// Replaces ShadBadge with a clean, customizable badge.
/// Features:
/// - Consistent padding and border radius
/// - Professional styling
/// - Theme-aware colors
/// - Multiple variants
///
/// Usage:
/// ```dart
/// AppBadge(
///   text: 'Admin',
///   backgroundColor: Colors.blue,
/// )
///
/// AppBadge.success(text: 'Verified')
/// AppBadge.warning(text: 'Pending')
/// AppBadge.error(text: 'Failed')
/// ```
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.child,
    this.backgroundColor,
    this.textColor,
    this.padding,
    this.borderRadius,
    this.showBottomIndicator = false,
    this.indicatorColor,
    this.indicatorWidth,
  });

  /// Creates a success badge (green)
  factory AppBadge.success({
    Key? key,
    required String text,
    Color? backgroundColor,
    Color? textColor,
  }) {
    return AppBadge(
      key: key,
      backgroundColor: backgroundColor ?? const Color(0xFF10B981),
      textColor: textColor ?? Colors.white,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor ?? Colors.white,
        ),
      ),
    );
  }

  /// Creates a warning badge (orange/yellow)
  factory AppBadge.warning({
    Key? key,
    required String text,
    Color? backgroundColor,
    Color? textColor,
  }) {
    return AppBadge(
      key: key,
      backgroundColor: backgroundColor ?? const Color(0xFFF59E0B),
      textColor: textColor ?? Colors.white,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor ?? Colors.white,
        ),
      ),
    );
  }

  /// Creates an error badge (red)
  factory AppBadge.error({
    Key? key,
    required String text,
    Color? backgroundColor,
    Color? textColor,
  }) {
    return AppBadge(
      key: key,
      backgroundColor: backgroundColor ?? const Color(0xFFEF4444),
      textColor: textColor ?? Colors.white,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor ?? Colors.white,
        ),
      ),
    );
  }

  /// Creates an info badge (purple)
  factory AppBadge.info({
    Key? key,
    required String text,
    Color? backgroundColor,
    Color? textColor,
  }) {
    return AppBadge(
      key: key,
      backgroundColor: backgroundColor ?? const Color(0xFF8B5CF6),
      textColor: textColor ?? Colors.white,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor ?? Colors.white,
        ),
      ),
    );
  }

  /// Creates a secondary badge (gray)
  factory AppBadge.secondary({
    Key? key,
    required String text,
    required BuildContext context,
  }) {
    final theme = Theme.of(context);
    return AppBadge(
      key: key,
      backgroundColor: theme.colorScheme.surfaceContainerHighest,
      textColor: theme.colorScheme.onSurface,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }

  /// Creates a tab badge with bottom indicator only
  factory AppBadge.tab({
    Key? key,
    required String text,
    required bool isSelected,
    required Color selectedColor,
    required Color unselectedColor,
    double fontSize = 14,
    FontWeight selectedWeight = FontWeight.w600,
    FontWeight unselectedWeight = FontWeight.w500,
  }) {
    return AppBadge(
      key: key,
      backgroundColor: Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      borderRadius: 0,
      showBottomIndicator: true,
      indicatorColor: isSelected ? selectedColor : Colors.transparent,
      indicatorWidth: 2,
      child: Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: isSelected ? selectedWeight : unselectedWeight,
          color: isSelected ? selectedColor : unselectedColor,
        ),
      ),
    );
  }

  final Widget child;
  final Color? backgroundColor;
  final Color? textColor;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;
  final bool showBottomIndicator;
  final Color? indicatorColor;
  final double? indicatorWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBackgroundColor =
        backgroundColor ?? theme.colorScheme.primaryContainer;
    final effectivePadding =
        padding ?? const EdgeInsets.symmetric(horizontal: 8, vertical: 4);
    final effectiveBorderRadius = borderRadius ?? 6.0;

    return Container(
      padding: effectivePadding,
      decoration: BoxDecoration(
        color: effectiveBackgroundColor,
        borderRadius: showBottomIndicator
            ? null
            : BorderRadius.circular(effectiveBorderRadius),
        border: showBottomIndicator
            ? Border(
                bottom: BorderSide(
                  color: indicatorColor ?? Colors.transparent,
                  width: indicatorWidth ?? 2,
                ),
              )
            : null,
      ),
      child: DefaultTextStyle(
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor ?? theme.colorScheme.onPrimaryContainer,
        ),
        child: child,
      ),
    );
  }
}
