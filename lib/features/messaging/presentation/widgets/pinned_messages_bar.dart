import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/entities/message.dart';
import '../../../../core/widgets/adaptive/adaptive_dialog.dart';

/// Modern pinned messages bar with smooth animations and professional styling
class PinnedMessagesBar extends StatefulWidget {
  final List<Message> pinnedMessages;
  final Function(Message message)? onMessageTap;
  final Function(Message message)? onUnpinMessage;
  final Function()? onUnpinAll;
  final Map<String, String>? senderNames; // userId -> name mapping

  const PinnedMessagesBar({
    super.key,
    required this.pinnedMessages,
    this.onMessageTap,
    this.onUnpinMessage,
    this.onUnpinAll,
    this.senderNames,
  });

  @override
  State<PinnedMessagesBar> createState() => _PinnedMessagesBarState();
}

class _PinnedMessagesBarState extends State<PinnedMessagesBar>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (widget.pinnedMessages.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.06),
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.primary.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
      ),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        child: _isExpanded
            ? _buildExpandedView(theme)
            : _buildCompactView(theme),
      ),
    );
  }

  Widget _buildCompactView(ThemeData theme) {
    final message = widget.pinnedMessages.first;
    final hasMultiple = widget.pinnedMessages.length > 1;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (hasMultiple) {
          _toggleExpanded();
        } else if (widget.onMessageTap != null) {
          widget.onMessageTap!(message);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            // Compact pin icon
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.push_pin,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  if (hasMultiple)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${widget.pinnedMessages.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            // Message info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    hasMultiple
                        ? '${widget.pinnedMessages.length} Pinned'
                        : _getMessagePreview(message),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (!hasMultiple && widget.senderNames != null)
                    Text(
                      widget.senderNames![message.senderId] ?? 'Unknown',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),

            // Actions
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Close button
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    if (hasMultiple) {
                      _showUnpinAllDialog(context);
                    } else if (widget.onUnpinMessage != null) {
                      widget.onUnpinMessage!(message);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),

                if (hasMultiple)
                  Icon(
                    Icons.expand_more_rounded,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedView(ThemeData theme) {
    return Column(
      children: [
        // Header
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _toggleExpanded,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.push_pin,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${widget.pinnedMessages.length} Pinned',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    _showUnpinAllDialog(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.expand_less_rounded,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
              ],
            ),
          ),
        ),

        // Message list
        FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: widget.pinnedMessages.asMap().entries.map((entry) {
              final index = entry.key;
              final message = entry.value;

              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: Duration(milliseconds: 250 + (index * 50)),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Transform.translate(
                    offset: Offset(0, 20 * (1 - value)),
                    child: Opacity(opacity: value, child: child),
                  );
                },
                child: _buildPinnedMessageItem(message, theme),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildPinnedMessageItem(Message message, ThemeData theme) {
    final senderName = widget.senderNames?[message.senderId] ?? 'Unknown';

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        if (widget.onMessageTap != null) {
          widget.onMessageTap!(message);
        }
        _toggleExpanded();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.05),
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            // Bullet point
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
            ),

            const SizedBox(width: 10),

            // Message info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _getMessagePreview(message),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    senderName,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            // Actions
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.pinnedMessages.length > 1)
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      if (widget.onUnpinMessage != null) {
                        widget.onUnpinMessage!(message);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.close_rounded,
                        size: 14,
                        color: theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    ),
                  ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.5,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getMessagePreview(Message message) {
    if (message.content.isNotEmpty) {
      return message.content;
    }

    switch (message.contentType) {
      case MessageType.image:
        return '📸 Image';
      case MessageType.video:
        return '🎥 Video';
      case MessageType.audio:
        return '🎵 Audio';
      case MessageType.voice:
        return '🎤 Voice message';
      case MessageType.file:
        return '📄 File';
      case MessageType.text:
        return 'Message';
    }
  }

  void _showUnpinAllDialog(BuildContext context) {
    AdaptiveAlertDialog.show(
      context: context,
      title: 'Unpin All Messages',
      content: 'Are you sure you want to unpin all ${widget.pinnedMessages.length} messages?',
      confirmText: 'Unpin All',
      cancelText: 'Cancel',
      isDestructive: true,
      onConfirm: () {
        if (widget.onUnpinAll != null) {
          widget.onUnpinAll!();
        }
      },
    );
  }
}
