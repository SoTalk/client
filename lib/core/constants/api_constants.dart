/// API Constants for SoTalk Backend
class ApiConstants {
  ApiConstants._();

  // Base URLs
  static const String baseUrl = 'https://api.billiongroup.net';
  static const String baseUrlProd = 'https://api.sotalk.io';

  // API Version
  static const String apiVersion = '/api/v1';
  static String get apiBaseUrl => '$baseUrl$apiVersion';

  // WebSocket
  // Use wss:// (secure WebSocket) to match https:// API
  static const String wsUrl = 'wss://api.billiongroup.net/api/v1/ws';
  static const String wsUrlProd = 'wss://api.sotalk.io/api/v1/ws';

  // ==================== AUTH ENDPOINTS ====================
  static const String authRegister = '/auth/register';
  static const String authChallenge = '/auth/challenge';
  static const String authVerify = '/auth/verify';
  static const String authRefresh = '/auth/refresh';
  static const String authMe = '/auth/me';
  static const String authLogout = '/auth/logout';
  static const String authDeleteAccount = '/auth/account';

  // ==================== PASSKEY ENDPOINTS ====================
  static const String passkeyRegisterBegin = '/passkey/register/begin';
  static const String passkeyRegisterFinish = '/passkey/register/finish';
  static const String passkeyAuthenticateBegin = '/passkey/authenticate/begin';
  static const String passkeyAuthenticateFinish = '/passkey/authenticate/finish';
  static const String passkeys = '/passkey';
  static String passkeyById(String credentialId) => '/passkey/$credentialId';

  // ==================== MESSAGE ENDPOINTS ====================
  static const String messages = '/messages';
  static const String messagesRead = '/messages/read';
  static const String messagesSearch = '/messages/search';
  static String messageById(String id) => '/messages/$id';
  static String messageReact(String id) => '/messages/$id/react';
  static String messageReactions(String id) => '/messages/$id/reactions';
  static String messagePin(String id) => '/messages/$id/pin';
  static String messageForward(String id) => '/messages/$id/forward';

  // ==================== CONVERSATION ENDPOINTS ====================
  static const String conversations = '/conversations';
  static String conversationMedia(String id) => '/conversations/$id/media';
  static String conversationPinned(String id) => '/conversations/$id/pinned';

  // ==================== GROUP ENDPOINTS ====================
  static const String groups = '/groups';
  static String groupById(String id) => '/groups/$id';
  static String groupMembers(String id) => '/groups/$id/members';
  static String groupMemberById(String id, String userId) =>
      '/groups/$id/members/$userId';
  static String groupLeave(String id) => '/groups/$id/leave';

  // ==================== CHANNEL ENDPOINTS ====================
  static const String channels = '/channels';
  static const String channelsPublic = '/channels/public';
  static const String channelsOwned = '/channels/owned';
  static const String channelsSubscriptions = '/channels/subscriptions';
  static String channelByUsername(String username) => '/channels/$username';
  static String channelSubscribe(String username) =>
      '/channels/$username/subscribe';
  static String channelUnsubscribe(String username) =>
      '/channels/$username/unsubscribe';
  static String channelById(String id) => '/channels/$id';

  // ==================== MEDIA ENDPOINTS ====================
  static const String mediaUpload = '/media/upload';
  static const String mediaVoice = '/media/voice';
  static const String mediaFile = '/media/file';
  static const String mediaStorage = '/media/storage';
  static const String media = '/media';
  static String mediaById(String id) => '/media/$id';

  // ==================== WALLET ENDPOINTS ====================
  static const String wallet = '/wallet';
  static const String walletTransactions = '/wallet/transactions';
  static String walletById(String id) => '/wallet/$id';
  static String walletRefresh(String id) => '/wallet/$id/refresh';
  static String walletDefault(String id) => '/wallet/$id/default';
  static String walletSync(String id) => '/wallet/$id/sync';

  // ==================== PAYMENT ENDPOINTS ====================
  static const String paymentsRequest = '/payments/request';
  static const String paymentsSend = '/payments/send';
  static const String paymentsHistory = '/payments/history';
  static const String paymentsPending = '/payments/pending';
  static String paymentById(String id) => '/payments/$id';
  static String paymentAccept(String id) => '/payments/$id/accept';
  static String paymentReject(String id) => '/payments/$id/reject';
  static String paymentCancel(String id) => '/payments/$id/cancel';
  static String paymentConfirm(String id) => '/payments/$id/confirm';

  // ==================== PRIVACY ENDPOINTS ====================
  static const String privacySettings = '/privacy/settings';
  static const String privacyBlock = '/privacy/block';
  static String privacyUnblock(String userId) => '/privacy/block/$userId';
  static const String privacyBlocked = '/privacy/blocked';
  static const String privacyDisappearing = '/privacy/disappearing';
  static String privacyDisappearingById(String conversationId) =>
      '/privacy/disappearing/$conversationId';

  // ==================== STATUS ENDPOINTS ====================
  static const String statuses = '/statuses';
  static const String statusesFeed = '/statuses/feed';
  static String statusesByUser(String userId) => '/statuses/user/$userId';
  static String statusView(String id) => '/statuses/$id/view';
  static String statusViews(String id) => '/statuses/$id/views';
  static String statusById(String id) => '/statuses/$id';

  // ==================== CONTACT ENDPOINTS ====================
  static const String contacts = '/contacts';
  static const String contactsFavorites = '/contacts/favorites';
  static const String contactsSearch = '/contacts/search';
  static String contactById(String contactId) => '/contacts/$contactId';
  static String contactFavorite(String contactId) =>
      '/contacts/$contactId/favorite';

  // ==================== USER ENDPOINTS ====================
  static const String usersBase = '/users';
  static const String userProfile = '/users/profile';
  static const String userPreferences = '/users/preferences';
  static String userById(String userId) => '/users/$userId';

  // ==================== INVITATION ENDPOINTS ====================
  static const String invitations = '/invitations';

  // ==================== NOTIFICATION ENDPOINTS ====================
  static const String notifications = '/notifications';
  static const String notificationsUnread = '/notifications/unread';
  static const String notificationsReadAll = '/notifications/read-all';
  static const String notificationSettings = '/notifications/settings';
  static String notificationById(String id) => '/notifications/$id';
  static String notificationRead(String id) => '/notifications/$id/read';

  // ==================== REFERRAL ENDPOINTS ====================
  static const String referralMyCode = '/referrals/my-code';
  static const String referralStats = '/referrals/stats';
  static const String referralHistory = '/referrals/history';
  static const String referralValidate = '/referrals/validate';

  // ==================== HEADERS ====================
  static const String headerContentType = 'Content-Type';
  static const String headerAuthorization = 'Authorization';
  static const String headerAccept = 'Accept';

  // ==================== TIMEOUTS ====================
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
}
