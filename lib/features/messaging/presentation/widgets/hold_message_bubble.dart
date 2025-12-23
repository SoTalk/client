import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/message.dart';

/// Compact WhatsApp-style hold message bubble with positioned menu
class HoldMessageBubble extends StatefulWidget {
  final Message message;
  final bool isMe;
  final bool isLastOwnMessage; // Is this the user's most recent message?
  final VoidCallback? onReply;
  final Function(String emoji)? onReact;
  final VoidCallback? onPin;
  final VoidCallback? onForward;
  final VoidCallback? onDelete;
  final VoidCallback? onCopy;
  final VoidCallback? onEdit;
  final Widget child;

  const HoldMessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.isLastOwnMessage = false,
    this.onReply,
    this.onReact,
    this.onPin,
    this.onForward,
    this.onDelete,
    this.onCopy,
    this.onEdit,
    required this.child,
  });

  @override
  State<HoldMessageBubble> createState() => _HoldMessageBubbleState();
}

class _HoldMessageBubbleState extends State<HoldMessageBubble>
    with TickerProviderStateMixin {
  bool _showHoldMenu = false;
  OverlayEntry? _overlayEntry;
  late AnimationController _animationController;
  late AnimationController _backgroundController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<double> _backgroundOpacityAnimation;
  final FocusNode _focusNode = FocusNode();
  Offset? _bubblePosition;
  Size? _bubbleSize;
  final GlobalKey _bubbleKey = GlobalKey();

  // Compact quick reaction emojis
  static const List<String> _quickReactions = [
    '👍',
    '❤️',
    '😂',
    '😮',
    '😢',
    '🙏',
  ];

  // Dynamic dimensions for menu components
  static const double _reactionBarHeight = 48.0;
  static const double _reactionBarSpacing = 10.0;
  static const double _menuSpacing = 8.0;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );

    _backgroundController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _backgroundOpacityAnimation = Tween<double>(begin: 0.0, end: 0.5).animate(
      CurvedAnimation(parent: _backgroundController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _hideHoldMenu();
    _animationController.dispose();
    _backgroundController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool _shouldShowMenuAbove() {
    if (_bubblePosition == null) return false;

    // Get screen height
    final screenHeight = MediaQuery.of(context).size.height;

    // If bubble is in the lower half of the screen, show menu above
    return _bubblePosition!.dy > screenHeight * 0.5;
  }

  void _showHoldMenuOverlay() {
    if (_showHoldMenu) return;

    _showHoldMenu = true;
    HapticFeedback.mediumImpact();

    // Get bubble position and size
    final RenderBox? renderBox =
        _bubbleKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      _bubblePosition = renderBox.localToGlobal(Offset.zero);
      _bubbleSize = renderBox.size;
    }

    _overlayEntry = OverlayEntry(builder: (context) => _buildHoldMenuOverlay());

    Overlay.of(context).insert(_overlayEntry!);
    _backgroundController.forward();
    _animationController.forward();
    _focusNode.requestFocus();
  }

  void _hideHoldMenu() {
    if (!_showHoldMenu || _overlayEntry == null) return;

    _showHoldMenu = false;
    _focusNode.unfocus();

    _animationController.reverse();
    _backgroundController.reverse().then((_) {
      if (_overlayEntry != null && mounted) {
        _overlayEntry!.remove();
        _overlayEntry = null;
      }
    });
  }

  Widget _buildHoldMenuOverlay() {
    final theme = Theme.of(context);

    if (_bubblePosition == null || _bubbleSize == null) {
      return const SizedBox.shrink();
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _hideHoldMenu();
        }
      },
      child: Focus(
        focusNode: _focusNode,
        onKeyEvent: (node, event) {
          _hideHoldMenu();
          return KeyEventResult.handled;
        },
        child: Material(
          color: Colors.transparent,
          child: Stack(
            children: [
              // Dimmed background
              AnimatedBuilder(
                animation: _backgroundController,
                builder: (context, child) {
                  return Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: _hideHoldMenu,
                      child: BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: 8.0 * _backgroundOpacityAnimation.value,
                          sigmaY: 8.0 * _backgroundOpacityAnimation.value,
                        ),
                        child: Container(
                          width: double.infinity,
                          height: double.infinity,
                          color: Colors.black.withValues(
                            alpha: _backgroundOpacityAnimation.value * 0.5,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),

              // Message bubble at original position (slightly scaled)
              Positioned(
                left: _bubblePosition!.dx,
                top: _bubblePosition!.dy,
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _scaleAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: 1.02,
                        alignment: widget.isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Opacity(
                          opacity: 0.95,
                          child: Container(
                            width: _bubbleSize!.width,
                            child: widget.child,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Compact reactions bar - positioned dynamically based on screen position
              AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  // Calculate position accounting for scaled bubble
                  final scaledHeight = _bubbleSize!.height * 1.02;
                  final scaleOffset = (scaledHeight - _bubbleSize!.height) / 2;
                  final showAbove = _shouldShowMenuAbove();

                  // Approximate menu height for spacing calculation
                  const estimatedMenuHeight = 200.0;

                  // Position reactions bar above the menu when menu is above bubble
                  // Otherwise position above the bubble as usual
                  final reactionTop = showAbove
                      ? _bubblePosition!.dy -
                            scaleOffset -
                            estimatedMenuHeight -
                            _menuSpacing -
                            _reactionBarHeight -
                            _reactionBarSpacing
                      : _bubblePosition!.dy -
                            scaleOffset -
                            _reactionBarHeight -
                            _reactionBarSpacing;

                  return Positioned(
                    left: 0,
                    right: 0,
                    top: reactionTop,
                    child: IgnorePointer(
                      ignoring: _scaleAnimation.value < 0.5,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {}, // Absorb taps - don't close menu
                        child: Transform.scale(
                          scale: _scaleAnimation.value,
                          child: FadeTransition(
                            opacity: _opacityAnimation,
                            child: Center(
                              child: _buildCompactReactionsBar(theme),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),

              // Compact context menu - positioned dynamically based on screen position
              AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  // Calculate position accounting for scaled bubble
                  final scaledHeight = _bubbleSize!.height * 1.02;
                  final scaleOffset = (scaledHeight - _bubbleSize!.height) / 2;
                  final showAbove = _shouldShowMenuAbove();

                  // Approximate menu height (will be calculated more accurately)
                  const estimatedMenuHeight = 200.0;

                  // Position menu above or below based on screen position
                  final menuTop = showAbove
                      ? _bubblePosition!.dy -
                            scaleOffset -
                            estimatedMenuHeight -
                            _menuSpacing
                      : _bubblePosition!.dy +
                            _bubbleSize!.height +
                            scaleOffset +
                            _menuSpacing;

                  return Positioned(
                    left: 0,
                    right: 0,
                    top: menuTop,
                    child: IgnorePointer(
                      ignoring: _scaleAnimation.value < 0.5,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {}, // Absorb taps - don't close menu
                        child: Transform.scale(
                          scale: _scaleAnimation.value,
                          child: FadeTransition(
                            opacity: _opacityAnimation,
                            child: Center(
                              child: _buildCompactContextMenu(theme),
                            ),
                          ),
                        ),
                      ),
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

  Widget _buildCompactReactionsBar(ThemeData theme) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withValues(alpha: 0.98),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: _quickReactions.map((emoji) {
            return InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                if (widget.onReact != null) {
                  widget.onReact!(emoji);
                }
                // Close menu after reaction
                Future.delayed(const Duration(milliseconds: 100), () {
                  _hideHoldMenu();
                });
              },
              borderRadius: BorderRadius.circular(18),
              child: Container(
                width: 36,
                height: 36,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.3,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 20)),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildCompactContextMenu(ThemeData theme) {
    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.98),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCompactMenuItem(
              icon: Icons.reply_rounded,
              label: 'Reply',
              onTap: () {
                _hideHoldMenu();
                if (widget.onReply != null) widget.onReply!();
              },
              theme: theme,
            ),
            _buildMenuDivider(theme),
            _buildCompactMenuItem(
              icon: widget.message.isPinned
                  ? Icons.push_pin
                  : Icons.push_pin_outlined,
              label: widget.message.isPinned ? 'Unpin' : 'Pin',
              onTap: () {
                _hideHoldMenu();
                if (widget.onPin != null) widget.onPin!();
              },
              theme: theme,
            ),
            _buildMenuDivider(theme),
            _buildCompactMenuItem(
              icon: Icons.forward_rounded,
              label: 'Forward',
              onTap: () {
                _hideHoldMenu();
                if (widget.onForward != null) widget.onForward!();
              },
              theme: theme,
            ),
            _buildMenuDivider(theme),
            _buildCompactMenuItem(
              icon: Icons.content_copy_rounded,
              label: 'Copy',
              onTap: () {
                _hideHoldMenu();
                if (widget.onCopy != null) widget.onCopy!();
              },
              theme: theme,
            ),
            if (widget.isMe) ...[
              // Only show Edit for the last own message
              if (widget.isLastOwnMessage) ...[
                _buildMenuDivider(theme),
                _buildCompactMenuItem(
                  icon: Icons.edit_outlined,
                  label: 'Edit',
                  onTap: () {
                    _hideHoldMenu();
                    if (widget.onEdit != null) widget.onEdit!();
                  },
                  theme: theme,
                ),
              ],
              _buildMenuDivider(theme),
              _buildCompactMenuItem(
                icon: Icons.delete_outline_rounded,
                label: 'Delete',
                isDestructive: true,
                onTap: () {
                  _hideHoldMenu();
                  if (widget.onDelete != null) widget.onDelete!();
                },
                theme: theme,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCompactMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required ThemeData theme,
    bool isDestructive = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Icon(
                icon,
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
                  fontWeight: FontWeight.w600,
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

  Widget _buildMenuDivider(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      height: 0.5,
      color: theme.colorScheme.outline.withValues(alpha: 0.2),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: _bubbleKey,
      onLongPress: _showHoldMenuOverlay,
      child: widget.child,
    );
  }
}
