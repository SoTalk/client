import 'package:flutter/material.dart';

/// Modern, professional card component for SoTalk
///
/// Replaces ShadCard with a clean, customizable Material Design card.
/// Features:
/// - Consistent border radius and elevation
/// - Professional border styling
/// - Customizable padding
/// - Theme-aware colors
/// - Compact, modern design
///
/// Usage:
/// ```dart
/// AppCard(
///   child: Text('Card content'),
/// )
///
/// AppCard.outlined(
///   padding: EdgeInsets.all(20),
///   child: Column(children: [...]),
/// )
/// ```
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.borderRadius,
    this.elevation,
    this.border,
    this.onTap,
  });

  /// Creates a card with outlined border (no elevation)
  const AppCard.outlined({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.borderRadius,
    this.onTap,
  }) : elevation = 0,
       border = const _OutlinedBorder();

  /// Creates a filled card with subtle elevation
  const AppCard.filled({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.borderRadius,
    this.onTap,
  }) : elevation = 1,
       border = null;

  /// The content of the card
  final Widget child;

  /// Internal padding of the card content
  final EdgeInsetsGeometry? padding;

  /// External margin around the card
  final EdgeInsetsGeometry? margin;

  /// Background color (defaults to theme surface color)
  final Color? backgroundColor;

  /// Border radius (defaults to 12)
  final double? borderRadius;

  /// Card elevation (defaults to 0 for outlined, 1 for filled)
  final double? elevation;

  /// Optional border styling
  final _OutlinedBorder? border;

  /// Optional tap handler
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBackgroundColor =
        backgroundColor ?? theme.colorScheme.surfaceContainerHighest;
    final effectiveBorderRadius = borderRadius ?? 12.0;
    final effectiveElevation = elevation ?? 0.0;

    final cardContent = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: effectiveBackgroundColor,
        borderRadius: BorderRadius.circular(effectiveBorderRadius),
        border: border != null
            ? Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.2),
                width: 1,
              )
            : null,
      ),
      child: child,
    );

    if (onTap != null) {
      return Container(
        margin: margin,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(effectiveBorderRadius),
          elevation: effectiveElevation,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(effectiveBorderRadius),
            child: cardContent,
          ),
        ),
      );
    }

    return Container(
      margin: margin,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(effectiveBorderRadius),
        elevation: effectiveElevation,
        child: cardContent,
      ),
    );
  }
}

/// Internal class for outlined border configuration
class _OutlinedBorder {
  const _OutlinedBorder();
}

/// Compact card variant for list items
class AppCardCompact extends StatelessWidget {
  const AppCardCompact({
    super.key,
    required this.child,
    this.onTap,
    this.margin,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return AppCard.outlined(
      padding: const EdgeInsets.all(12),
      margin: margin ?? const EdgeInsets.symmetric(vertical: 4),
      onTap: onTap,
      child: child,
    );
  }
}

/// Card variant for elevated content (modals, dialogs)
class AppCardElevated extends StatelessWidget {
  const AppCardElevated({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(borderRadius ?? 16),
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      child: Container(
        padding: padding ?? const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius ?? 16),
        ),
        child: child,
      ),
    );
  }
}
