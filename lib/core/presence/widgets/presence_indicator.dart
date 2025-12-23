import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../presence_bloc.dart';
import '../presence_state.dart';

/// Presence indicator widget showing online/offline status
class PresenceIndicator extends StatelessWidget {
  final String userId;
  final double size;
  final bool showBorder;

  const PresenceIndicator({
    super.key,
    required this.userId,
    this.size = 12,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<PresenceBloc, PresenceState>(
      builder: (context, state) {
        if (state is! PresenceLoaded) {
          return const SizedBox.shrink();
        }

        final presence = state.getUserPresence(userId);
        if (presence == null) {
          return const SizedBox.shrink();
        }

        final isOnline = presence.status == UserPresenceStatus.online;
        final isAway = presence.status == UserPresenceStatus.away;

        // Don't show indicator for offline users
        if (presence.status == UserPresenceStatus.offline) {
          return const SizedBox.shrink();
        }

        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isOnline
                ? const Color(0xFF4CAF50) // Green for online
                : (isAway ? const Color(0xFFFFA726) : Colors.grey), // Orange for away
            border: showBorder
                ? Border.all(
                    color: theme.colorScheme.surface,
                    width: 2,
                  )
                : null,
          ),
        );
      },
    );
  }
}

/// Presence status text (e.g., "online", "last seen 5 minutes ago")
class PresenceStatusText extends StatelessWidget {
  final String userId;
  final TextStyle? style;

  const PresenceStatusText({
    super.key,
    required this.userId,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<PresenceBloc, PresenceState>(
      builder: (context, state) {
        if (state is! PresenceLoaded) {
          return const SizedBox.shrink();
        }

        final presence = state.getUserPresence(userId);
        if (presence == null) {
          return const SizedBox.shrink();
        }

        final statusText = _getStatusText(presence);

        return Text(
          statusText,
          style: style ??
              TextStyle(
                fontSize: 13,
                color: presence.status == UserPresenceStatus.online
                    ? const Color(0xFF4CAF50)
                    : theme.colorScheme.onSurfaceVariant,
              ),
        );
      },
    );
  }

  String _getStatusText(UserPresence presence) {
    switch (presence.status) {
      case UserPresenceStatus.online:
        return 'online';
      case UserPresenceStatus.away:
        return 'away';
      case UserPresenceStatus.offline:
        if (presence.lastSeen != null) {
          return _getLastSeenText(presence.lastSeen!);
        }
        return 'offline';
    }
  }

  String _getLastSeenText(DateTime lastSeen) {
    final now = DateTime.now();
    final difference = now.difference(lastSeen);

    if (difference.inMinutes < 1) {
      return 'last seen just now';
    } else if (difference.inMinutes < 60) {
      return 'last seen ${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return 'last seen ${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return 'last seen ${difference.inDays}d ago';
    } else {
      return 'last seen ${lastSeen.day}/${lastSeen.month}/${lastSeen.year}';
    }
  }
}
