import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/constants/storage_keys.dart';
import 'injection.dart';

/// Main entry point for the SoTalk application
///
/// Initializes:
/// - Flutter framework
/// - Hive local database
/// - Dependency injection (GetIt)
/// - System UI settings
void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for local storage
  await _initializeHive();

  // Configure dependency injection
  await configureDependencies();

  // Set system UI overlay style
  _configureSystemUI();

  // Run the app
  runApp(const SoTalkApp());
}

/// Initialize Hive database and open all required boxes
Future<void> _initializeHive() async {
  try {
    // Initialize Hive with Flutter
    await Hive.initFlutter();

    // Open all Hive boxes for caching
    await Future.wait([
      Hive.openBox(StorageKeys.userBox),
      Hive.openBox(StorageKeys.conversationBox),
      Hive.openBox(StorageKeys.messageBox),
      Hive.openBox(StorageKeys.mediaBox),
    ]);

    debugPrint('✅ Hive initialized successfully');
  } catch (e) {
    debugPrint('❌ Error initializing Hive: $e');
    // Continue running the app even if Hive fails
    // The app can still work with network-only data
  }
}

/// Configure system UI overlay style
void _configureSystemUI() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      // Status bar (Android)
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,

      // Navigation bar (Android)
      systemNavigationBarColor: Color(0xFF1A1A1A),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Lock orientation to portrait (optional - remove if landscape is needed)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
}
