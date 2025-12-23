import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import '../../features/channels/presentation/pages/channel_list_page.dart';
import '../../features/messaging/presentation/pages/conversations_page.dart';
import '../../features/status/presentation/pages/status_page.dart';
import '../../features/wallet/presentation/pages/wallet_page.dart';
import '../constants/app_icons.dart';
import '../widgets/app_svg_icon.dart';
import '../platform/platform_detector.dart';
import 'settings_page.dart';

/// Home page with modern bottom navigation
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 1; // Start with Chat tab

  final List<_NavItem> _navItems = const [
    _NavItem(
      icon: AppIcons.circleOutlined,
      activeIcon: AppIcons.circle,
      label: 'Status',
    ),
    _NavItem(
      icon: AppIcons.chatBubble,
      activeIcon: AppIcons.chatBubble,
      label: 'Chat',
    ),
    _NavItem(
      icon: AppIcons.campaign,
      activeIcon: AppIcons.campaign,
      label: 'Channel',
    ),
    _NavItem(
      icon: AppIcons.wallet,
      activeIcon: AppIcons.wallet,
      label: 'Wallet',
    ),
    _NavItem(
      icon: AppIcons.settings,
      activeIcon: AppIcons.settings,
      label: 'Settings',
    ),
  ];

  Widget _buildCurrentScreen() {
    switch (_selectedIndex) {
      case 0:
        return const StatusPage();
      case 1:
        return const ConversationsPage();
      case 2:
        return const ChannelListPage();
      case 3:
        return const WalletPage();
      case 4:
        return const SettingsPage();
      default:
        return const StatusPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Platform-adaptive navigation
    return PlatformDetector.isIOS
        ? _buildIOSTabView(context)
        : _buildAndroidBottomNav(context);
  }

  /// Build iOS-style tab view with CupertinoTabScaffold
  Widget _buildIOSTabView(BuildContext context) {
    final theme = Theme.of(context);

    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        backgroundColor: CupertinoColors.systemBackground.resolveFrom(context),
        activeColor: theme.colorScheme.primary,
        inactiveColor: theme.colorScheme.onSurfaceVariant,
        items: _navItems.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final isSelected = _selectedIndex == index;

          return BottomNavigationBarItem(
            icon: _AnimatedNavIcon(
              key: ValueKey('nav_icon_$index'),
              iconName: item.icon,
              isSelected: isSelected,
            ),
            activeIcon: _AnimatedNavIcon(
              key: ValueKey('nav_icon_active_$index'),
              iconName: item.activeIcon,
              isSelected: isSelected,
            ),
            label: item.label,
          );
        }).toList(),
      ),
      tabBuilder: (context, index) {
        // Store the theme before entering CupertinoTabView's new context
        final theme = Theme.of(context);

        return CupertinoTabView(
          builder: (tabContext) {
            // Provide Material context with theme for child widgets
            return Theme(
              data: theme,
              child: _buildCurrentScreen(),
            );
          },
        );
      },
    );
  }

  /// Build Android-style standard bottom navigation
  Widget _buildAndroidBottomNav(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.05, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            ),
          );
        },
        child: Container(
          key: ValueKey<int>(_selectedIndex),
          child: _buildCurrentScreen(),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: theme.colorScheme.surface,
        selectedItemColor: theme.colorScheme.primary,
        unselectedItemColor: theme.colorScheme.onSurfaceVariant,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        showUnselectedLabels: true,
        elevation: 8,
        items: _navItems.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final isSelected = _selectedIndex == index;

          return BottomNavigationBarItem(
            icon: _AnimatedNavIcon(
              key: ValueKey('nav_icon_$index'),
              iconName: item.icon,
              isSelected: isSelected,
            ),
            activeIcon: _AnimatedNavIcon(
              key: ValueKey('nav_icon_active_$index'),
              iconName: item.activeIcon,
              isSelected: isSelected,
            ),
            label: item.label,
          );
        }).toList(),
      ),
    );
  }
}

class _NavItem {
  final String icon;
  final String activeIcon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

/// Animated navigation icon for iOS with bounce effect
class _AnimatedNavIcon extends StatefulWidget {
  final String iconName;
  final bool isSelected;

  const _AnimatedNavIcon({
    super.key,
    required this.iconName,
    required this.isSelected,
  });

  @override
  State<_AnimatedNavIcon> createState() => _AnimatedNavIconState();
}

class _AnimatedNavIconState extends State<_AnimatedNavIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.8)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.8, end: 1.15)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.15, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 30,
      ),
    ]).animate(_controller);

    // Trigger animation on mount if selected (for activeIcon)
    if (widget.isSelected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _controller.forward(from: 0.0);
        }
      });
    }
  }

  @override
  void didUpdateWidget(_AnimatedNavIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Trigger animation when becoming selected
    if (widget.isSelected && !oldWidget.isSelected) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: widget.isSelected ? 1.0 : 0.9,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AppSvgIcon(
          iconName: widget.iconName,
          size: 24,
        ),
      ),
    );
  }
}
