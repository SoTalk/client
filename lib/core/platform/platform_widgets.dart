import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'platform_detector.dart';

/// Builds a widget based on the current platform
///
/// Example usage:
/// ```dart
/// PlatformWidget(
///   ios: CupertinoButton(...),
///   android: ElevatedButton(...),
/// )
/// ```
class PlatformWidget extends StatelessWidget {
  /// Widget to show on iOS
  final Widget ios;

  /// Widget to show on Android, Web, and Desktop
  final Widget android;

  /// Optional widget to show on Web (defaults to android)
  final Widget? web;

  /// Optional widget to show on Desktop (defaults to android)
  final Widget? desktop;

  const PlatformWidget({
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

/// Builds a widget conditionally based on platform
///
/// Returns the iOS widget on iOS, otherwise returns the material widget.
/// This is a convenience widget for simple platform-specific UI.
class AdaptiveWidget extends StatelessWidget {
  /// Widget to show on iOS
  final Widget ios;

  /// Widget to show on all other platforms (Android, Web, Desktop)
  final Widget material;

  const AdaptiveWidget({
    super.key,
    required this.ios,
    required this.material,
  });

  @override
  Widget build(BuildContext context) {
    if (PlatformDetector.isIOS) {
      return ios;
    }
    return material;
  }
}

/// Platform-specific edge insets
class PlatformEdgeInsets {
  PlatformEdgeInsets._();

  /// Safe area padding for iOS (larger) vs Android/others (smaller)
  static EdgeInsets get defaultScreenPadding {
    if (PlatformDetector.isIOS) {
      return const EdgeInsets.symmetric(horizontal: 20, vertical: 12);
    }
    return const EdgeInsets.symmetric(horizontal: 16, vertical: 8);
  }

  /// Button padding based on platform
  static EdgeInsets get buttonPadding {
    if (PlatformDetector.isIOS) {
      return const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    }
    return const EdgeInsets.symmetric(horizontal: 20, vertical: 14);
  }

  /// List tile padding based on platform
  static EdgeInsets get listTilePadding {
    if (PlatformDetector.isIOS) {
      return const EdgeInsets.symmetric(horizontal: 16, vertical: 8);
    }
    return const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
  }
}

/// Platform-specific dimensions
class PlatformDimensions {
  PlatformDimensions._();

  /// Border radius for buttons
  static double get buttonBorderRadius {
    if (PlatformDetector.isIOS) {
      return 10.0; // iOS uses more rounded corners
    }
    return 8.0; // Material uses slightly less rounded
  }

  /// Border radius for cards
  static double get cardBorderRadius {
    if (PlatformDetector.isIOS) {
      return 12.0;
    }
    return 12.0; // Same for both platforms
  }

  /// Border radius for bottom sheets
  static double get bottomSheetBorderRadius {
    if (PlatformDetector.isIOS) {
      return 16.0;
    }
    return 20.0; // Material uses more rounded top corners
  }

  /// AppBar height
  static double get appBarHeight {
    if (PlatformDetector.isIOS) {
      return 44.0; // iOS standard navigation bar height
    }
    return 56.0; // Material standard app bar height
  }

  /// Bottom navigation bar height
  static double get bottomNavBarHeight {
    if (PlatformDetector.isIOS) {
      return 50.0;
    }
    return 64.0;
  }
}
