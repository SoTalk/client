import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_colors.dart';

/// Reusable user avatar with online status indicator and optional username
/// Modern, professional design. Can be used in chat AppBar, conversations list, group members, etc.
class UserAvatarWithStatus extends StatelessWidget {
  final String username;
  final String? avatarUrl;
  final bool isOnline;
  final double size;
  final bool showUsername;
  final bool showGradientBorder;
  final bool showOnlineIndicator;
  final TextStyle? usernameStyle;
  final VoidCallback? onTap;

  const UserAvatarWithStatus({
    super.key,
    required this.username,
    this.avatarUrl,
    this.isOnline = false,
    this.size = 40,
    this.showUsername = false,
    this.showGradientBorder = true,
    this.showOnlineIndicator = true,
    this.usernameStyle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar with gradient border and online indicator
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: showGradientBorder
                    ? BoxDecoration(
                        gradient: AppColors.solanaGradient,
                        shape: BoxShape.circle,
                      )
                    : null,
                padding: showGradientBorder ? const EdgeInsets.all(2) : null,
                child: CircleAvatar(
                  radius: size / 2,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  backgroundImage: avatarUrl != null && avatarUrl!.isNotEmpty
                      ? CachedNetworkImageProvider(avatarUrl!)
                      : null,
                  child: avatarUrl == null || avatarUrl!.isEmpty
                      ? Text(
                          username.isNotEmpty
                              ? username.substring(0, 1).toUpperCase()
                              : 'U',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: size * 0.4,
                            color: theme.colorScheme.onSurface,
                          ),
                        )
                      : null,
                ),
              ),
              // Online status indicator
              if (showOnlineIndicator && isOnline)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: size * 0.3,
                    height: size * 0.3,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.online,
                      border: Border.all(
                        color: theme.colorScheme.surface,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          // Username (optional)
          if (showUsername) ...[
            SizedBox(width: size * 0.25),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  username,
                  style: usernameStyle ??
                      TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (showOnlineIndicator)
                  Text(
                    isOnline ? 'online' : 'offline',
                    style: TextStyle(
                      fontSize: 12,
                      color: isOnline
                          ? AppColors.online
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact version for lists (horizontal layout)
class UserAvatarWithStatusCompact extends StatelessWidget {
  final String username;
  final String? avatarUrl;
  final bool isOnline;
  final double size;
  final VoidCallback? onTap;

  const UserAvatarWithStatusCompact({
    super.key,
    required this.username,
    this.avatarUrl,
    this.isOnline = false,
    this.size = 40,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return UserAvatarWithStatus(
      username: username,
      avatarUrl: avatarUrl,
      isOnline: isOnline,
      size: size,
      showUsername: false,
      showGradientBorder: true,
      showOnlineIndicator: true,
      onTap: onTap,
    );
  }
}

/// Full version for chat headers (with username and status text)
class UserAvatarWithStatusFull extends StatelessWidget {
  final String username;
  final String? avatarUrl;
  final bool isOnline;
  final double size;
  final VoidCallback? onTap;

  const UserAvatarWithStatusFull({
    super.key,
    required this.username,
    this.avatarUrl,
    this.isOnline = false,
    this.size = 36,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return UserAvatarWithStatus(
      username: username,
      avatarUrl: avatarUrl,
      isOnline: isOnline,
      size: size,
      showUsername: true,
      showGradientBorder: true,
      showOnlineIndicator: true,
      onTap: onTap,
    );
  }
}
