import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Modern reaction selector with smooth animations
class MessageReactionSelector extends StatefulWidget {
  final Function(String emoji) onReactionSelected;
  final bool isMe;

  const MessageReactionSelector({
    super.key,
    required this.onReactionSelected,
    this.isMe = false,
  });

  static const List<String> _commonReactions = [
    '👍',
    '❤️',
    '😂',
    '😮',
    '😢',
    '🔥',
    '🎉',
  ];

  @override
  State<MessageReactionSelector> createState() =>
      _MessageReactionSelectorState();
}

class _MessageReactionSelectorState extends State<MessageReactionSelector>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int? _hoveredIndex;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.surface.withValues(alpha: 0.98),
            theme.colorScheme.surface.withValues(alpha: 0.95),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.08),
            blurRadius: 15,
            spreadRadius: -3,
          ),
        ],
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: MessageReactionSelector._commonReactions.asMap().entries.map((
          entry,
        ) {
          final index = entry.key;
          final reaction = entry.value;

          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 200 + (index * 40)),
            curve: Curves.elasticOut,
            builder: (context, value, child) {
              return Transform.scale(scale: value, child: child);
            },
            child: _buildReactionButton(
              reaction: reaction,
              index: index,
              theme: theme,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildReactionButton({
    required String reaction,
    required int index,
    required ThemeData theme,
  }) {
    final isHovered = _hoveredIndex == index;

    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredIndex = index),
      onExit: (_) => setState(() => _hoveredIndex = null),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _hoveredIndex = index),
        onTapUp: (_) {
          setState(() => _hoveredIndex = null);
          HapticFeedback.selectionClick();
          widget.onReactionSelected(reaction);
        },
        onTapCancel: () => setState(() => _hoveredIndex = null),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          width: isHovered ? 50 : 44,
          height: isHovered ? 50 : 44,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: isHovered
                ? theme.colorScheme.primary.withValues(alpha: 0.15)
                : theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.3,
                  ),
            shape: BoxShape.circle,
            border: Border.all(
              color: isHovered
                  ? theme.colorScheme.primary.withValues(alpha: 0.3)
                  : theme.colorScheme.outline.withValues(alpha: 0.1),
              width: isHovered ? 2 : 1,
            ),
            boxShadow: isHovered
                ? [
                    BoxShadow(
                      color: theme.colorScheme.primary.withValues(alpha: 0.2),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              reaction,
              style: TextStyle(fontSize: isHovered ? 26 : 24),
            ),
          ),
        ),
      ),
    );
  }
}

/// Modern full reaction picker bottom sheet with categories
class ReactionPickerBottomSheet extends StatefulWidget {
  final Function(String emoji) onReactionSelected;
  final bool isMe;

  const ReactionPickerBottomSheet({
    super.key,
    required this.onReactionSelected,
    this.isMe = false,
  });

  static const List<List<String>> _allReactions = [
    // Smileys & People
    ['😀', '😃', '😄', '😁', '😆', '😅', '🤣', '😂'],
    ['🙂', '🙃', '😉', '😊', '😇', '🥰', '😍', '🤩'],
    ['😘', '😗', '😙', '😚', '😋', '😛', '😜', '🤪'],
    ['😝', '🤑', '🤗', '🤭', '🤫', '🤔', '🤐', '🤨'],
    ['😐', '😑', '😶', '😏', '😒', '🙄', '😬', '😮'],
    ['🤥', '😌', '😔', '😪', '🤤', '😴', '😷', '🤒'],
    ['🤕', '🤢', '🤮', '🤧', '🥵', '🥶', '🥴', '😵'],
    ['🤯', '🤠', '🥳', '😎', '🤓', '🧐', '😕', '😟'],
    // Hearts & Emotions
    ['❤️', '🧡', '💛', '💚', '💙', '💜', '🖤', '🤍'],
    ['🤎', '💔', '❣️', '💕', '💞', '💓', '💗', '💖'],
    ['💘', '💝', '💟', '☮️', '✝️', '☪️', '🕉️', '☸️'],
    // Gestures & Hands
    ['👍', '👎', '👌', '✌️', '🤞', '🤟', '🤘', '🤙'],
    ['👈', '👉', '👆', '👇', '☝️', '👋', '🤚', '🖐️'],
    ['✋', '🖖', '👏', '🙌', '👐', '🤲', '🤝', '🙏'],
    ['✍️', '💅', '🤳', '💪', '🦾', '🦿', '🦵', '🦶'],
    // Activities & Sports
    ['⚽', '🏀', '🏈', '⚾', '🥎', '🎾', '🏐', '🏉'],
    ['🥏', '🎱', '🪀', '🏓', '🏸', '🏒', '🏑', '🥍'],
    ['🏏', '🪃', '🥅', '⛳', '🪁', '🏹', '🎣', '🤿'],
    // Objects & Symbols
    ['🎉', '🎊', '🎈', '🎁', '🎀', '🎂', '🍰', '🎯'],
    ['🔥', '💥', '💫', '⭐', '🌟', '✨', '🎆', '🎇'],
    ['💯', '✅', '☑️', '✔️', '❌', '❎', '➕', '➖'],
    // Nature & Animals
    ['🐶', '🐱', '🐭', '🐹', '🐰', '🦊', '🐻', '🐼'],
    ['🐨', '🐯', '🦁', '🐮', '🐷', '🐸', '🐵', '🐔'],
    ['🦄', '🦋', '🐝', '🐛', '🦗', '🕷️', '🦂', '🐢'],
    ['🌸', '💮', '🏵️', '🌹', '🥀', '🌺', '🌻', '🌼'],
    ['🌷', '🌱', '🌲', '🌳', '🌴', '🌵', '🌾', '🌿'],
  ];

  static const List<String> _categories = [
    'Smileys',
    'Hearts',
    'Gestures',
    'Activities',
    'Objects',
    'Nature',
  ];

  @override
  State<ReactionPickerBottomSheet> createState() =>
      _ReactionPickerBottomSheetState();
}

class _ReactionPickerBottomSheetState extends State<ReactionPickerBottomSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;
  int _selectedCategory = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _slideAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: Transform.translate(
            offset: Offset(0, _slideAnimation.value * 100),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: mediaQuery.size.height * 0.7,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.surfaceContainerHighest,
                    theme.colorScheme.surface,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 30,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(theme),
                  _buildQuickReactions(theme),
                  _buildCategoryTabs(theme),
                  Flexible(child: _buildReactionGrid(theme)),
                  SizedBox(height: mediaQuery.padding.bottom + 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.outline.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          // Title
          Text(
            'Choose a reaction',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickReactions(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick reactions',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: MessageReactionSelector(
              onReactionSelected: (emoji) {
                widget.onReactionSelected(emoji);
                Navigator.of(context).pop();
              },
              isMe: widget.isMe,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      height: 42,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: ReactionPickerBottomSheet._categories.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedCategory == index;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedCategory = index);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? LinearGradient(
                        colors: [
                          theme.colorScheme.primary,
                          theme.colorScheme.primary.withValues(alpha: 0.8),
                        ],
                      )
                    : null,
                color: isSelected
                    ? null
                    : theme.colorScheme.surfaceContainerHighest.withValues(
                        alpha: 0.5,
                      ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.3,
                          ),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  ReactionPickerBottomSheet._categories[index],
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    letterSpacing: 0.3,
                    color: isSelected
                        ? Colors.white
                        : theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildReactionGrid(ThemeData theme) {
    final startIndex = _selectedCategory * 4;
    final endIndex = (startIndex + 4).clamp(
      0,
      ReactionPickerBottomSheet._allReactions.length,
    );
    final visibleReactions = ReactionPickerBottomSheet._allReactions.sublist(
      startIndex,
      endIndex,
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.1, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: SingleChildScrollView(
        key: ValueKey(_selectedCategory),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: visibleReactions.map((reactionRow) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: reactionRow.map((reaction) {
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        widget.onReactionSelected(reaction);
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.transparent,
                        ),
                        child: Text(
                          reaction,
                          style: const TextStyle(fontSize: 28),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
