import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'adaptive_widget.dart';

/// Platform-adaptive loading indicator
/// Shows Material CircularProgressIndicator on Android, CupertinoActivityIndicator on iOS
class AdaptiveLoading extends StatelessWidget {
  final double? size;
  final Color? color;
  final double? strokeWidth;

  const AdaptiveLoading({
    super.key,
    this.size,
    this.color,
    this.strokeWidth,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColor = color ?? theme.colorScheme.primary;

    return AdaptiveWidget(
      ios: SizedBox(
        width: size ?? 20,
        height: size ?? 20,
        child: CupertinoActivityIndicator(
          color: effectiveColor,
          radius: (size ?? 20) / 2,
        ),
      ),
      android: SizedBox(
        width: size ?? 20,
        height: size ?? 20,
        child: CircularProgressIndicator(
          strokeWidth: strokeWidth ?? 2.0,
          color: effectiveColor,
        ),
      ),
    );
  }
}
