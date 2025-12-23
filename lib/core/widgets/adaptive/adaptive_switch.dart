import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'adaptive_widget.dart';

/// Platform-adaptive switch widget
/// Shows Material Switch on Android, CupertinoSwitch on iOS
class AdaptiveSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color? activeColor;

  const AdaptiveSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveActiveColor = activeColor ?? theme.colorScheme.primary;

    return AdaptiveWidget(
      ios: CupertinoSwitch(
        value: value,
        onChanged: onChanged,
        activeColor: effectiveActiveColor,
      ),
      android: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: effectiveActiveColor,
      ),
    );
  }
}
