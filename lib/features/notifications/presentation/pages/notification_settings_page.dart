import 'package:flutter/material.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/constants/app_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:compact_toast/compact_toast.dart';
import 'package:sotalk/core/theme/app_theme.dart';
import 'package:sotalk/core/widgets/settings/settings_widgets.dart';
import 'package:sotalk/core/widgets/adaptive/adaptive_scaffold.dart';
import 'package:sotalk/injection.dart';

import '../bloc/notification_bloc.dart';
import '../bloc/notification_event.dart';
import '../bloc/notification_state.dart';

class NotificationSettingsPage extends StatelessWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider(
      create: (_) =>
          getIt<NotificationBloc>()..add(const LoadNotificationSettingsEvent()),
      child: BlocConsumer<NotificationBloc, NotificationState>(
        listener: (context, state) {
          if (state is NotificationSettingsUpdated) {
            CompactToast.success(
              context,
              message: state.message,
              duration: const Duration(seconds: 1),
            );
          } else if (state is NotificationError) {
            CompactToast.error(context, message: state.message);
          }
        },
        builder: (context, state) {
          if (state is NotificationSettingsLoading) {
            return AdaptiveScaffold(
              title: 'Notifications',
              body: _buildShimmerLoading(),
            );
          }

          if (state is! NotificationSettingsLoaded &&
              state is! NotificationSettingsUpdated) {
            return AdaptiveScaffold(
              title: 'Notifications',
              body: Center(
                child: Text(
                  'Failed to load settings',
                  style: theme.textTheme.displayMedium,
                ),
              ),
            );
          }

          final settings = state is NotificationSettingsLoaded
              ? state.settings
              : state is NotificationSettingsUpdated
              ? state.settings
              : null;

          if (settings == null) {
            return const AdaptiveScaffold(
              title: 'Notifications',
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return AdaptiveScaffold(
            title: 'Notifications',
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SettingsSectionHeader(title: 'Content Notifications'),
                SettingsCard(
                  children: [
                    SettingsSwitchTile(
                      icon: AppIcons.messageSquare,
                      title: 'Messages',
                      subtitle: 'Notify me when I receive new messages',
                      value: settings.messagesEnabled,
                      onChanged: (value) {
                        context.read<NotificationBloc>().add(
                          UpdateNotificationSettingsEvent(
                            messagesEnabled: value,
                          ),
                        );
                      },
                    ),
                    SettingsSwitchTile(
                      icon: AppIcons.users,
                      title: 'Groups',
                      subtitle: 'Notify me about group messages',
                      value: settings.groupsEnabled,
                      onChanged: (value) {
                        context.read<NotificationBloc>().add(
                          UpdateNotificationSettingsEvent(groupsEnabled: value),
                        );
                      },
                    ),
                    SettingsSwitchTile(
                      icon: AppIcons.radio,
                      title: 'Channels',
                      subtitle: 'Notify me about channel posts',
                      value: settings.channelsEnabled,
                      onChanged: (value) {
                        context.read<NotificationBloc>().add(
                          UpdateNotificationSettingsEvent(
                            channelsEnabled: value,
                          ),
                        );
                      },
                    ),
                    SettingsSwitchTile(
                      icon: AppIcons.coins,
                      title: 'Payments',
                      subtitle: 'Notify me about payments and transfers',
                      value: settings.paymentsEnabled,
                      onChanged: (value) {
                        context.read<NotificationBloc>().add(
                          UpdateNotificationSettingsEvent(
                            paymentsEnabled: value,
                          ),
                        );
                      },
                    ),
                  ],
                ),

                AppSpacing.gapV16,

                SettingsSectionHeader(title: 'Interactions'),
                SettingsCard(
                  children: [
                    SettingsSwitchTile(
                      icon: AppIcons.atSign,
                      title: 'Mentions',
                      subtitle: 'Notify me when someone mentions me',
                      value: settings.mentionsEnabled,
                      onChanged: (value) {
                        context.read<NotificationBloc>().add(
                          UpdateNotificationSettingsEvent(
                            mentionsEnabled: value,
                          ),
                        );
                      },
                    ),
                    SettingsSwitchTile(
                      icon: AppIcons.heart,
                      title: 'Reactions',
                      subtitle: 'Notify me when someone reacts to my messages',
                      value: settings.reactionsEnabled,
                      onChanged: (value) {
                        context.read<NotificationBloc>().add(
                          UpdateNotificationSettingsEvent(
                            reactionsEnabled: value,
                          ),
                        );
                      },
                    ),
                  ],
                ),

                AppSpacing.gapV16,

                SettingsSectionHeader(title: 'Sound & Vibration'),
                SettingsCard(
                  children: [
                    SettingsSwitchTile(
                      icon: AppIcons.volume,
                      title: 'Sound',
                      subtitle: 'Play sound for notifications',
                      value: settings.soundEnabled,
                      onChanged: (value) {
                        context.read<NotificationBloc>().add(
                          UpdateNotificationSettingsEvent(soundEnabled: value),
                        );
                      },
                    ),
                    SettingsSwitchTile(
                      icon: AppIcons.smartphone,
                      title: 'Vibration',
                      subtitle: 'Vibrate for notifications',
                      value: settings.vibrationEnabled,
                      onChanged: (value) {
                        context.read<NotificationBloc>().add(
                          UpdateNotificationSettingsEvent(
                            vibrationEnabled: value,
                          ),
                        );
                      },
                    ),
                  ],
                ),

                AppSpacing.gapV24,
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SettingsSectionHeaderShimmer(),
        SettingsCard(
          children: [
            const SettingsSwitchTileShimmer(hasSubtitle: true),
            const SettingsSwitchTileShimmer(hasSubtitle: true),
            const SettingsSwitchTileShimmer(hasSubtitle: true),
            const SettingsSwitchTileShimmer(hasSubtitle: true),
          ],
        ),

        AppSpacing.gapV16,

        const SettingsSectionHeaderShimmer(),
        SettingsCard(
          children: [
            const SettingsSwitchTileShimmer(hasSubtitle: true),
            const SettingsSwitchTileShimmer(hasSubtitle: true),
          ],
        ),

        AppSpacing.gapV16,

        const SettingsSectionHeaderShimmer(),
        SettingsCard(
          children: [
            const SettingsSwitchTileShimmer(hasSubtitle: true),
            const SettingsSwitchTileShimmer(hasSubtitle: true),
          ],
        ),

        AppSpacing.gapV24,
      ],
    );
  }
}
