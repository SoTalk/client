import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// GestureDetector with built-in haptic feedback
/// Use this instead of regular GestureDetector for better UX
/// No ripple/shimmer effect - clean tap interaction
class AppGestures extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onDoubleTap;
  final bool enableHaptic;
  final HapticFeedbackType hapticType;

  const AppGestures({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.onDoubleTap,
    this.enableHaptic = true,
    this.hapticType = HapticFeedbackType.light,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap != null
          ? () {
              if (enableHaptic) {
                _triggerHaptic();
              }
              onTap!();
            }
          : null,
      onLongPress: onLongPress != null
          ? () {
              if (enableHaptic) {
                HapticFeedback.mediumImpact();
              }
              onLongPress!();
            }
          : null,
      onDoubleTap: onDoubleTap != null
          ? () {
              if (enableHaptic) {
                _triggerHaptic();
              }
              onDoubleTap!();
            }
          : null,
      behavior: HitTestBehavior.opaque,
      child: child,
    );
  }

  void _triggerHaptic() {
    switch (hapticType) {
      case HapticFeedbackType.light:
        HapticFeedback.lightImpact();
        break;
      case HapticFeedbackType.medium:
        HapticFeedback.mediumImpact();
        break;
      case HapticFeedbackType.heavy:
        HapticFeedback.heavyImpact();
        break;
      case HapticFeedbackType.selection:
        HapticFeedback.selectionClick();
        break;
    }
  }
}

enum HapticFeedbackType {
  light,
  medium,
  heavy,
  selection,
}
