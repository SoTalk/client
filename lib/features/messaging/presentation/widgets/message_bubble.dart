import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/message.dart';
import 'bubble_clipper.dart';

/// Modern, professional WhatsApp/Telegram-style message bubble
/// Features: Pinned headers, reply previews, floating reactions, smooth animations
class MessageBubble extends StatefulWidget {
  final Message message;
  final bool isMe;
  final Message? previousMessage;
  final Message? nextMessage;
  final bool isGroupChat;
  final bool isHighlighted;
  final String? senderName;
  final String? senderAvatar;
  final VoidCallback? onReplyTap;
  final Function(String emoji)? onReactionTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onTap;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.previousMessage,
    this.nextMessage,
    this.isGroupChat = false,
    this.isHighlighted = false,
    this.senderName,
    this.senderAvatar,
    this.onReplyTap,
    this.onReactionTap,
    this.onLongPress,
    this.onTap,
  });

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _highlightController;
  late Animation<double> _highlightAnimation;

  @override
  void initState() {
    super.initState();
    _highlightController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _highlightAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _highlightController, curve: Curves.easeInOut),
    );

    if (widget.isHighlighted) {
      _highlightController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(MessageBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isHighlighted && !oldWidget.isHighlighted) {
      _highlightController.repeat(reverse: true);
    } else if (!widget.isHighlighted && oldWidget.isHighlighted) {
      _highlightController.stop();
      _highlightController.reset();
    }
  }

  @override
  void dispose() {
    _highlightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showAvatar =
        widget.isGroupChat &&
        !widget.isMe &&
        (widget.nextMessage?.senderId != widget.message.senderId);

    return GestureDetector(
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: Container(
        margin: EdgeInsets.only(
          left: widget.isMe ? 64 : (widget.isGroupChat ? 18 : 15),
          right: widget.isMe ? 15 : 64,
          bottom:
              widget.message.reactions != null &&
                  widget.message.reactions!.isNotEmpty
              ? 20
              : _getBottomMargin(),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Row(
              mainAxisAlignment: widget.isMe
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Avatar for group chats
                if (widget.isGroupChat && !widget.isMe)
                  Padding(
                    padding: const EdgeInsets.only(right: 8, bottom: 4),
                    child: showAvatar
                        ? CircleAvatar(
                            radius: 16,
                            backgroundColor:
                                theme.colorScheme.surfaceContainerHighest,
                            backgroundImage: widget.senderAvatar != null
                                ? NetworkImage(widget.senderAvatar!)
                                : null,
                            child: widget.senderAvatar == null
                                ? Text(
                                    widget.senderName
                                            ?.substring(0, 1)
                                            .toUpperCase() ??
                                        '?',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  )
                                : null,
                          )
                        : const SizedBox(width: 32),
                  ),

                // Message content with custom bubble shape
                Flexible(
                  child: AnimatedBuilder(
                    animation: _highlightAnimation,
                    builder: (context, child) {
                      // Determine if we should show tail
                      final showTail =
                          widget.nextMessage?.senderId !=
                          widget.message.senderId;

                      return CustomPaint(
                        painter: MessageBubbleShadowPainter(
                          isMe: widget.isMe,
                          showTail: showTail,
                          shadowColor: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 6.0,
                        ),
                        child: ClipPath(
                          clipper: MessageBubbleClipper(
                            isMe: widget.isMe,
                            showTail: showTail,
                          ),
                          child: Container(
                            padding: _getContentPadding(),
                            decoration: BoxDecoration(
                              color: widget.isMe
                                  ? theme.colorScheme.primary.withValues(
                                      alpha: 0.9,
                                    )
                                  : theme.colorScheme.surfaceContainerHighest,
                              border: widget.isHighlighted
                                  ? Border.all(
                                      color: theme.colorScheme.primary
                                          .withValues(
                                            alpha:
                                                0.3 +
                                                (_highlightAnimation.value *
                                                    0.5),
                                          ),
                                      width: 2.0,
                                    )
                                  : (!widget.isMe
                                        ? Border.all(
                                            color: theme.colorScheme.outline
                                                .withValues(alpha: 0.1),
                                            width: 0.5,
                                          )
                                        : null),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Sender name for group chats
                                if (widget.isGroupChat &&
                                    !widget.isMe &&
                                    widget.senderName != null)
                                  _buildSenderName(theme),

                                // Pinned message header
                                if (widget.message.isPinned)
                                  _buildPinnedHeader(theme),

                                // Reply preview
                                if (widget.message.replyToId != null)
                                  _buildReplyPreview(theme),

                                // Message content
                                _buildMessageContent(theme),

                                // Message footer (time + status)
                                _buildMessageFooter(theme),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            // Floating reactions
            if (widget.message.reactions != null &&
                widget.message.reactions!.isNotEmpty)
              _buildReactionsFloating(theme),
          ],
        ),
      ),
    );
  }

  double _getBottomMargin() {
    if (widget.nextMessage == null) return 12;
    if (widget.nextMessage!.senderId != widget.message.senderId) return 12;
    final timeDiff = widget.nextMessage!.createdAt
        .difference(widget.message.createdAt)
        .inMinutes;
    return timeDiff > 5 ? 12 : 2;
  }

  EdgeInsets _getContentPadding() {
    // Add extra padding at bottom if tail is shown
    final showTail = widget.nextMessage?.senderId != widget.message.senderId;
    return EdgeInsets.fromLTRB(
      12,
      8,
      12,
      showTail ? 12 : 8, // Extra bottom padding for tail
    );
  }

  Widget _buildSenderName(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        widget.senderName!,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: _getSenderColor(widget.message.senderId),
        ),
      ),
    );
  }

  Color _getSenderColor(String senderId) {
    final colors = [
      const Color(0xFFE57373),
      const Color(0xFF81C784),
      const Color(0xFF64B5F6),
      const Color(0xFFFFD54F),
      const Color(0xFFBA68C8),
      const Color(0xFF4DD0E1),
      const Color(0xFFA1887F),
      const Color(0xFF90A4AE),
    ];
    final hash = senderId.hashCode.abs();
    return colors[hash % colors.length];
  }

  Widget _buildPinnedHeader(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (widget.isMe ? Colors.white : theme.colorScheme.primary)
            .withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: (widget.isMe ? Colors.white : theme.colorScheme.primary)
              .withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.push_pin,
            size: 14,
            color: widget.isMe
                ? Colors.white.withValues(alpha: 0.95)
                : theme.colorScheme.primary,
          ),
          const SizedBox(width: 6),
          Text(
            'Pinned',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
              color: widget.isMe
                  ? Colors.white.withValues(alpha: 0.95)
                  : theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReplyPreview(ThemeData theme) {
    return GestureDetector(
      onTap: widget.onReplyTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: (widget.isMe ? Colors.white : Colors.black).withValues(
            alpha: 0.08,
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border(
            left: BorderSide(
              color: widget.isMe ? Colors.white : theme.colorScheme.primary,
              width: 3,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  Icons.reply,
                  size: 14,
                  color:
                      (widget.isMe ? Colors.white : theme.colorScheme.onSurface)
                          .withValues(alpha: 0.7),
                ),
                const SizedBox(width: 4),
                Text(
                  'Replying to',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color:
                        (widget.isMe ? Colors.white : theme.colorScheme.primary)
                            .withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Message preview...', // Replace with actual replied message content
              style: TextStyle(
                fontSize: 14,
                color:
                    (widget.isMe ? Colors.white : theme.colorScheme.onSurface)
                        .withValues(alpha: 0.7),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageContent(ThemeData theme) {
    return Text(
      widget.message.content,
      style: TextStyle(
        fontSize: 15.5,
        height: 1.4,
        letterSpacing: 0.2,
        color: widget.isMe ? Colors.white : theme.colorScheme.onSurface,
      ),
    );
  }

  Widget _buildMessageFooter(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            DateFormat('HH:mm').format(widget.message.createdAt),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: (widget.isMe ? Colors.white : theme.colorScheme.onSurface)
                  .withValues(alpha: 0.6),
            ),
          ),
          if (widget.isMe) ...[
            const SizedBox(width: 5),
            _buildStatusIcon(theme),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusIcon(ThemeData theme) {
    switch (widget.message.status) {
      case MessageStatus.sending:
        return SizedBox(
          width: 13,
          height: 13,
          child: CircularProgressIndicator(
            strokeWidth: 1.8,
            valueColor: AlwaysStoppedAnimation(
              Colors.white.withValues(alpha: 0.7),
            ),
          ),
        );

      case MessageStatus.sent:
        // Single gray check - sent to server
        return Icon(
          Icons.check,
          size: 16,
          color: Colors.white.withValues(alpha: 0.7),
        );

      case MessageStatus.delivered:
        // Double gray checks - delivered to recipient's device
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: const Offset(-3, 0),
              child: Icon(
                Icons.check,
                size: 16,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
            Transform.translate(
              offset: const Offset(2, 0),
              child: Icon(
                Icons.check,
                size: 16,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ],
        );

      case MessageStatus.read:
        // Double blue checks - read by recipient (WhatsApp style)
        const readColor = Color(0xFF53BDEB); // WhatsApp blue
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: const Offset(-3, 0),
              child: const Icon(Icons.check, size: 16, color: readColor),
            ),
            Transform.translate(
              offset: const Offset(2, 0),
              child: const Icon(Icons.check, size: 16, color: readColor),
            ),
          ],
        );

      case MessageStatus.failed:
        return Icon(
          Icons.error_outline,
          size: 15,
          color: theme.colorScheme.error,
        );
    }
  }

  Widget _buildReactionsFloating(ThemeData theme) {
    final reactions = widget.message.reactions!;

    return Positioned(
      bottom: -16,
      right: widget.isMe ? 8 : null,
      left: widget.isMe ? null : 8,
      child: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Wrap(
          spacing: 4,
          runSpacing: 4,
          children: reactions.entries.map((entry) {
            final emoji = entry.key;
            final userIds = entry.value;
            final count = userIds.length;

            return GestureDetector(
              onTap: () {
                // Call the onReactionTap callback when user taps the emoji
                widget.onReactionTap?.call(emoji);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: theme.brightness == Brightness.dark
                      ? const Color(0xFF2A2F33)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.brightness == Brightness.dark
                        ? const Color(0xFF3E4347)
                        : const Color(0xFFE0E0E0),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 15)),
                    if (count > 1) ...[
                      const SizedBox(width: 5),
                      Text(
                        count.toString(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: theme.brightness == Brightness.dark
                              ? Colors.white.withValues(alpha: 0.95)
                              : const Color(0xFF667781),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
