import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A widget for displaying SVG icons from assets/svg folder
class AppSvgIcon extends StatelessWidget {
  final String iconName;
  final double? size;
  final Color? color;

  const AppSvgIcon({
    super.key,
    required this.iconName,
    this.size,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final iconSize = size ?? 24.0;
    final iconColor = color ?? Theme.of(context).iconTheme.color;

    return SvgPicture.asset(
      'assets/icons/svg/$iconName.svg',
      width: iconSize,
      height: iconSize,
      colorFilter: iconColor != null
          ? ColorFilter.mode(iconColor, BlendMode.srcIn)
          : null,
    );
  }
}
