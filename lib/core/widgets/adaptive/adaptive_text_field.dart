import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'adaptive_widget.dart';

/// Modern platform-adaptive text field
/// Shows CupertinoTextField on iOS, Material TextField on Android
///
/// Features:
/// - Platform-specific styling (Cupertino on iOS, Material on Android)
/// - Labels, helper text, error states
/// - Character counter
/// - Smooth animations and transitions
/// - Focus states with visual feedback
/// - Modern rounded corners and spacing
///
/// Usage:
/// ```dart
/// AdaptiveTextField(
///   controller: _controller,
///   placeholder: 'Enter username',
///   label: 'Username',
///   helperText: 'Choose a unique username',
///   errorText: _error,
///   prefix: Icon(Icons.person),
///   maxLength: 50,
///   showCharacterCount: true,
/// )
/// ```
class AdaptiveTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? placeholder;
  final String? label;
  final String? helperText;
  final String? errorText;
  final TextInputType? keyboardType;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final Widget? prefix;
  final Widget? suffix;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool showCharacterCount;
  final TextStyle? style;

  const AdaptiveTextField({
    super.key,
    this.controller,
    this.placeholder,
    this.label,
    this.helperText,
    this.errorText,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.prefix,
    this.suffix,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.focusNode,
    this.showCharacterCount = false,
    this.style,
  });

  @override
  State<AdaptiveTextField> createState() => _AdaptiveTextFieldState();
}

class _AdaptiveTextFieldState extends State<AdaptiveTextField>
    with SingleTickerProviderStateMixin {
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
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label (shared across platforms)
        if (widget.label != null) ...[
          _buildLabel(context),
          const SizedBox(height: 8),
        ],

        // Platform-specific text field with animation
        ScaleTransition(
          scale: _scaleAnimation,
          child: AdaptiveWidget(
            ios: _buildCupertinoTextField(context),
            android: _buildMaterialTextField(context),
          ),
        ),

        // Helper/Error text and character counter (shared across platforms)
        if (widget.helperText != null ||
            widget.errorText != null ||
            (widget.showCharacterCount && widget.maxLength != null)) ...[
          const SizedBox(height: 6),
          _buildFooter(context),
        ],
      ],
    );
  }

  Widget _buildLabel(BuildContext context) {
    final theme = Theme.of(context);
    final hasError = widget.errorText != null;

    return Text(
      widget.label!,
      style: theme.textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: hasError ? theme.colorScheme.error : theme.colorScheme.onSurface,
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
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
    );
  }

  Widget _buildCupertinoTextField(BuildContext context) {
    final hasError = widget.errorText != null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: CupertinoColors.tertiarySystemFill.resolveFrom(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasError
              ? CupertinoColors.systemRed.resolveFrom(context)
              : _isFocused
              ? CupertinoColors.systemPurple.resolveFrom(context)
              : CupertinoColors.separator.resolveFrom(context).withOpacity(0.3),
          width: _isFocused ? 2 : 1,
        ),
        boxShadow: _isFocused && !hasError
            ? [
                BoxShadow(
                  color: CupertinoColors.activeBlue
                      .resolveFrom(context)
                      .withOpacity(0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: CupertinoTextField(
        onTapOutside: (event) => FocusScope.of(context).unfocus(),
        controller: widget.controller,
        placeholder: widget.placeholder,
        style:
            widget.style ??
            TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.2,
              color: CupertinoColors.label.resolveFrom(context),
            ),
        keyboardType: widget.keyboardType,
        maxLines: widget.maxLines,
        minLines: widget.minLines,
        maxLength: widget.maxLength,
        obscureText: widget.obscureText,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        autofocus: widget.autofocus,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        onTap: widget.onTap,
        textCapitalization: widget.textCapitalization,
        textInputAction: widget.textInputAction,
        focusNode: _focusNode,
        prefix: widget.prefix != null
            ? Padding(
                padding: const EdgeInsets.only(left: 14),
                child: IconTheme(
                  data: IconThemeData(
                    color: _isFocused
                        ? CupertinoColors.activeBlue.resolveFrom(context)
                        : CupertinoColors.secondaryLabel.resolveFrom(context),
                    size: 20,
                  ),
                  child: widget.prefix!,
                ),
              )
            : null,
        suffix: widget.suffix != null
            ? Padding(
                padding: const EdgeInsets.only(right: 10),
                child: widget.suffix!,
              )
            : null,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: const BoxDecoration(
          border: null,
          color: Colors.transparent,
        ),
        placeholderStyle: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.2,
          color: CupertinoColors.placeholderText
              .resolveFrom(context)
              .withOpacity(0.5),
        ),
      ),
    );
  }

  Widget _buildMaterialTextField(BuildContext context) {
    final theme = Theme.of(context);
    final hasError = widget.errorText != null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color:
            theme.inputDecorationTheme.fillColor ?? theme.colorScheme.surface,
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
              onTapOutside: (event) => FocusScope.of(context).unfocus(),
              controller: widget.controller,
              style:
                  widget.style ??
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
              autofocus: widget.autofocus,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              onTap: widget.onTap,
              textCapitalization: widget.textCapitalization,
              textInputAction: widget.textInputAction,
              focusNode: _focusNode,
              enableInteractiveSelection: true,
              decoration: InputDecoration(
                hintText: widget.placeholder,
                hintStyle:
                    theme.inputDecorationTheme.hintStyle?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -0.2,
                    ) ??
                    TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.5,
                      ),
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

          // Suffix widget
          if (widget.suffix != null) ...[
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: widget.suffix!,
            ),
          ],
        ],
      ),
    );
  }
}
