import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// WhatsApp-style swipe-to-reply widget with slide animation
class SwipeToReply extends StatefulWidget {
  final Widget child;
  final VoidCallback? onReply;
  final bool isMe;

  const SwipeToReply({
    super.key,
    required this.child,
    this.onReply,
    required this.isMe,
  });

  @override
  State<SwipeToReply> createState() => _SwipeToReplyState();
}

class _SwipeToReplyState extends State<SwipeToReply>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  double _dragOffset = 0;
  bool _isReplying = false;
  static const double _replyTriggerOffset = 80;
  static const double _maxSlideOffset = 120;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _slideAnimation = Tween<double>(begin: 0, end: _replyTriggerOffset).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _scaleAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _opacityAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.5, 1.0),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: Stack(
        children: [
          // Reply icon (appears behind the message)
          if (_dragOffset > 0 || _animationController.isAnimating)
            Positioned.fill(
              child: Align(
                alignment: widget.isMe
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: Container(
                  margin: EdgeInsets.only(
                    left: widget.isMe ? 16 : 0,
                    right: widget.isMe ? 0 : 16,
                  ),
                  child: AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      final scale = _dragOffset > 0
                          ? (_dragOffset / _replyTriggerOffset).clamp(0.0, 1.0)
                          : _scaleAnimation.value;
                      final opacity = _dragOffset > 0
                          ? (_dragOffset / _replyTriggerOffset).clamp(0.0, 1.0)
                          : _opacityAnimation.value;

                      return Transform.scale(
                        scale: scale,
                        child: Opacity(
                          opacity: opacity,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(
                                alpha: 0.1,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.reply,
                              color: theme.colorScheme.primary,
                              size: 20,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

          // Message content with slide animation
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              final offset = _dragOffset > 0
                  ? _dragOffset
                  : _slideAnimation.value;

              return Transform.translate(
                offset: Offset(widget.isMe ? -offset : offset, 0),
                child: widget.child,
              );
            },
          ),
        ],
      ),
    );
  }

  void _onPanStart(DragStartDetails details) {
    if (_isReplying) return;
    _animationController.stop();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_isReplying) return;

    final delta = details.delta.dx;

    // Only allow horizontal swipe in the correct direction
    if ((widget.isMe && delta > 0) || (!widget.isMe && delta < 0)) {
      return;
    }

    setState(() {
      _dragOffset = (_dragOffset + delta.abs()).clamp(0, _maxSlideOffset);
    });

    // Provide haptic feedback when reaching reply threshold
    if (_dragOffset >= _replyTriggerOffset && !_isReplying) {
      HapticFeedback.lightImpact();
      setState(() {
        _isReplying = true;
      });
    } else if (_dragOffset < _replyTriggerOffset && _isReplying) {
      setState(() {
        _isReplying = false;
      });
    }
  }

  void _onPanEnd(DragEndDetails details) {
    if (_dragOffset >= _replyTriggerOffset) {
      _triggerReply();
    } else {
      _resetSlide();
    }
  }

  void _triggerReply() {
    HapticFeedback.mediumImpact();

    // Animate to reply position
    _animationController.forward().then((_) {
      widget.onReply?.call();
      _resetSlide();
    });
  }

  void _resetSlide() {
    setState(() {
      _dragOffset = 0;
      _isReplying = false;
    });
    _animationController.reverse();
  }
}
