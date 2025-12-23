import 'package:flutter/material.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../domain/entities/message.dart';

/// Message context menu - shown on long press
class MessageContextMenu {
  static void show({
    required BuildContext context,
    required Message message,
    required bool isMe,
    required Offset position,
    required Function() onReply,
    required Function(String emoji) onReact,
    required Function() onPin,
    required Function() onForward,
    required Function() onDelete,
    required Function() onCopy,
  }) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    // Calculate menu position
    double left = position.dx;
    double top = position.dy;

    // Adjust if menu goes off screen
    if (left + 200 > size.width) {
      left = size.width - 210;
    }
    if (top + 300 > size.height) {
      top = size.height - 310;
    }

    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (context) => Stack(
        children: [
          // Dismiss on tap outside
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              behavior: HitTestBehavior.translucent,
            ),
          ),
          // Menu
          Positioned(
            left: left,
            top: top,
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 200,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.3),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Quick reactions
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: theme.colorScheme.outline.withValues(
                              alpha: 0.3,
                            ),
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildReactionButton('❤️', onReact, context),
                          _buildReactionButton('👍', onReact, context),
                          _buildReactionButton('😂', onReact, context),
                          _buildReactionButton('😮', onReact, context),
                          _buildReactionButton('😢', onReact, context),
                        ],
                      ),
                    ),
                    // Menu items
                    _buildMenuItem(
                      icon: AppIcons.reply,
                      label: 'Reply',
                      theme: theme,
                      onTap: () {
                        Navigator.pop(context);
                        onReply();
                      },
                    ),
                    if (message.contentType == MessageType.text)
                      _buildMenuItem(
                        icon: AppIcons.copy,
                        label: 'Copy',
                        theme: theme,
                        onTap: () {
                          Navigator.pop(context);
                          onCopy();
                        },
                      ),
                    _buildMenuItem(
                      icon: AppIcons.share,
                      label: 'Forward',
                      theme: theme,
                      onTap: () {
                        Navigator.pop(context);
                        onForward();
                      },
                    ),
                    _buildMenuItem(
                      icon: AppIcons.bookmark,
                      label: 'Pin',
                      theme: theme,
                      onTap: () {
                        Navigator.pop(context);
                        onPin();
                      },
                    ),
                    if (isMe)
                      _buildMenuItem(
                        icon: AppIcons.delete,
                        label: 'Delete',
                        theme: theme,
                        isDestructive: true,
                        onTap: () {
                          Navigator.pop(context);
                          onDelete();
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildReactionButton(
    String emoji,
    Function(String) onReact,
    BuildContext context,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.pop(context);
          onReact(emoji);
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(shape: BoxShape.circle),
          child: Center(
            child: Text(emoji, style: const TextStyle(fontSize: 20)),
          ),
        ),
      ),
    );
  }

  static Widget _buildMenuItem({
    required String icon,
    required String label,
    required ThemeData theme,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              AppSvgIcon(
                iconName: icon,
                size: 18,
                color: isDestructive
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurface,
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: isDestructive
                      ? theme.colorScheme.error
                      : theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
