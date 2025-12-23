import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Platform types supported by the app
enum PlatformType { ios, android, web, desktop }

/// Utility class for detecting the current platform
class PlatformDetector {
  /// Get the current platform type
  static PlatformType get currentPlatform {
    if (kIsWeb) return PlatformType.web;
    if (Platform.isIOS) return PlatformType.ios;
    if (Platform.isAndroid) return PlatformType.android;
    return PlatformType.desktop;
  }

  /// Check if running on iOS
  static bool get isIOS => currentPlatform == PlatformType.ios;

  /// Check if running on Android
  static bool get isAndroid => currentPlatform == PlatformType.android;

  /// Check if running on mobile (iOS or Android)
  static bool get isMobile => isIOS || isAndroid;

  /// Check if running on web
  static bool get isWeb => currentPlatform == PlatformType.web;

  /// Check if running on desktop (macOS, Windows, Linux)
  static bool get isDesktop => currentPlatform == PlatformType.desktop;
}
