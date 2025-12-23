import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_gestures.dart';
import '../../domain/entities/group_member.dart';

class GroupMemberItem extends StatelessWidget {
  final GroupMember member;
  final VoidCallback? onTap;

  const GroupMemberItem({super.key, required this.member, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard.outlined(
      padding: EdgeInsets.zero,
      child: AppGestures(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Avatar with gradient border
              Container(
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(2),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  backgroundImage:
                      member.avatar != null && member.avatar!.isNotEmpty
                      ? CachedNetworkImageProvider(member.avatar!)
                      : null,
                  child: member.avatar == null || member.avatar!.isEmpty
                      ? Text(
                          member.username.isNotEmpty
                              ? member.username[0].toUpperCase()
                              : 'U',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: theme.colorScheme.onSurface,
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.displayName ?? member.username,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@${member.username}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              // Role badge
              _buildRoleBadge(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleBadge(ThemeData theme) {
    String label;
    Color color;

    switch (member.role) {
      case MemberRole.admin:
        label = 'Admin';
        color = AppColors.solanaPurple;
        break;
      case MemberRole.moderator:
        label = 'Mod';
        color = AppColors.success;
        break;
      case MemberRole.member:
        return const SizedBox.shrink();
    }

    return AppBadge(
      backgroundColor: color.withValues(alpha: 0.1),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
