import 'package:flutter/material.dart';
import 'adaptive/adaptive_text_field.dart';

/// FormField version of AdaptiveTextField with validation support
///
/// Modern, professional design with validation support.
///
/// Usage:
/// ```dart
/// AppFormInput(
///   controller: _controller,
///   placeholder: 'Enter email',
///   validator: (value) {
///     if (value == null || value.isEmpty) {
///       return 'Email is required';
///     }
///     return null;
///   },
/// )
/// ```
class AppFormInput extends FormField<String> {
  AppFormInput({
    super.key,
    TextEditingController? controller,
    String? placeholder,
    String? label,
    TextStyle? style,
    TextInputType? keyboardType,
    int maxLines = 1,
    int? minLines,
    bool obscureText = false,
    bool enabled = true,
    bool readOnly = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    VoidCallback? onTap,
    Widget? prefix,
    Widget? suffix,
    bool autofocus = false,
    TextCapitalization textCapitalization = TextCapitalization.none,
    TextInputAction? textInputAction,
    FocusNode? focusNode,
    super.validator,
    super.initialValue,
    super.autovalidateMode,
  }) : super(
          builder: (FormFieldState<String> field) {
            final effectiveController = controller ?? TextEditingController();

            if (initialValue != null && controller == null) {
              effectiveController.text = initialValue;
            }

            return AdaptiveTextField(
              controller: effectiveController,
              placeholder: placeholder,
              label: label,
              errorText: field.hasError ? field.errorText : null,
              style: style,
              keyboardType: keyboardType,
              maxLines: maxLines,
              minLines: minLines,
              obscureText: obscureText,
              enabled: enabled,
              readOnly: readOnly,
              onChanged: (value) {
                field.didChange(value);
                onChanged?.call(value);
              },
              onSubmitted: onSubmitted,
              onTap: onTap,
              prefix: prefix,
              suffix: suffix,
              autofocus: autofocus,
              textCapitalization: textCapitalization,
              textInputAction: textInputAction,
              focusNode: focusNode,
            );
          },
        );
}
