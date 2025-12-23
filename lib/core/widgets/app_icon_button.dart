import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// IconButton with built-in haptic feedback
/// Use this instead of regular IconButton for better UX
class AppIconButton extends StatelessWidget {
  final Widget icon;
  final VoidCallback? onPressed;
  final bool enableHaptic;
  final double? iconSize;
  final Color? color;
  final String? tooltip;
  final EdgeInsetsGeometry? padding;

  const AppIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.enableHaptic = true,
    this.iconSize,
    this.color,
    this.tooltip,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: icon,
      onPressed: onPressed != null
          ? () {
              if (enableHaptic) {
                HapticFeedback.lightImpact();
              }
              onPressed!();
            }
          : null,
      iconSize: iconSize,
      color: color,
      tooltip: tooltip,
      padding: padding ?? const EdgeInsets.all(8),
    );
  }
}
