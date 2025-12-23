import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/message.dart';
import 'message_context_menu.dart';
import 'swipe_to_reply.dart';

/// Enhanced message bubble with swipe-to-reply and hold menu
class EnhancedMessageBubble extends StatefulWidget {
  final Message message;
  final bool isMe;
  final Function()? onReply;
  final Function(String emoji)? onReact;
  final Function()? onPin;
  final Function()? onForward;
  final Function()? onDelete;
  final Function()? onEdit;

  const EnhancedMessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.onReply,
    this.onReact,
    this.onPin,
    this.onForward,
    this.onDelete,
    this.onEdit,
  });

  @override
  State<EnhancedMessageBubble> createState() => _EnhancedMessageBubbleState();
}

class _EnhancedMessageBubbleState extends State<EnhancedMessageBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  String _formatTime(DateTime dateTime) {
    return DateFormat('HH:mm').format(dateTime);
  }

  void _showContextMenu(BuildContext context, LongPressStartDetails details) {
    HapticFeedback.mediumImpact();
    setState(() => _isPressed = false);
    _animationController.reverse();

    MessageContextMenu.show(
      context: context,
      message: widget.message,
      isMe: widget.isMe,
      position: details.globalPosition,
      onReply: () {
        if (widget.onReply != null) widget.onReply!();
      },
      onReact: (emoji) {
        if (widget.onReact != null) widget.onReact!(emoji);
      },
      onPin: () {
        if (widget.onPin != null) widget.onPin!();
      },
      onForward: () {
        if (widget.onForward != null) widget.onForward!();
      },
      onDelete: () {
        if (widget.onDelete != null) widget.onDelete!();
      },
      onCopy: () {
        Clipboard.setData(ClipboardData(text: widget.message.content));
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Wrap with swipe-to-reply
    return SwipeToReply(
      isMe: widget.isMe,
      onReply: widget.onReply,
      child: Padding(
        padding: EdgeInsets.only(
          left: widget.isMe ? 60 : 0,
          right: widget.isMe ? 0 : 60,
          bottom:
              widget.message.reactions != null &&
                  widget.message.reactions!.isNotEmpty
              ? 20
              : 2,
        ),
        child: Align(
          alignment: widget.isMe ? Alignment.centerRight : Alignment.centerLeft,
          child: GestureDetector(
            onLongPressStart: (details) {
              setState(() => _isPressed = true);
              _animationController.forward();
              HapticFeedback.selectionClick();
              _showContextMenu(context, details);
            },
            onLongPressCancel: () {
              setState(() => _isPressed = false);
              _animationController.reverse();
            },
            child: AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) => Transform.scale(
                scale: _scaleAnimation.value,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.75,
                      ),
                      decoration: BoxDecoration(
                        color: widget.isMe
                            ? const Color(0xFF0B8A5F)
                            : theme.brightness == Brightness.dark
                            ? const Color(0xFF1F2C34)
                            : Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(12),
                          topRight: const Radius.circular(12),
                          bottomLeft: widget.isMe
                              ? const Radius.circular(12)
                              : const Radius.circular(2),
                          bottomRight: widget.isMe
                              ? const Radius.circular(2)
                              : const Radius.circular(12),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: _isPressed ? 0.12 : 0.08,
                            ),
                            blurRadius: _isPressed ? 6 : 3,
                            offset: Offset(0, _isPressed ? 2 : 1),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Pin indicator
                            if (widget.message.isPinned)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.push_pin,
                                      size: 12,
                                      color: widget.isMe
                                          ? Colors.white.withValues(alpha: 0.8)
                                          : const Color(0xFF00A884),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Pinned',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                        color: widget.isMe
                                            ? Colors.white.withValues(
                                                alpha: 0.8,
                                              )
                                            : const Color(0xFF00A884),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            // Reply indicator
                            if (widget.message.replyToId != null)
                              Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color:
                                      (widget.isMe
                                              ? Colors.white
                                              : Colors.black)
                                          .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border(
                                    left: BorderSide(
                                      color: widget.isMe
                                          ? Colors.white
                                          : const Color(0xFF00A884),
                                      width: 3,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.reply,
                                      size: 13,
                                      color: widget.isMe
                                          ? Colors.white.withValues(alpha: 0.8)
                                          : theme.colorScheme.onSurface
                                                .withValues(alpha: 0.6),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Replying to message',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w400,
                                        color: widget.isMe
                                            ? Colors.white.withValues(
                                                alpha: 0.8,
                                              )
                                            : theme.colorScheme.onSurface
                                                  .withValues(alpha: 0.6),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            // Message content
                            _buildContentWithTime(context, theme),
                          ],
                        ),
                      ),
                    ),
                    // Floating reactions
                    if (widget.message.reactions != null &&
                        widget.message.reactions!.isNotEmpty)
                      Positioned(
                        bottom: -14,
                        right: widget.isMe ? 8 : null,
                        left: widget.isMe ? null : 8,
                        child: _buildReactions(theme),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContentWithTime(BuildContext context, ThemeData theme) {
    // For text messages, show content with inline time
    if (widget.message.contentType == MessageType.text) {
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          Text(
            widget.message.content,
            style: TextStyle(
              fontSize: 15,
              height: 1.4,
              color: widget.isMe ? Colors.white : theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(width: 6),
          _buildTimeAndStatus(theme),
        ],
      );
    }

    // For other content types
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          widget.message.content,
          style: TextStyle(
            fontSize: 15,
            height: 1.4,
            color: widget.isMe ? Colors.white : theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        _buildTimeAndStatus(theme),
      ],
    );
  }

  Widget _buildTimeAndStatus(ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _formatTime(widget.message.createdAt),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: widget.isMe
                ? Colors.white.withValues(alpha: 0.75)
                : theme.colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
        if (widget.isMe) ...[const SizedBox(width: 3), _buildStatusIcon(theme)],
      ],
    );
  }

  Widget _buildStatusIcon(ThemeData theme) {
    final iconColor = widget.isMe
        ? Colors.white.withValues(alpha: 0.7)
        : theme.colorScheme.onSurfaceVariant;

    switch (widget.message.status) {
      case MessageStatus.sending:
        return SizedBox(
          width: 12,
          height: 12,
          child: CircularProgressIndicator(strokeWidth: 1.5, color: iconColor),
        );

      case MessageStatus.sent:
        return Icon(Icons.check, size: 13, color: iconColor);

      case MessageStatus.delivered:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check, size: 13, color: iconColor),
            Transform.translate(
              offset: const Offset(-6, 0),
              child: Icon(Icons.check, size: 13, color: iconColor),
            ),
          ],
        );

      case MessageStatus.read:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check, size: 13, color: const Color(0xFF4FC3F7)),
            Transform.translate(
              offset: const Offset(-6, 0),
              child: Icon(
                Icons.check,
                size: 13,
                color: const Color(0xFF4FC3F7),
              ),
            ),
          ],
        );

      case MessageStatus.failed:
        return Icon(
          Icons.error_outline,
          size: 13,
          color: theme.colorScheme.error,
        );
    }
  }

  Widget _buildReactions(ThemeData theme) {
    final reactions = widget.message.reactions!;

    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, 2),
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
              if (widget.onReact != null) {
                widget.onReact!(emoji);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: theme.brightness == Brightness.dark
                    ? const Color(0xFF2A2F33)
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.brightness == Brightness.dark
                      ? const Color(0xFF3A3F43)
                      : const Color(0xFFE0E0E0),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 15)),
                  if (count > 1) ...[
                    const SizedBox(width: 4),
                    Text(
                      count.toString(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: theme.brightness == Brightness.dark
                            ? Colors.white.withValues(alpha: 0.9)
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
    );
  }
}
