/// Storage keys for local storage
class StorageKeys {
  StorageKeys._();

  // Auth
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String walletAddress = 'wallet_address';
  static const String isAuthenticated = 'is_authenticated';
  static const String biometricEnabled = 'biometric_enabled';

  // Passkey (WebAuthn)
  static const String passkeyRegistered = 'passkey_registered';
  static const String passkeyCredentialId = 'passkey_credential_id';

  // User Data
  static const String userData = 'user_data';
  static const String displayName = 'display_name';
  static const String username = 'username';
  static const String avatar = 'avatar';

  // App Settings
  static const String theme = 'theme';
  static const String language = 'language';
  static const String notificationsEnabled = 'notifications_enabled';

  // Message Cache
  static const String cachedConversations = 'cached_conversations';
  static const String cachedMessages = 'cached_messages';

  // Wallet
  static const String selectedWalletType = 'selected_wallet_type';
  static const String lastWalletAddress = 'last_wallet_address';

  // Hive Boxes
  static const String userBox = 'user_box';
  static const String conversationBox = 'conversation_box';
  static const String messageBox = 'message_box';
  static const String mediaBox = 'media_box';
}
