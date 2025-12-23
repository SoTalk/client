import 'package:flutter/material.dart';

/// Modern, professional custom TextField with working context menu
///
/// This uses native Flutter TextField with custom styling to ensure
/// paste/copy/cut context menu works properly on long press.
///
/// Features:
/// - Native Flutter TextField
/// - Theme-aware styling
/// - Modern, compact design with subtle animations
/// - Focus state management with smooth transitions
/// - Error state with validation support
/// - Helper text and character counter
/// - Floating label option
/// - Full context menu support
///
/// Usage:
/// ```dart
/// AppInput(
///   controller: _controller,
///   placeholder: 'Enter text',
///   label: 'Username',
///   helperText: 'Your unique username',
///   errorText: 'Required field',
///   keyboardType: TextInputType.text,
/// )
/// ```
class AppInput extends StatefulWidget {
  const AppInput({
    super.key,
    this.controller,
    this.placeholder,
    this.label,
    this.helperText,
    this.errorText,
    this.style,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.prefix,
    this.suffix,
    this.trailing,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.focusNode,
    this.validator,
    this.showCharacterCount = false,
  });

  final TextEditingController? controller;
  final String? placeholder;
  final String? label;
  final String? helperText;
  final String? errorText;
  final TextStyle? style;
  final TextInputType? keyboardType;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final Widget? prefix;
  final Widget? suffix;
  final Widget? trailing;
  final bool autofocus;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final String? Function(String?)? validator;
  final bool showCharacterCount;

  @override
  State<AppInput> createState() => _AppInputState();
}

class _AppInputState extends State<AppInput> with SingleTickerProviderStateMixin {
  late FocusNode _focusNode;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isFocused = false;
  int _characterCount = 0;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    if (widget.controller != null) {
      _characterCount = widget.controller!.text.length;
      widget.controller!.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    } else {
      _focusNode.removeListener(_onFocusChange);
    }
    if (widget.controller != null) {
      widget.controller!.removeListener(_onTextChanged);
    }
    _animationController.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
    if (_isFocused) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  void _onTextChanged() {
    setState(() {
      _characterCount = widget.controller!.text.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasError = widget.errorText != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: hasError
                  ? theme.colorScheme.error
                  : theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
        ],

        // Input field with animation
        ScaleTransition(
          scale: _scaleAnimation,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: theme.inputDecorationTheme.fillColor ??
                     theme.colorScheme.surface,
              border: Border.all(
                color: hasError
                    ? theme.colorScheme.error
                    : _isFocused
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline.withValues(alpha: 0.3),
                width: _isFocused ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: _isFocused && !hasError
                  ? [
                      BoxShadow(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                // Prefix icon
                if (widget.prefix != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 14),
                    child: IconTheme(
                      data: IconThemeData(
                        color: _isFocused
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                        size: 20,
                      ),
                      child: widget.prefix!,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],

                // Text field
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    style: widget.style ??
                        theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.2,
                        ),
                    keyboardType: widget.keyboardType,
                    maxLines: widget.maxLines,
                    minLines: widget.minLines,
                    maxLength: widget.maxLength,
                    obscureText: widget.obscureText,
                    enabled: widget.enabled,
                    readOnly: widget.readOnly,
                    onChanged: widget.onChanged,
                    onSubmitted: widget.onSubmitted,
                    onTap: widget.onTap,
                    autofocus: widget.autofocus,
                    textCapitalization: widget.textCapitalization,
                    textInputAction: widget.textInputAction,
                    focusNode: _focusNode,
                    enableInteractiveSelection: true,
                    decoration: InputDecoration(
                      hintText: widget.placeholder,
                      hintStyle: theme.inputDecorationTheme.hintStyle?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            letterSpacing: -0.2,
                          ) ??
                          TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: theme.colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.5),
                            letterSpacing: -0.2,
                          ),
                      border: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      counterText: '',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      isDense: true,
                    ),
                  ),
                ),

                // Suffix widget (inside border)
                if (widget.suffix != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: widget.suffix!,
                  ),
                ],

                // Trailing widget (inside border)
                if (widget.trailing != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: widget.trailing!,
                  ),
                ],
              ],
            ),
          ),
        ),

        // Helper text / Error text / Character count
        if (widget.helperText != null || widget.errorText != null ||
            (widget.showCharacterCount && widget.maxLength != null)) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Helper or error text
              Expanded(
                child: widget.errorText != null
                    ? Text(
                        widget.errorText!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                          fontSize: 12,
                        ),
                      )
                    : widget.helperText != null
                        ? Text(
                            widget.helperText!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          )
                        : const SizedBox.shrink(),
              ),

              // Character count
              if (widget.showCharacterCount && widget.maxLength != null) ...[
                Text(
                  '$_characterCount/${widget.maxLength}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: _characterCount >= widget.maxLength!
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
