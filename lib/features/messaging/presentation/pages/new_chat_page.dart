import 'package:flutter/material.dart';
import 'package:sotalk/core/widgets/app_button.dart';
import 'package:sotalk/core/widgets/app_card.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:compact_toast/compact_toast.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/adaptive/adaptive_text_field.dart';
import '../../../../core/widgets/invite_modal.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../../../../core/widgets/qr_scanner_page.dart';
import '../../../../injection.dart';
import '../../../../features/user/data/datasources/user_api.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../bloc/conversation_bloc.dart';

/// New Chat Page
/// Allows users to start a new chat by entering user ID or wallet address
class NewChatPage extends StatefulWidget {
  const NewChatPage({super.key});

  @override
  State<NewChatPage> createState() => _NewChatPageState();
}

class _NewChatPageState extends State<NewChatPage> {
  final _userIdController = TextEditingController();

  @override
  void dispose() {
    _userIdController.dispose();
    super.dispose();
  }

  /// Validate if string is a valid Solana address
  bool _isValidSolanaAddress(String address) {
    // Solana addresses are 32-44 characters, base58 encoded
    if (address.length < 32 || address.length > 44) return false;
    final base58Regex = RegExp(r'^[1-9A-HJ-NP-Za-km-z]+$');
    return base58Regex.hasMatch(address);
  }

  /// Open QR scanner to scan wallet address
  void _openQrScanner(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => QrScannerPage(
          title: 'Scan Wallet QR Code',
          hint: 'Point your camera at a Solana wallet QR code',
          validator: _isValidSolanaAddress,
          onScanned: (value) {
            // Auto-fill the text field with scanned address
            _userIdController.text = value;
            CompactToast.success(
              context,
              message: 'Wallet address scanned',
              duration: const Duration(seconds: 1),
            );
          },
        ),
      ),
    );
  }

  Future<void> _handleCreateChat(BuildContext context) async {
    final userId = _userIdController.text.trim();
    if (userId.isEmpty) {
      CompactToast.error(
        context,
        message: 'Please enter a user ID or wallet address',
      );
      return;
    }
    if (userId.length < 3) {
      CompactToast.error(
        context,
        message: 'Please enter a valid ID or address',
      );
      return;
    }

    // Check if it looks like a wallet address (40+ characters, alphanumeric)
    final bool looksLikeWallet =
        userId.length >= 32 && RegExp(r'^[A-Za-z0-9]+$').hasMatch(userId);

    if (looksLikeWallet) {
      // Check if wallet exists before creating conversation
      try {
        final userApi = getIt<UserApi>();
        final result = await userApi.checkWalletExists(userId);

        if (result['exists'] == true) {
          // Wallet exists, proceed with creating conversation
          if (context.mounted) {
            context.read<ConversationBloc>().add(
              CreateConversationEvent(userId),
            );
          }
        } else {
          // Wallet not found, show invite modal
          if (context.mounted) {
            _showInviteModal(context, userId);
          }
        }
      } catch (e) {
        if (context.mounted) {
          CompactToast.error(
            context,
            message: 'Failed to check wallet address',
          );
        }
      }
    } else {
      // Not a wallet address, assume it's a user ID
      context.read<ConversationBloc>().add(CreateConversationEvent(userId));
    }
  }

  void _showInviteModal(BuildContext context, String walletAddress) {
    showDialog(
      context: context,
      builder: (context) => InviteModal(
        walletAddress: walletAddress,
        onInvite: (email) async {
          final userApi = getIt<UserApi>();
          await userApi.sendInvitation(
            walletAddress: walletAddress,
            email: email,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ConversationBloc>(),
      child: BlocConsumer<ConversationBloc, ConversationState>(
        listener: (context, state) {
          if (state is ConversationCreated) {
            CompactToast.success(
              context,
              message: 'Chat created',
              duration: const Duration(seconds: 1),
            );
            // Navigate to chat page with conversation ID and recipient ID
            // Get current user ID from auth state
            final authState = context.read<AuthBloc>().state;
            String? currentUserId;
            if (authState is Authenticated) {
              currentUserId = authState.user.id;
            }

            // Get recipient ID from participants (filter out current user)
            final recipientId = state.conversation.participantIds.firstWhere(
              (id) => id != currentUserId,
              orElse: () => '',
            );

            context.go(
              '${AppRouter.chat}?id=${state.conversation.id}&recipient_id=$recipientId',
            );
          } else if (state is ConversationError) {
            CompactToast.error(context, message: state.message);
          }
        },
        builder: (context, state) {
          final isCreating = state is ConversationCreating;

          return AdaptiveScaffold(
            title: 'New Chat',
            leading: IconButton(
              icon: const AppSvgIcon(iconName: AppIcons.arrowBack, size: 20),
              onPressed: () => context.pop(),
            ),
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Instructions
                  AppCard(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          AppSvgIcon(
                            iconName: AppIcons.infoOutline,
                            size: 20,
                            color: Colors.blue,
                          ),
                          AppSpacing.gapH12,
                          Expanded(
                            child: Text(
                              'Enter the user ID or wallet address of the person you want to chat with',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AppSpacing.gapV24,

                  // Form
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AdaptiveTextField(
                        keyboardType: TextInputType.text,
                        controller: _userIdController,
                        placeholder: 'Enter user ID or wallet address',
                        label: 'User ID or Wallet Address',
                        enabled: !isCreating,
                        suffix: IconButton(
                          icon: Icon(Icons.qr_code_scanner_outlined),
                          onPressed: isCreating
                              ? null
                              : () => _openQrScanner(context),
                          tooltip: 'Scan QR Code',
                        ),
                      ),
                      AppSpacing.gapV24,

                      // Create Chat Button
                      AppButton(
                        onPressed: isCreating
                            ? null
                            : () => _handleCreateChat(context),
                        width: double.infinity,
                        child: Text(isCreating ? 'Creating...' : 'Start Chat'),
                      ),
                    ],
                  ),

                  AppSpacing.gapV32,

                  // Tips Section
                  Text(
                    'Tips',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  AppSpacing.gapV12,
                  _buildTipItem(
                    context,
                    iconName: AppIcons.wallet,
                    text: 'You can use Solana wallet addresses to find users',
                  ),
                  AppSpacing.gapV8,
                  _buildTipItem(
                    context,
                    iconName: AppIcons.tag,
                    text: 'User IDs are unique identifiers from the system',
                  ),
                  AppSpacing.gapV8,
                  _buildTipItem(
                    context,
                    iconName: AppIcons.chatBubble,
                    text:
                        'If a conversation already exists, you\'ll be taken to it',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTipItem(
    BuildContext context, {
    required String iconName,
    required String text,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSvgIcon(iconName: iconName, size: 16, color: Colors.grey),
        AppSpacing.gapH8,
        Expanded(
          child: Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey),
          ),
        ),
      ],
    );
  }
}
