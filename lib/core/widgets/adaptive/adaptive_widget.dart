import 'package:flutter/widgets.dart';
import '../../platform/platform_detector.dart';

/// Base adaptive widget that renders different widgets based on platform
class AdaptiveWidget extends StatelessWidget {
  final Widget ios;
  final Widget android;
  final Widget? web;
  final Widget? desktop;

  const AdaptiveWidget({
    super.key,
    required this.ios,
    required this.android,
    this.web,
    this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    switch (PlatformDetector.currentPlatform) {
      case PlatformType.ios:
        return ios;
      case PlatformType.android:
        return android;
      case PlatformType.web:
        return web ?? android;
      case PlatformType.desktop:
        return desktop ?? android;
    }
  }
}
