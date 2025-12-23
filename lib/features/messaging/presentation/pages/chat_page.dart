import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sotalk/core/widgets/app_button.dart';
import 'package:compact_toast/compact_toast.dart';
import 'package:compact_dialog/compact_dialog.dart';
import 'package:sotalk/core/widgets/app_card.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/utils/last_seen_formatter.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/user_avatar_with_status.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../../../../injection.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/entities/message.dart';
import '../bloc/conversation_bloc.dart';
import '../bloc/messaging_bloc.dart';
import '../bloc/messaging_event.dart';
import '../bloc/messaging_state.dart';
import '../widgets/modern_message_input.dart';
import '../widgets/message_bubble.dart';
import '../widgets/hold_message_bubble.dart';
import '../widgets/swipe_to_reply.dart';
import '../widgets/pinned_messages_bar.dart';
import '../widgets/typing_indicator.dart';

/// Chat page - shows messages in a conversation
class ChatPage extends StatefulWidget {
  final String conversationId;
  final String recipientId;
  final String? recipientName;

  const ChatPage({
    super.key,
    required this.conversationId,
    required this.recipientId,
    this.recipientName,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;
  Message? _replyingToMessage;
  String? _currentUserId;
  late final MessagingBloc _messagingBloc;
  late final ConversationBloc _conversationBloc;

  @override
  void initState() {
    super.initState();
    _messagingBloc = getIt<MessagingBloc>();
    _conversationBloc = getIt<ConversationBloc>();
    _scrollController.addListener(_onScroll);
    _loadPinnedMessages();

    // Load conversations to get real-time online status
    _conversationBloc.add(LoadConversationsEvent());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _messagingBloc.close();
    _conversationBloc.close();
    super.dispose();
  }

  Future<void> _loadPinnedMessages() async {
    // Pinned messages are now loaded through LoadMessagesEvent
    // and are filtered by isPinned flag in the messages list
    // No need to load separately anymore
    print('📌 Pinned messages are loaded with regular messages');
  }

  void _scrollToMessage(String messageId, MessagingState state) {
    if (state is! MessagesLoaded) return;

    final messages = state.messages;
    final messageIndex = messages.indexWhere((m) => m.id == messageId);

    if (messageIndex == -1) {
      print('❌ Message not found in list: $messageId');
      if (mounted) {
        CompactToast.error(context, message: 'Message not found');
      }
      return;
    }

    print('📍 Scrolling to message at index: $messageIndex');

    // Calculate approximate position
    // Average message height ~80-100px, but we'll use itemExtent pattern
    final approximatePosition = messageIndex * 100.0;

    // Scroll to approximate position
    _scrollController.animateTo(
      approximatePosition,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );

    if (mounted) {
      CompactToast.success(context, message: 'Scrolled to pinned message');
    }
  }

  Future<void> _handleReaction(
    String messageId,
    String emoji,
    Message message,
  ) async {
    try {
      // Ensure we have current user ID
      if (_currentUserId == null) {
        final authState = context.read<AuthBloc>().state;
        if (authState is Authenticated) {
          _currentUserId = authState.user.id;
        } else {
          print('❌ Cannot react: User not authenticated');
          if (mounted) {
            CompactToast.error(context, message: 'Please log in to react');
          }
          return;
        }
      }

      // Get the latest message from BLoC state (not the stale one from ListView)
      final state = _messagingBloc.state;
      Message? latestMessage = message; // fallback to passed message

      if (state is MessagesLoaded) {
        final foundMessage = state.messages.firstWhere(
          (m) => m.id == messageId,
          orElse: () => message,
        );
        latestMessage = foundMessage;
      }

      // Check if user already reacted with this emoji
      final hasReacted =
          latestMessage.reactions != null &&
          latestMessage.reactions![emoji]?.contains(_currentUserId) == true;

      print(
        '🔍 Reaction tap: emoji=$emoji, hasReacted=$hasReacted, currentUserId=$_currentUserId',
      );
      print('🔍 Current reactions: ${latestMessage.reactions}');
      print(
        '🔍 Users who reacted with $emoji: ${latestMessage.reactions?[emoji]}',
      );

      if (hasReacted) {
        // Remove reaction via BLoC
        print('❌ Removing reaction: $emoji from message $messageId');
        _messagingBloc.add(
          RemoveReactionFromMessageEvent(messageId: messageId, emoji: emoji),
        );
      } else {
        // Add reaction via BLoC
        print('✅ Adding reaction: $emoji to message $messageId');
        _messagingBloc.add(
          AddReactionToMessageEvent(messageId: messageId, emoji: emoji),
        );
      }

      // WebSocket will send updates for real-time sync to all clients
    } catch (e) {
      print('❌ Failed to update reaction: $e');
      if (mounted) {
        CompactToast.error(
          context,
          message: 'Failed to update reaction: ${e.toString()}',
        );
      }
    }
  }

  Future<void> _handlePin(String messageId, bool isPinned) async {
    try {
      // Call appropriate BLoC event based on current pin status
      if (isPinned) {
        // Message is already pinned, so unpin it
        print('📌 Unpinning message via BLoC: $messageId');
        _messagingBloc.add(
          UnpinMessageEvent(
            messageId: messageId,
            conversationId: widget.conversationId,
          ),
        );

        if (mounted) {
          CompactToast.success(context, message: 'Message unpinned');
        }
      } else {
        // Message is not pinned, so pin it
        print('📌 Pinning message via BLoC: $messageId');
        _messagingBloc.add(
          PinMessageEvent(
            messageId: messageId,
            conversationId: widget.conversationId,
          ),
        );

        if (mounted) {
          CompactToast.success(context, message: 'Message pinned');
        }
      }

      // WebSocket will broadcast the update to all clients
    } catch (e) {
      print('❌ Pin/unpin failed: $e');
      if (mounted) {
        CompactToast.error(
          context,
          message: isPinned
              ? 'Failed to unpin message'
              : 'Failed to pin message',
        );
      }
    }
  }

  Future<void> _handleForward(String messageId) async {
    // TODO: Show conversation selector dialog
    CompactToast.info(context, message: 'Forward feature coming soon');
  }

  Future<void> _handleDelete(String messageId) async {
    final confirm = await CompactDialog.show<bool>(
      context: context,
      title: 'Delete Message',
      description: 'Are you sure you want to delete this message?',
      primaryButtonText: 'Delete',
      secondaryButtonText: 'Cancel',
      isDestructive: true,
      onPrimaryPressed: () => Navigator.pop(context, true),
      onSecondaryPressed: () => Navigator.pop(context, false),
    );

    if (confirm == true) {
      try {
        // Use BLoC event - it will handle API call and state update
        _messagingBloc.add(DeleteMessageEvent(messageId));
        if (mounted) {
          CompactToast.success(context, message: 'Message deleted');
        }
      } catch (e) {
        if (mounted) {
          CompactToast.error(context, message: 'Failed to delete message');
        }
      }
    }
  }

  Future<void> _handleEdit(String messageId) async {
    // Find the message in current state
    final state = _messagingBloc.state;
    if (state is! MessagesLoaded) return;

    final message = state.messages.firstWhere(
      (m) => m.id == messageId,
      orElse: () => throw Exception('Message not found'),
    );

    // Only allow editing own messages
    if (message.senderId != _currentUserId) {
      if (mounted) {
        CompactToast.error(
          context,
          message: 'You can only edit your own messages',
        );
      }
      return;
    }

    // Check if this is the user's last message
    // Find the index of this message
    final messageIndex = state.messages.indexWhere((m) => m.id == messageId);
    if (messageIndex == -1) return;

    // Check if there are any newer messages from the same user
    final hasNewerOwnMessage = state.messages
        .sublist(0, messageIndex)
        .any((m) => m.senderId == _currentUserId);

    if (hasNewerOwnMessage) {
      if (mounted) {
        CompactToast.error(
          context,
          message: 'You can only edit your last message',
        );
      }
      return;
    }

    // Show edit dialog
    final TextEditingController controller = TextEditingController(
      text: message.content,
    );

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Message'),
        content: TextField(
          controller: controller,
          maxLines: null,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Enter new message...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final newContent = controller.text.trim();
              if (newContent.isEmpty) {
                CompactToast.error(context, message: 'Message cannot be empty');
                return;
              }
              Navigator.pop(context, newContent);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    controller.dispose();

    // If user confirmed and content changed
    if (result != null && result != message.content) {
      try {
        print('✏️ Editing message via BLoC: $messageId');
        _messagingBloc.add(
          EditMessageEvent(messageId: messageId, newContent: result),
        );

        if (mounted) {
          CompactToast.success(context, message: 'Message edited');
        }
      } catch (e) {
        if (mounted) {
          CompactToast.error(context, message: 'Failed to edit message');
        }
      }
    }
  }

  void _handleReply(Message message) {
    setState(() {
      _replyingToMessage = message;
    });
  }

  void _cancelReply() {
    setState(() {
      _replyingToMessage = null;
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      if (!_isLoadingMore) {
        _loadMore();
      }
    }
  }

  void _loadMore() {
    if (!mounted) return;

    setState(() {
      _isLoadingMore = true;
    });

    // Use cached bloc and userId
    _messagingBloc.add(
      LoadMessagesEvent(
        conversationId: widget.conversationId,
        loadMore: true,
        currentUserId: _currentUserId,
      ),
    );
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    });
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Get current user ID for decryption logic and cache it
    String? currentUserId;
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      currentUserId = authState.user.id;
      _currentUserId = currentUserId; // Cache for scroll listener
    }

    // Load messages on first build
    if (_currentUserId != null && _messagingBloc.state is! MessagesLoaded) {
      _messagingBloc.add(
        LoadMessagesEvent(
          conversationId: widget.conversationId,
          currentUserId: currentUserId,
        ),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _messagingBloc),
        BlocProvider.value(value: _conversationBloc),
      ],
      child: Builder(
        builder: (context) => BlocListener<MessagingBloc, MessagingState>(
          listener: (context, state) {
            if (state is MessageSent || state is MessageReceived) {
              _scrollToBottom();
            }

            // Mark messages as read when loaded
            if (state is MessagesLoaded) {
              // Get current user ID
              String? currentUserId;
              final authState = context.read<AuthBloc>().state;
              if (authState is Authenticated) {
                currentUserId = authState.user.id;
              }

              // Get unread messages from other users
              final unreadMessageIds = state.messages
                  .where(
                    (m) =>
                        m.senderId != currentUserId &&
                        m.status != MessageStatus.read,
                  )
                  .map((m) => m.id)
                  .toList();

              // Mark as read if there are unread messages
              if (unreadMessageIds.isNotEmpty) {
                context.read<MessagingBloc>().add(
                  MarkAsReadEvent(
                    conversationId: widget.conversationId,
                    messageIds: unreadMessageIds,
                  ),
                );
              }
            }
          },
          child: AdaptiveScaffold(
            title: null, // Custom header built inside body
            bottomNavigationBar: ModernMessageInput(
              conversationId: widget.conversationId,
              replyToMessage: _replyingToMessage,
              onCancelReply: _cancelReply,
              onSendMessage: (content) {
                // Get current user ID from auth state
                String senderId = '';
                final authState = context.read<AuthBloc>().state;
                if (authState is Authenticated) {
                  senderId = authState.user.id;
                }

                context.read<MessagingBloc>().add(
                  SendMessageEvent(
                    conversationId: widget.conversationId,
                    recipientId: widget.recipientId,
                    senderId: senderId,
                    content: content,
                    replyToId: _replyingToMessage?.id,
                  ),
                );
              },
              onTypingChanged: (isTyping) {
                context.read<MessagingBloc>().add(
                  UserTypingEvent(
                    conversationId: widget.conversationId,
                    isTyping: isTyping,
                  ),
                );
              },
              placeholder: 'Message',
            ),
            body: Column(
              children: [
                // Custom AppBar Header
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: theme.colorScheme.outline.withValues(alpha: 0.1),
                        width: 0.5,
                      ),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      child: Row(
                        children: [
                          // Back button
                          AppIconButton(
                            icon: const AppSvgIcon(iconName: AppIcons.arrowBack, size: 22),
                            onPressed: () => context.pop(),
                          ),
                          const SizedBox(width: 4),
                          // Title with avatar and status
                          Expanded(
                            child: BlocBuilder<ConversationBloc, ConversationState>(
                              builder: (context, conversationState) {
                                // Get recipient's online status and privacy settings from ConversationBloc
                                bool isOnline = false;
                                Participant? recipient;

                                if (conversationState is ConversationsLoaded) {
                                  final conversation = conversationState.conversations
                                      .firstWhere(
                                        (c) => c.id == widget.conversationId,
                                        orElse: () => conversationState.conversations.first,
                                      );
                                  recipient = conversation.participants.firstWhere(
                                    (p) => p.id == widget.recipientId,
                                    orElse: () => conversation.participants.first,
                                  );
                                  isOnline = recipient.isOnline;
                                }

                                // Only show avatar if privacy allows
                                final canSeeAvatar = recipient?.canSeeAvatar ?? true;
                                final avatarUrl = canSeeAvatar ? recipient?.avatar : null;

                                return Row(
                                  children: [
                                    // Avatar with real-time online status (respects privacy)
                                    UserAvatarWithStatusCompact(
                                      username: widget.recipientName ?? 'Unknown',
                                      avatarUrl: avatarUrl,
                                      isOnline: isOnline,
                                      size: 36,
                                    ),
                                    AppSpacing.gapH12,
                                    // Title and status
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            widget.recipientName ?? 'Unknown',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          BlocBuilder<MessagingBloc, MessagingState>(
                                            builder: (context, state) {
                                              // Show "typing..." if anyone is typing
                                              if (state is MessagesLoaded &&
                                                  state.typingUsers.isNotEmpty) {
                                                return Row(
                                                  children: [
                                                    AppSvgIcon(
                                                      iconName: AppIcons.edit,
                                                      size: 10,
                                                      color:
                                                          theme.colorScheme.onSurfaceVariant,
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      'typing...',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        fontStyle: FontStyle.italic,
                                                        color: theme
                                                            .colorScheme
                                                            .onSurfaceVariant,
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              }

                                              // Debug: Check recipient data
                                              if (recipient != null) {
                                                print('📱 Recipient data:');
                                                print('   - isOnline: ${recipient.isOnline}');
                                                print('   - lastSeen: ${recipient.lastSeen}');
                                                print(
                                                  '   - canSeeLastSeen: ${recipient.canSeeLastSeen}',
                                                );
                                              }

                                              // Show online status or last seen
                                              if (isOnline) {
                                                return Text(
                                                  'online',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: const Color(0xFF4CAF50),
                                                  ),
                                                );
                                              } else {
                                                // Show last seen if privacy allows and data exists
                                                if (recipient != null &&
                                                    recipient.canSeeLastSeen &&
                                                    recipient.lastSeen != null) {
                                                  print(
                                                    '✅ Showing last seen: ${recipient.lastSeen}',
                                                  );
                                                  return Text(
                                                    LastSeenFormatter.formatShort(
                                                      recipient.lastSeen!,
                                                    ),
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color:
                                                          theme.colorScheme.onSurfaceVariant,
                                                    ),
                                                  );
                                                } else {
                                                  // Privacy hidden or no last seen data
                                                  print(
                                                    '❌ No last seen data - recipient: ${recipient != null}, canSee: ${recipient?.canSeeLastSeen}, lastSeen: ${recipient?.lastSeen}',
                                                  );
                                                  return Text(
                                                    'offline',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color:
                                                          theme.colorScheme.onSurfaceVariant,
                                                    ),
                                                  );
                                                }
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          // Actions
                          AppIconButton(
                            icon: const AppSvgIcon(iconName: AppIcons.payments, size: 20),
                            onPressed: () {
                              // TODO: Get recipient info from conversation
                              context.push(
                                '/payment/send?conversation_id=${widget.conversationId}&recipient_id=test-recipient&recipient_name=User',
                              );
                            },
                          ),
                          AppIconButton(
                            icon: const AppSvgIcon(iconName: AppIcons.moreVert, size: 20),
                            onPressed: () {
                              // TODO: Show chat options menu
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Pinned messages bar - below AppBar (at top)
                // Separate BlocBuilder to avoid rebuilding when scrolling
                BlocBuilder<MessagingBloc, MessagingState>(
                  buildWhen: (previous, current) {
                    // Only rebuild if pinned messages actually changed
                    if (previous is MessagesLoaded &&
                        current is MessagesLoaded) {
                      // Get current user ID to check which messages are pinned by them
                      String? currentUserId;
                      final authState = context.read<AuthBloc>().state;
                      if (authState is Authenticated) {
                        currentUserId = authState.user.id;
                      }

                      if (currentUserId == null) return true;

                      final prevPinned = previous.messages
                          .where(
                            (m) =>
                                m.pinnedBy != null &&
                                m.pinnedBy!.contains(currentUserId),
                          )
                          .toList();
                      final currPinned = current.messages
                          .where(
                            (m) =>
                                m.pinnedBy != null &&
                                m.pinnedBy!.contains(currentUserId),
                          )
                          .toList();

                      print(
                        '🔄 buildWhen: prevPinned=${prevPinned.length}, currPinned=${currPinned.length}',
                      );
                      return prevPinned.length != currPinned.length ||
                          !_pinnedMessagesEqual(prevPinned, currPinned);
                    }
                    return true;
                  },
                  builder: (context, state) {
                    if (state is! MessagesLoaded)
                      return const SizedBox.shrink();

                    // Get current user ID
                    String? currentUserId;
                    final authState = context.read<AuthBloc>().state;
                    if (authState is Authenticated) {
                      currentUserId = authState.user.id;
                    }

                    // Show only messages pinned by the current user
                    final pinnedMessages = state.messages.where((m) {
                      print(
                        '📌 Message ${m.id}: pinnedBy=${m.pinnedBy}, currentUserId=$currentUserId',
                      );
                      return currentUserId != null &&
                          m.pinnedBy != null &&
                          m.pinnedBy!.contains(currentUserId);
                    }).toList();

                    if (pinnedMessages.isEmpty) return const SizedBox.shrink();

                    print(
                      '📌 Rendering PinnedMessagesBar with ${pinnedMessages.length} pinned messages',
                    );

                    // Build sender names map (both current user and recipient)
                    final senderNames = <String, String>{
                      widget.recipientId: widget.recipientName ?? 'Unknown',
                      if (currentUserId != null) currentUserId: 'You',
                    };

                    return PinnedMessagesBar(
                      pinnedMessages: pinnedMessages,
                      onMessageTap: (message) {
                        _scrollToMessage(message.id, state);
                      },
                      onUnpinMessage: (message) async {
                        try {
                          // Use BLoC event - WebSocket will handle the update
                          _messagingBloc.add(
                            UnpinMessageEvent(
                              messageId: message.id,
                              conversationId: widget.conversationId,
                            ),
                          );

                          if (mounted) {
                            CompactToast.success(
                              context,
                              message: 'Message unpinned',
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            CompactToast.error(
                              context,
                              message: 'Failed to unpin message',
                            );
                          }
                        }
                      },
                      onUnpinAll: () async {
                        try {
                          // Use BLoC events for all pinned messages
                          for (final message in pinnedMessages) {
                            _messagingBloc.add(
                              UnpinMessageEvent(
                                messageId: message.id,
                                conversationId: widget.conversationId,
                              ),
                            );
                          }

                          if (mounted) {
                            CompactToast.success(
                              context,
                              message: 'All messages unpinned',
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            CompactToast.error(
                              context,
                              message: 'Failed to unpin messages',
                            );
                          }
                        }
                      },
                      senderNames: senderNames,
                    );
                  },
                ),
                // Message list - separate BlocBuilder
                Expanded(
                  child: BlocBuilder<MessagingBloc, MessagingState>(
                    builder: (context, state) {
                      if (state is MessagingLoading) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 40,
                                height: 40,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        AppColors.solanaPurple,
                                      ),
                                ),
                              ),
                              AppSpacing.gapV16,
                              Text(
                                'Loading messages...',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      if (state is MessagingError) {
                        return Center(
                          child: Padding(
                            padding: AppSpacing.paddingH24,
                            child: AppCard(
                              padding: AppSpacing.paddingH24,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: AppSpacing.paddingH12,
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.error.withValues(
                                        alpha: 0.1,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: AppSvgIcon(
                                      iconName: AppIcons.errorOutline,
                                      size: 32,
                                      color: theme.colorScheme.error,
                                    ),
                                  ),
                                  AppSpacing.gapV16,
                                  Text(
                                    'Failed to load messages',
                                    style: theme.textTheme.headlineSmall,
                                  ),
                                  AppSpacing.gapV8,
                                  Text(
                                    state.message,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  AppSpacing.gapV24,
                                  AppButton(
                                    icon: AppIcons.refresh,
                                    text: 'Retry',
                                    onPressed: () {
                                      // Get current user ID
                                      String? currentUserId;
                                      final authState = context
                                          .read<AuthBloc>()
                                          .state;
                                      if (authState is Authenticated) {
                                        currentUserId = authState.user.id;
                                      }

                                      context.read<MessagingBloc>().add(
                                        LoadMessagesEvent(
                                          conversationId: widget.conversationId,
                                          currentUserId: currentUserId,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }

                      List<Message> messages = [];
                      bool hasMore = false;

                      if (state is MessagesLoaded) {
                        messages = state.messages;
                        hasMore = state.hasMore;
                      } else if (state is SendingMessage) {
                        messages = state.messages;
                      } else if (state is MessageSent) {
                        messages = state.messages;
                      } else if (state is MessageReceived) {
                        messages = state.messages;
                      }

                      if (messages.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: AppSpacing.paddingH24,
                                decoration: BoxDecoration(
                                  color:
                                      theme.colorScheme.surfaceContainerHighest,
                                  shape: BoxShape.circle,
                                ),
                                child: AppSvgIcon(
                                  iconName: AppIcons.chatBubble,
                                  size: 48,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              AppSpacing.gapV24,
                              Text(
                                'No messages yet',
                                style: theme.textTheme.headlineMedium,
                              ),
                              AppSpacing.gapV8,
                              Text(
                                'Send a message to start the conversation',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      }

                      return Column(
                        children: [
                          if (_isLoadingMore && hasMore)
                            const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(),
                            ),
                          Expanded(
                            child: ListView.builder(
                              controller: _scrollController,
                              reverse: true,
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                              ),
                              itemCount: messages.length,
                              itemBuilder: (context, index) {
                                final message = messages[index];

                                // Get current user ID from auth state
                                String? currentUserId;
                                final authState = context
                                    .read<AuthBloc>()
                                    .state;
                                if (authState is Authenticated) {
                                  currentUserId = authState.user.id;
                                }

                                // Check if message is from current user
                                final isMe = message.senderId == currentUserId;

                                // Check if this is the user's last message
                                // Messages are in reverse order (newest first)
                                // So we check if there are any newer messages (lower index) from the same user
                                bool isLastOwnMessage = false;
                                if (isMe && currentUserId != null) {
                                  isLastOwnMessage = !messages
                                      .sublist(0, index)
                                      .any((m) => m.senderId == currentUserId);
                                }

                                // Show date divider if needed
                                bool showDateDivider = false;
                                if (index < messages.length - 1) {
                                  final nextMessage = messages[index + 1];
                                  if (!_isSameDay(
                                    message.createdAt,
                                    nextMessage.createdAt,
                                  )) {
                                    showDateDivider = true;
                                  }
                                } else {
                                  showDateDivider = true;
                                }

                                return Column(
                                  children: [
                                    if (showDateDivider)
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        child: Center(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: theme
                                                  .colorScheme
                                                  .surfaceContainerHighest
                                                  .withOpacity(0.6),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: theme
                                                      .colorScheme
                                                      .outline
                                                      .withOpacity(0.1),
                                                  blurRadius: 4,
                                                  offset: const Offset(0, 1),
                                                ),
                                              ],
                                            ),
                                            child: Text(
                                              _formatDate(message.createdAt),
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    // Swipe to reply + Hold menu + Message bubble
                                    SwipeToReply(
                                      isMe: isMe,
                                      onReply: () => _handleReply(message),
                                      child: HoldMessageBubble(
                                        message: message,
                                        isMe: isMe,
                                        isLastOwnMessage: isLastOwnMessage,
                                        onReply: () => _handleReply(message),
                                        onReact: (emoji) => _handleReaction(
                                          message.id,
                                          emoji,
                                          message,
                                        ),
                                        onPin: () => _handlePin(
                                          message.id,
                                          message.isPinned,
                                        ),
                                        onForward: () =>
                                            _handleForward(message.id),
                                        onDelete: () =>
                                            _handleDelete(message.id),
                                        onEdit: () => _handleEdit(message.id),
                                        onCopy: () {
                                          Clipboard.setData(
                                            ClipboardData(
                                              text: message.content,
                                            ),
                                          );
                                          CompactToast.success(
                                            context,
                                            message: 'Copied to clipboard',
                                          );
                                        },
                                        child: MessageBubble(
                                          message: message,
                                          isMe: isMe,
                                          previousMessage:
                                              index < messages.length - 1
                                              ? messages[index + 1]
                                              : null,
                                          nextMessage: index > 0
                                              ? messages[index - 1]
                                              : null,
                                          isGroupChat: false,
                                          senderName: isMe
                                              ? null
                                              : widget.recipientName,
                                          onReplyTap: () {
                                            // TODO: Scroll to replied message
                                            CompactToast.info(
                                              context,
                                              message:
                                                  'Jump to message coming soon',
                                            );
                                          },
                                          onReactionTap: (emoji) {
                                            // User tapped an existing reaction emoji - toggle it (add/remove)
                                            _handleReaction(
                                              message.id,
                                              emoji,
                                              message,
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          BlocBuilder<MessagingBloc, MessagingState>(
                            builder: (context, state) {
                              // Show typing indicator if anyone is typing
                              if (state is MessagesLoaded &&
                                  state.typingUsers.isNotEmpty) {
                                return const Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: TypingIndicator(),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(date.year, date.month, date.day);
    final difference = today.difference(messageDate).inDays;

    if (messageDate == today) {
      return 'Today';
    } else if (messageDate == yesterday) {
      return 'Yesterday';
    } else if (difference < 7) {
      // Show day name for last 7 days (e.g., "Monday")
      return DateFormat('EEEE').format(date);
    } else if (date.year == now.year) {
      // Show month and day for current year (e.g., "Jan 15")
      return DateFormat('MMM d').format(date);
    } else {
      // Show full date for older messages (e.g., "Jan 15, 2024")
      return DateFormat('MMM d, yyyy').format(date);
    }
  }

  /// Check if two lists of pinned messages are equal
  /// Used by buildWhen to prevent unnecessary rebuilds
  bool _pinnedMessagesEqual(List<Message> prev, List<Message> curr) {
    if (prev.length != curr.length) return false;

    // Check if all message IDs match
    final prevIds = prev.map((m) => m.id).toSet();
    final currIds = curr.map((m) => m.id).toSet();

    return prevIds.difference(currIds).isEmpty &&
        currIds.difference(prevIds).isEmpty;
  }
}
