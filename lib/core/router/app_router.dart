import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/connect_wallet_page.dart';
import '../../features/auth/presentation/pages/welcome_page.dart';
import '../../features/channels/presentation/pages/channel_list_page.dart';
import '../../features/channels/presentation/pages/create_channel_page.dart';
import '../../features/groups/presentation/pages/create_group_page.dart';
import '../../features/groups/presentation/pages/group_details_page.dart';
import '../../features/groups/presentation/pages/group_list_page.dart';
import '../../features/messaging/presentation/pages/chat_page.dart';
import '../../features/messaging/presentation/pages/new_chat_page.dart';
import '../../features/payments/presentation/pages/payment_history_page.dart';
import '../../features/payments/presentation/pages/send_payment_page.dart';
import '../../features/notifications/presentation/pages/notification_settings_page.dart';
import '../../features/privacy/presentation/pages/blocked_users_page.dart';
import '../../features/privacy/presentation/pages/privacy_settings_page.dart';
import '../../features/referral/presentation/pages/referral_page.dart';
import '../../features/security/presentation/pages/security_settings_page.dart';
import '../../features/user/presentation/pages/edit_profile_page.dart';
import '../../features/user/presentation/pages/user_profile_page.dart';
import '../../features/wallet/presentation/pages/receive_sol_page.dart';
import '../../features/wallet/presentation/pages/send_sol_page.dart';
import '../../features/wallet/presentation/pages/transaction_detail_page.dart';
import '../../features/wallet/presentation/pages/transaction_history_page.dart';
import '../pages/home_page.dart';

/// App router configuration
class AppRouter {
  AppRouter._();

  static const String welcome = '/';
  static const String connectWallet = '/connect-wallet';
  static const String home = '/home';
  static const String chat = '/chat';
  static const String newChat = '/chat/new';
  static const String walletSend = '/wallet/send';
  static const String walletReceive = '/wallet/receive';
  static const String walletTransaction = '/wallet/transaction';
  static const String walletTransactions = '/wallet/transactions';
  static const String sendPayment = '/payment/send';
  static const String paymentHistory = '/payment/history';
  static const String groups = '/groups';
  static const String createGroup = '/groups/create';
  static const String groupDetails = '/groups/:id';
  static const String channels = '/channels';
  static const String createChannel = '/channels/create';
  static const String channelDetails = '/channels/:username';
  static const String privacySettings = '/privacy/settings';
  static const String blockedUsers = '/privacy/blocked-users';
  static const String securitySettings = '/security/settings';
  static const String userProfile = '/user/profile';
  static const String editProfile = '/user/edit-profile';
  static const String notificationSettings = '/notifications/settings';
  static const String referrals = '/referrals';

  static final GoRouter router = GoRouter(
    initialLocation: welcome,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: welcome,
        name: 'welcome',
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: connectWallet,
        name: 'connect-wallet',
        builder: (context, state) => const ConnectWalletPage(),
      ),
      GoRoute(
        path: home,
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: chat,
        name: 'chat',
        builder: (context, state) {
          final conversationId = state.uri.queryParameters['id'] ?? '';
          final recipientId = state.uri.queryParameters['recipient_id'] ?? '';
          final recipientName = state.uri.queryParameters['recipient_name'];
          return ChatPage(
            conversationId: conversationId,
            recipientId: recipientId,
            recipientName: recipientName,
          );
        },
      ),
      GoRoute(
        path: newChat,
        name: 'new-chat',
        builder: (context, state) => const NewChatPage(),
      ),
      GoRoute(
        path: walletSend,
        name: 'wallet-send',
        builder: (context, state) {
          final walletId = state.uri.queryParameters['wallet_id'] ?? state.uri.queryParameters['id'] ?? '';
          final walletAddress = state.uri.queryParameters['wallet_address'] ?? state.uri.queryParameters['address'] ?? '';
          final balance = double.tryParse(
                state.uri.queryParameters['balance'] ?? '0') ??
              0.0;
          final recipient = state.uri.queryParameters['recipient'];
          return SendSolPage(
            walletId: walletId,
            walletAddress: walletAddress,
            balance: balance,
            initialRecipient: recipient,
          );
        },
      ),
      GoRoute(
        path: walletReceive,
        name: 'wallet-receive',
        builder: (context, state) {
          final walletAddress = state.uri.queryParameters['address'] ?? '';
          final walletLabel = state.uri.queryParameters['label'];
          return ReceiveSolPage(
            walletAddress: walletAddress,
            walletLabel: walletLabel,
          );
        },
      ),
      GoRoute(
        path: walletTransaction,
        name: 'wallet-transaction',
        builder: (context, state) {
          final transactionId = state.uri.queryParameters['id'] ?? '';
          final signature = state.uri.queryParameters['signature'] ?? '';
          return TransactionDetailPage(
            transactionId: transactionId,
            signature: signature,
          );
        },
      ),
      GoRoute(
        path: walletTransactions,
        name: 'wallet-transactions',
        builder: (context, state) {
          final walletId = state.uri.queryParameters['id'] ?? '';
          final walletAddress = state.uri.queryParameters['address'] ?? '';
          return TransactionHistoryPage(
            walletId: walletId,
            walletAddress: walletAddress,
          );
        },
      ),
      GoRoute(
        path: sendPayment,
        name: 'send-payment',
        builder: (context, state) {
          final conversationId = state.uri.queryParameters['conversation_id'] ?? '';
          final recipientId = state.uri.queryParameters['recipient_id'] ?? '';
          final recipientName = state.uri.queryParameters['recipient_name'] ?? '';
          return SendPaymentPage(
            conversationId: conversationId,
            recipientId: recipientId,
            recipientName: recipientName,
          );
        },
      ),
      GoRoute(
        path: paymentHistory,
        name: 'payment-history',
        builder: (context, state) {
          final conversationId = state.uri.queryParameters['conversation_id'];
          return PaymentHistoryPage(conversationId: conversationId);
        },
      ),
      GoRoute(
        path: groups,
        name: 'groups',
        builder: (context, state) => const GroupListPage(),
      ),
      GoRoute(
        path: createGroup,
        name: 'create-group',
        builder: (context, state) => const CreateGroupPage(),
      ),
      GoRoute(
        path: groupDetails,
        name: 'group-details',
        builder: (context, state) {
          final groupId = state.pathParameters['id'] ?? '';
          return GroupDetailsPage(groupId: groupId);
        },
      ),
      GoRoute(
        path: channels,
        name: 'channels',
        builder: (context, state) => const ChannelListPage(),
      ),
      GoRoute(
        path: createChannel,
        name: 'create-channel',
        builder: (context, state) => const CreateChannelPage(),
      ),
      GoRoute(
        path: privacySettings,
        name: 'privacy-settings',
        builder: (context, state) => const PrivacySettingsPage(),
      ),
      GoRoute(
        path: blockedUsers,
        name: 'blocked-users',
        builder: (context, state) => const BlockedUsersPage(),
      ),
      GoRoute(
        path: userProfile,
        name: 'user-profile',
        builder: (context, state) => const UserProfilePage(),
      ),
      GoRoute(
        path: editProfile,
        name: 'edit-profile',
        builder: (context, state) => const EditProfilePage(),
      ),
      GoRoute(
        path: notificationSettings,
        name: 'notification-settings',
        builder: (context, state) => const NotificationSettingsPage(),
      ),
      GoRoute(
        path: securitySettings,
        name: 'security-settings',
        builder: (context, state) => const SecuritySettingsPage(),
      ),
      GoRoute(
        path: referrals,
        name: 'referrals',
        builder: (context, state) => const ReferralPage(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
}
