import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'adaptive_widget.dart';

/// Platform-adaptive scaffold
/// Shows CupertinoPageScaffold on iOS, Scaffold on Android
class AdaptiveScaffold extends StatelessWidget {
  final Widget body;
  final String? title;
  final Widget? leading;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;

  const AdaptiveScaffold({
    super.key,
    required this.body,
    this.title,
    this.leading,
    this.actions,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    return AdaptiveWidget(
      ios: _buildCupertinoScaffold(context),
      android: _buildMaterialScaffold(context),
    );
  }

  Widget _buildCupertinoScaffold(BuildContext context) {
    final brightness =
        CupertinoTheme.of(context).brightness ?? Brightness.light;

    // Build the content with optional bottom navigation bar
    Widget content = Material(
      color: Colors.transparent,
      child: SafeArea(
        top: title != null, // Add top padding only if there's a nav bar
        bottom: false, // Don't add bottom padding, bottomNavigationBar handles it
        child: bottomNavigationBar != null
            ? Column(
                children: [
                  Expanded(child: body),
                  bottomNavigationBar!,
                ],
              )
            : body,
      ),
    );

    return CupertinoPageScaffold(
      backgroundColor:
          backgroundColor ??
          (brightness == Brightness.dark
              ? CupertinoColors.black
              : CupertinoColors.systemBackground),
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      navigationBar: title != null
          ? CupertinoNavigationBar(
              // No backgroundColor = automatic iOS blur effect (glass design)
              leading: leading,
              middle: Text(
                title!,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: actions != null && actions!.isNotEmpty
                  ? Row(mainAxisSize: MainAxisSize.min, children: actions!)
                  : null,
              transitionBetweenRoutes: true, // Smooth iOS transitions
              brightness: brightness,
            )
          : null,
      child: content,
    );
  }

  Widget _buildMaterialScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: title != null
          ? AppBar(
              centerTitle: false,
              leading: leading,
              title: Text(title!),
              actions: actions,
              backgroundColor: backgroundColor,
            )
          : null,
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
