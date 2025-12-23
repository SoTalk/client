import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:sotalk/core/widgets/app_empty_state.dart';
import 'package:sotalk/features/messaging/domain/entities/conversation.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_gestures.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/user_avatar_with_status.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../../../../injection.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../bloc/conversation_bloc.dart';
import '../widgets/conversation_tile_shimmer.dart';

/// Conversations page - WhatsApp style with tabs
class ConversationsPage extends StatelessWidget {
  const ConversationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ConversationBloc>()..add(LoadConversationsEvent()),
      child: const _ConversationsView(),
    );
  }
}

class _ConversationsView extends StatefulWidget {
  const _ConversationsView();

  @override
  State<_ConversationsView> createState() => _ConversationsViewState();
}

class _ConversationsViewState extends State<_ConversationsView>
    with WidgetsBindingObserver, AutomaticKeepAliveClientMixin {
  int _selectedTab = 0;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Refresh conversations when app comes to foreground or resumed
    if (state == AppLifecycleState.resumed ||
        state == AppLifecycleState.inactive) {
      // Delay a bit to let navigation complete
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          context.read<ConversationBloc>().add(LoadConversationsEvent());
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final theme = Theme.of(context);

    return AdaptiveScaffold(
      title: 'Chats',
      actions: [
        AppIconButton(
          icon: const AppSvgIcon(iconName: AppIcons.search, size: 22),
          onPressed: () {
            // TODO: Search
          },
        ),
        AppIconButton(
          icon: const AppSvgIcon(iconName: AppIcons.add, size: 22),
          onPressed: () {
            context.push(AppRouter.newChat);
          },
        ),
      ],
      floatingActionButton: _selectedTab == 1
          ? FloatingActionButton.extended(
              onPressed: () => context.push(AppRouter.createGroup),
              backgroundColor: AppColors.solanaPurple,
              icon: const AppSvgIcon(
                iconName: AppIcons.add,
                size: 20,
                color: Colors.white,
              ),
              label: const Text(
                'New Group',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
      body: Column(
        children: [
          // Custom tab bar with ShadCN style
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  AppGestures(
                    onTap: () => setState(() => _selectedTab = 0),
                    child: AppBadge.tab(
                      text: 'All',
                      isSelected: _selectedTab == 0,
                      selectedColor: AppColors.solanaPurple,
                      unselectedColor: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                  AppGestures(
                    onTap: () => setState(() => _selectedTab = 1),
                    child: AppBadge.tab(
                      text: 'Groups',
                      isSelected: _selectedTab == 1,
                      selectedColor: AppColors.solanaPurple,
                      unselectedColor: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                  AppGestures(
                    onTap: () => setState(() => _selectedTab = 2),
                    child: AppBadge.tab(
                      text: 'Favorite',
                      isSelected: _selectedTab == 2,
                      selectedColor: AppColors.solanaPurple,
                      unselectedColor: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                  AppGestures(
                    onTap: () => setState(() => _selectedTab = 3),
                    child: AppBadge.tab(
                      text: 'Archived',
                      isSelected: _selectedTab == 3,
                      selectedColor: AppColors.solanaPurple,
                      unselectedColor: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Tab content
          Expanded(
            child: _selectedTab == 0
                ? const _AllConversationsTab()
                : _selectedTab == 1
                ? const _GroupsTab()
                : _selectedTab == 2
                ? const _FavoriteTab()
                : const _ArchivedTab(),
          ),
        ],
      ),
    );
  }
}

class _AllConversationsTab extends StatelessWidget {
  const _AllConversationsTab();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<ConversationBloc, ConversationState>(
      builder: (context, state) {
        if (state is ConversationLoading) {
          return ListView.separated(
            itemCount: 8,
            separatorBuilder: (context, index) =>
                Divider(height: 1, indent: 72),
            itemBuilder: (context, index) => const ConversationTileShimmer(),
          );
        }

        if (state is ConversationError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppSvgIcon(
                  iconName: AppIcons.errorOutline,
                  size: 48,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text('Failed to load conversations'),
                const SizedBox(height: 8),
                Text(state.message, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                TextButton.icon(
                  onPressed: () {
                    context.read<ConversationBloc>().add(
                      RefreshConversationsEvent(),
                    );
                  },
                  icon: const AppSvgIcon(iconName: AppIcons.refresh, size: 16),
                  label: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (state is ConversationsLoaded) {
          // Filter out archived conversations for "All" tab
          final activeConversations = state.conversations
              .where((conv) => !(conv.isArchived ?? false))
              .toList();

          if (activeConversations.isEmpty) {
            return const AppEmptyState(
              icon: AppIcons.chatBubble,
              title: 'No conversations yet',
              description: 'Start a new conversation to get started',
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<ConversationBloc>().add(RefreshConversationsEvent());
            },
            color: AppColors.solanaPurple,
            child: ListView.separated(
              itemCount: activeConversations.length,
              separatorBuilder: (context, index) =>
                  Divider(height: 1, indent: 72),
              itemBuilder: (context, index) {
                final conversation = activeConversations[index];
                return _ConversationTile(conversation: conversation);
              },
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

/// Groups tab widget
class _GroupsTab extends StatelessWidget {
  const _GroupsTab();

  @override
  Widget build(BuildContext context) {
    // For now, reuse the group list page logic
    // In the future, this can show filtered group conversations
    return BlocBuilder<ConversationBloc, ConversationState>(
      builder: (context, state) {
        if (state is ConversationLoading) {
          return ListView.separated(
            itemCount: 6,
            separatorBuilder: (context, index) =>
                Divider(height: 1, indent: 72),
            itemBuilder: (context, index) => const ConversationTileShimmer(),
          );
        }

        if (state is ConversationsLoaded) {
          // Filter only group conversations that are not archived
          final groupConversations = state.conversations
              .where((conv) => conv.type == ConversationType.group && !(conv.isArchived ?? false))
              .toList();

          if (groupConversations.isEmpty) {
            return AppEmptyState(
              icon: AppIcons.group,
              title: 'No groups yet',
              description: 'Create or join a group to get started',
              actionLabel: 'Create Group',
              onAction: () => context.push(AppRouter.createGroup),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<ConversationBloc>().add(RefreshConversationsEvent());
            },
            color: AppColors.solanaPurple,
            child: ListView.separated(
              itemCount: groupConversations.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                indent: 72,
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.5),
              ),
              itemBuilder: (context, index) {
                final conversation = groupConversations[index];
                return _ConversationTile(conversation: conversation);
              },
            ),
          );
        }

        return AppEmptyState(
          icon: AppIcons.group,
          title: 'No groups yet',
          description: 'Create or join a group to get started',
          actionLabel: 'Create Group',
          onAction: () => context.push(AppRouter.createGroup),
        );
      },
    );
  }
}

/// Favorite tab widget
class _FavoriteTab extends StatelessWidget {
  const _FavoriteTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConversationBloc, ConversationState>(
      builder: (context, state) {
        if (state is ConversationLoading) {
          return ListView.separated(
            itemCount: 6,
            separatorBuilder: (context, index) =>
                Divider(height: 1, indent: 72),
            itemBuilder: (context, index) => const ConversationTileShimmer(),
          );
        }

        if (state is ConversationsLoaded) {
          // Filter only favorite conversations that are not archived
          final favoriteConversations = state.conversations
              .where((conv) => (conv.isFavorite ?? false) && !(conv.isArchived ?? false))
              .toList();

          if (favoriteConversations.isEmpty) {
            return AppEmptyState(
              icon: AppIcons.heart,
              title: 'No favorites yet',
              description: 'Mark conversations as favorite to see them here',
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<ConversationBloc>().add(RefreshConversationsEvent());
            },
            color: AppColors.solanaPurple,
            child: ListView.separated(
              itemCount: favoriteConversations.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                indent: 72,
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.5),
              ),
              itemBuilder: (context, index) {
                final conversation = favoriteConversations[index];
                return _ConversationTile(conversation: conversation);
              },
            ),
          );
        }

        return AppEmptyState(
          icon: AppIcons.heart,
          title: 'No favorites yet',
          description: 'Mark conversations as favorite to see them here',
        );
      },
    );
  }
}

/// Archived tab widget
class _ArchivedTab extends StatelessWidget {
  const _ArchivedTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConversationBloc, ConversationState>(
      builder: (context, state) {
        if (state is ConversationLoading) {
          return ListView.separated(
            itemCount: 6,
            separatorBuilder: (context, index) =>
                Divider(height: 1, indent: 72),
            itemBuilder: (context, index) => const ConversationTileShimmer(),
          );
        }

        if (state is ConversationsLoaded) {
          // Filter only archived conversations
          final archivedConversations = state.conversations
              .where((conv) => conv.isArchived)
              .toList();

          if (archivedConversations.isEmpty) {
            return const AppEmptyState(
              icon: AppIcons.file,
              title: 'No archived conversations',
              description: 'Archived conversations will appear here',
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<ConversationBloc>().add(RefreshConversationsEvent());
            },
            color: AppColors.solanaPurple,
            child: ListView.separated(
              itemCount: archivedConversations.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                indent: 72,
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.5),
              ),
              itemBuilder: (context, index) {
                final conversation = archivedConversations[index];
                return _ConversationTile(conversation: conversation);
              },
            ),
          );
        }

        return const AppEmptyState(
          icon: AppIcons.file,
          title: 'No archived conversations',
          description: 'Archived conversations will appear here',
        );
      },
    );
  }
}

/// Conversation tile widget - WhatsApp style
class _ConversationTile extends StatelessWidget {
  final dynamic conversation;

  const _ConversationTile({required this.conversation});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasUnread = conversation.unreadCount > 0;

    // Determine display name and avatar based on conversation type
    String displayName;
    String? avatarUrl;
    String recipientId = '';
    bool isGroup = conversation.type == ConversationType.group;

    if (isGroup) {
      // For groups, use group name and avatar
      displayName = conversation.groupName ?? 'Unnamed Group';
      avatarUrl = conversation.groupAvatar;
    } else {
      // For direct messages, get recipient from participants
      final authState = context.read<AuthBloc>().state;
      String? currentUserId;
      if (authState is Authenticated) {
        currentUserId = authState.user.id;
      }

      Participant? recipient;
      try {
        recipient = conversation.participants?.firstWhere(
          (p) => p.id != currentUserId,
        );
      } catch (e) {
        recipient = null;
      }

      displayName = recipient?.username ?? 'Unknown';
      avatarUrl = recipient?.avatar;
      recipientId = recipient?.id ?? '';
    }

    final isFavorite = conversation.isFavorite ?? false;
    final isArchived = conversation.isArchived ?? false;

    return Slidable(
      key: ValueKey(conversation.id),
      // Left side actions (swipe right from left edge)
      startActionPane: ActionPane(
        motion: const StretchMotion(),
        extentRatio: 0.5,
        children: [
          // Archive/Unarchive action
          SlidableAction(
            onPressed: (context) {
              final conversationBloc = context.read<ConversationBloc>();

              if (isArchived) {
                // Unarchive conversation
                conversationBloc.add(
                  UnarchiveConversationEvent(conversation.id),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Conversation unarchived')),
                );
              } else {
                // Archive conversation
                conversationBloc.add(
                  ArchiveConversationEvent(conversation.id),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Conversation archived')),
                );
              }
            },
            backgroundColor: isArchived ? AppColors.solanaPurple : AppColors.solanaGreen,
            foregroundColor: Colors.white,
            icon: isArchived ? Icons.unarchive_outlined : Icons.archive_outlined,
            spacing: 4,
            borderRadius: BorderRadius.zero,
          ),
          // Favorite/Unfavorite action
          SlidableAction(
            onPressed: (context) {
              final conversationBloc = context.read<ConversationBloc>();

              if (isFavorite) {
                // Remove from favorites
                conversationBloc.add(
                  UnfavoriteConversationEvent(conversation.id),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Removed from favorites')),
                );
              } else {
                // Add to favorites
                conversationBloc.add(
                  FavoriteConversationEvent(conversation.id),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Added to favorites')),
                );
              }
            },
            backgroundColor: isFavorite ? Colors.orange : AppColors.solanaPurple,
            foregroundColor: Colors.white,
            icon: isFavorite ? Icons.favorite : Icons.favorite_border,
            spacing: 4,
            borderRadius: BorderRadius.zero,
          ),
        ],
      ),
      // Right side actions (swipe left from right edge)
      endActionPane: ActionPane(
        motion: const StretchMotion(),
        extentRatio: 0.3,
        children: [
          SlidableAction(
            onPressed: (context) {
              // Capture bloc reference before showing dialog
              final conversationBloc = context.read<ConversationBloc>();

              // Show delete confirmation dialog
              showDialog(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Delete Conversation'),
                  content: Text(
                    isGroup
                        ? 'Are you sure you want to delete this group? This action cannot be undone.'
                        : 'Are you sure you want to delete this conversation? This action cannot be undone.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        // Use captured bloc reference
                        conversationBloc.add(
                              DeleteConversationEvent(conversation.id),
                            );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Conversation deleted'),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
            },
            flex: 1,
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete_outline,
            spacing: 4,
            borderRadius: BorderRadius.zero,
          ),
        ],
      ),
      child: AppGestures(
        onTap: () {
          if (isGroup) {
            // Navigate to group details
            context.push('/groups/${conversation.groupId}');
          } else {
            // Navigate to direct chat
            context.push(
              '/chat?id=${conversation.id}&recipient_id=$recipientId&recipient_name=${Uri.encodeComponent(displayName)}',
            );
          }
        },
        child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.3),
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            // Avatar with online status indicator (or group icon)
            if (isGroup)
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: AppColors.solanaGradient,
                  shape: BoxShape.circle,
                ),
                child: avatarUrl != null
                    ? CircleAvatar(
                        radius: 26,
                        backgroundImage: CachedNetworkImageProvider(avatarUrl),
                      )
                    : const Center(
                        child: AppSvgIcon(
                          iconName: AppIcons.users,
                          size: 24,
                          color: Colors.white,
                        ),
                      ),
              )
            else
              UserAvatarWithStatusCompact(
                username: displayName,
                avatarUrl: avatarUrl,
                isOnline: conversation.participants
                        ?.firstWhere((p) => p.id == recipientId,
                            orElse: () => conversation.participants!.first)
                        .isOnline ??
                    false,
                size: 52,
              ),
            const SizedBox(width: 14),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Name and time row
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: hasUnread
                                ? FontWeight.w700
                                : FontWeight.w600,
                            fontSize: 16.5,
                            letterSpacing: -0.2,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      if (conversation.lastMessageAt != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          _formatTime(conversation.lastMessageAt!),
                          style: TextStyle(
                            fontSize: 13,
                            color: hasUnread
                                ? AppColors.solanaPurple
                                : theme.colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.7),
                            fontWeight: hasUnread
                                ? FontWeight.w600
                                : FontWeight.w400,
                            letterSpacing: -0.1,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Last message and unread badge row
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _getLastMessagePreview(conversation.lastMessage),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5,
                            height: 1.3,
                            fontWeight: hasUnread
                                ? FontWeight.w500
                                : FontWeight.w400,
                            color: hasUnread
                                ? theme.colorScheme.onSurface.withValues(alpha: 0.85)
                                : theme.colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.8),
                            letterSpacing: -0.1,
                          ),
                        ),
                      ),
                      if (hasUnread) ...[
                        const SizedBox(width: 8),
                        Container(
                          constraints: const BoxConstraints(minWidth: 20),
                          decoration: BoxDecoration(
                            gradient: AppColors.solanaGradient,
                            borderRadius: BorderRadius.circular(11),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.solanaPurple.withValues(alpha: 0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: AppBadge(
                            padding: EdgeInsets.symmetric(
                              horizontal: conversation.unreadCount > 9
                                  ? 6
                                  : 5.5,
                              vertical: 3,
                            ),
                            borderRadius: 11,
                            backgroundColor: Colors.transparent,
                            child: Text(
                              conversation.unreadCount > 99
                                  ? '99+'
                                  : '${conversation.unreadCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                                letterSpacing: -0.2,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    final difference = today.difference(messageDate).inDays;

    if (difference == 0) {
      // Today - show time (12-hour format)
      final hour = dateTime.hour > 12
          ? dateTime.hour - 12
          : (dateTime.hour == 0 ? 12 : dateTime.hour);
      final minute = dateTime.minute.toString().padLeft(2, '0');
      final period = dateTime.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$minute $period';
    } else if (difference == 1) {
      return 'Yesterday';
    } else if (difference < 7) {
      // This week - show day name
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[dateTime.weekday - 1];
    } else if (dateTime.year == now.year) {
      // This year - show date without year
      return '${dateTime.day}/${dateTime.month}';
    } else {
      // Older - show date with year
      return '${dateTime.day}/${dateTime.month}/${dateTime.year.toString().substring(2)}';
    }
  }

  String _getLastMessagePreview(dynamic lastMessage) {
    if (lastMessage == null) {
      return 'No messages yet';
    }

    // Get plain text content
    final content = lastMessage.content as String?;
    if (content == null || content.isEmpty) {
      return 'No messages yet';
    }

    return content;
  }
}
