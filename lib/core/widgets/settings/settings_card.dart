import 'package:flutter/material.dart';

/// A reusable card container for settings tiles with separators
///
/// Modern, professional design. Wraps a list of children (typically settings tiles)
/// in a card and automatically adds dividers between them.
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    super.key,
    required this.children,
    this.addDividers = true,
    this.padding,
  });

  final List<Widget> children;
  final bool addDividers;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final List<Widget> processedChildren = [];
    for (int i = 0; i < children.length; i++) {
      processedChildren.add(children[i]);

      // Add divider between items (but not after the last item)
      if (addDividers && i < children.length - 1) {
        processedChildren.add(
          Padding(
            padding: const EdgeInsets.only(left: 48), // Align with text
            child: Divider(
              height: 1,
              color: theme.colorScheme.outline.withValues(alpha: 0.1),
            ),
          ),
        );
      }
    }

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: Column(children: processedChildren),
      ),
    );
  }
}
