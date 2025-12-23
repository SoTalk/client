import 'package:flutter/material.dart';
import 'package:sotalk/core/widgets/app_empty_state.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_gestures.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';

/// Status page - WhatsApp style stories
class StatusPage extends StatelessWidget {
  const StatusPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AdaptiveScaffold(
      title: 'Status',
      actions: [
        AppIconButton(
          icon: AppSvgIcon(iconName: AppIcons.moreVert, size: 22),
          onPressed: () {
            // TODO: More options
          },
        ),
      ],
      body: ListView(
        children: [
          // My Status Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My status',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                AppGestures(
                  onTap: () {
                    // TODO: Add status
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: AppColors.solanaPurple
                                  .withOpacity(0.2),
                              child: AppSvgIcon(
                                iconName: AppIcons.user,
                                color: AppColors.solanaPurple,
                                size: 28,
                              ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surface,
                                  shape: BoxShape.circle,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    gradient: AppColors.solanaGradient,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const AppSvgIcon(
                                    iconName: AppIcons.add,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'My status',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Tap to add status update',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Divider(
            height: 1,
            thickness: 8,
            color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
          ),

          // Recent Updates Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recent updates',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                // Empty state for now
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: AppEmptyState(
                      icon: AppIcons.circleOutlined,
                      title: 'No recent updates',
                      description: 'Status from your contacts will appear here',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'edit_status',
            mini: true,
            onPressed: () {
              // TODO: Edit status
            },
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            child: const AppSvgIcon(iconName: AppIcons.edit, size: 20),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'camera_status',
            onPressed: () {
              // TODO: Camera
            },
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppColors.solanaGradient,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: AppSvgIcon(
                  iconName: AppIcons.camera,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
