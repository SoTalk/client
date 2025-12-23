import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../platform/platform_detector.dart';

/// Platform-adaptive bottom navigation bar
/// Shows CupertinoTabBar on iOS, NavigationBar on Android
class AdaptiveNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AdaptiveNavigationItem> items;
  final Color? backgroundColor;

  const AdaptiveNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    if (PlatformDetector.isIOS) {
      return CupertinoTabBar(
        currentIndex: currentIndex,
        onTap: onTap,
        backgroundColor: backgroundColor,
        activeColor: CupertinoColors.activeBlue,
        inactiveColor: CupertinoColors.inactiveGray,
        items: items.map((item) {
          return BottomNavigationBarItem(
            icon: item.icon,
            activeIcon: item.activeIcon ?? item.icon,
            label: item.label,
          );
        }).toList(),
      );
    }

    // Material NavigationBar (Material 3)
    final theme = Theme.of(context);
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      backgroundColor: backgroundColor ?? theme.colorScheme.surface,
      destinations: items.map((item) {
        return NavigationDestination(
          icon: item.icon,
          selectedIcon: item.activeIcon ?? item.icon,
          label: item.label,
        );
      }).toList(),
    );
  }
}

/// Navigation item configuration
class AdaptiveNavigationItem {
  final Widget icon;
  final Widget? activeIcon;
  final String label;

  const AdaptiveNavigationItem({
    required this.icon,
    this.activeIcon,
    required this.label,
  });
}
