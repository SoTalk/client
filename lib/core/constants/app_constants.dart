/// App-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'SoTalk';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Secure messaging powered by Solana';

  // Pagination
  static const int defaultPageSize = 50;
  static const int messagesPageSize = 50;
  static const int conversationsPageSize = 30;

  // Deep Link Schemes
  static const String deepLinkScheme = 'sotalk';
  static const String authCallbackPath = 'auth/callback';

  // Wallet Deep Links
  static const String phantomAppStoreUrl =
      'https://apps.apple.com/app/phantom-solana-wallet/id1598432977';
  static const String solflareAppStoreUrl =
      'https://apps.apple.com/app/solflare/id1580902717';

  static const String phantomPlayStoreUrl =
      'https://play.google.com/store/apps/details?id=app.phantom';
  static const String solflarePlayStoreUrl =
      'https://play.google.com/store/apps/details?id=com.solflare.mobile';

  // Message Limits
  static const int maxMessageLength = 10000;
  static const int maxMediaSize = 50 * 1024 * 1024; // 50MB
  static const int maxVoiceRecordingSeconds = 300; // 5 minutes

  // WebSocket
  static const Duration wsReconnectDelay = Duration(seconds: 3);
  static const int wsMaxReconnectAttempts = 5;
  static const Duration wsPingInterval = Duration(seconds: 30);

  // Cache
  static const Duration cacheExpiry = Duration(hours: 24);
  static const int maxCachedMessages = 1000;

  // Animation
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
  static const Duration shortAnimationDuration = Duration(milliseconds: 150);

  // Date Formats
  static const String dateFormat = 'yyyy-MM-dd';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm';
  static const String chatTimeFormat = 'HH:mm';
  static const String chatDateFormat = 'MMM d, yyyy';

  // Image
  static const double maxImageWidth = 1920;
  static const double maxImageHeight = 1920;
  static const int imageQuality = 85;

  // Solana
  static const int lamportsPerSol = 1000000000;
  static const String solSymbol = 'SOL';
}
