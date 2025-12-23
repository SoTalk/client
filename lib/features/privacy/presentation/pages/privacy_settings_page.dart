import 'package:flutter/material.dart' hide Visibility;
import '../../../../core/widgets/app_svg_icon.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:compact_toast/compact_toast.dart';
import 'package:sotalk/core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/settings/settings_widgets.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../../../../injection.dart';
import '../../domain/entities/privacy_settings.dart';
import '../bloc/privacy_bloc.dart';
import '../bloc/privacy_event.dart';
import '../bloc/privacy_state.dart';

class PrivacySettingsPage extends StatelessWidget {
  const PrivacySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider(
      create: (_) => getIt<PrivacyBloc>()..add(const LoadPrivacySettings()),
      child: AdaptiveScaffold(
        title: 'Privacy Settings',
        body: BlocConsumer<PrivacyBloc, PrivacyState>(
          listener: (context, state) {
            if (state is PrivacySettingsUpdated) {
              CompactToast.success(
                context,
                message: 'Saved',
                duration: const Duration(seconds: 1),
              );
            } else if (state is PrivacyError) {
              CompactToast.error(context, message: state.message);
            }
          },
          builder: (context, state) {
            if (state is PrivacyLoading && state is! PrivacySettingsLoaded) {
              return _buildShimmerLoading();
            }

            if (state is PrivacySettingsLoaded ||
                state is PrivacySettingsUpdated) {
              final settings = state is PrivacySettingsLoaded
                  ? state.settings
                  : (state as PrivacySettingsUpdated).settings;

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const SizedBox(height: 8),
                  SettingsSectionHeader(title: 'Who can see my...'),
                  SettingsCard(
                    children: [
                      SettingsSelectionTile<Visibility>(
                        icon: AppIcons.user,
                        title: 'Profile Photo',
                        value: settings.profilePhotoVisibility,
                        items: Visibility.values,
                        itemLabel: _visibilityLabel,
                        onChanged: (value) {
                          if (value != null) {
                            context.read<PrivacyBloc>().add(
                              UpdatePrivacySettingsEvent(
                                profilePhotoVisibility: value,
                              ),
                            );
                          }
                        },
                      ),
                      SettingsSelectionTile<Visibility>(
                        icon: AppIcons.clock,
                        title: 'Last Seen',
                        value: settings.lastSeenVisibility,
                        items: Visibility.values,
                        itemLabel: _visibilityLabel,
                        onChanged: (value) {
                          if (value != null) {
                            context.read<PrivacyBloc>().add(
                              UpdatePrivacySettingsEvent(
                                lastSeenVisibility: value,
                              ),
                            );
                          }
                        },
                      ),
                      SettingsSelectionTile<Visibility>(
                        icon: AppIcons.info,
                        title: 'Status',
                        value: settings.statusVisibility,
                        items: Visibility.values,
                        itemLabel: _visibilityLabel,
                        onChanged: (value) {
                          if (value != null) {
                            context.read<PrivacyBloc>().add(
                              UpdatePrivacySettingsEvent(
                                statusVisibility: value,
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SettingsSectionHeader(title: 'Messaging'),
                  SettingsCard(
                    children: [
                      SettingsSwitchTile(
                        icon: AppIcons.check,
                        title: 'Read Receipts',
                        subtitle:
                            'If turned off, you won\'t see read receipts from others',
                        value: settings.readReceiptsEnabled,
                        onChanged: (value) {
                          context.read<PrivacyBloc>().add(
                            UpdatePrivacySettingsEvent(
                              readReceiptsEnabled: value,
                            ),
                          );
                        },
                      ),
                      SettingsSwitchTile(
                        icon: AppIcons.penLine,
                        title: 'Typing Indicator',
                        subtitle: 'Show when you are typing a message',
                        value: settings.typingIndicatorEnabled,
                        onChanged: (value) {
                          context.read<PrivacyBloc>().add(
                            UpdatePrivacySettingsEvent(
                              typingIndicatorEnabled: value,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SettingsSectionHeader(title: 'Blocked Users'),
                  SettingsCard(
                    children: [
                      SettingsTile(
                        icon: AppIcons.ban,
                        title: 'Blocked Users',
                        subtitle: 'Manage blocked users',
                        onTap: () => context.push('/privacy/blocked-users'),
                        textColor: AppColors.error,
                        iconColor: AppColors.error,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 8),
        const SettingsSectionHeaderShimmer(),
        SettingsCard(
          children: [
            const SettingsSelectionTileShimmer(),
            const SettingsSelectionTileShimmer(),
            const SettingsSelectionTileShimmer(),
          ],
        ),
        const SizedBox(height: 24),
        const SettingsSectionHeaderShimmer(),
        SettingsCard(
          children: [
            const SettingsSwitchTileShimmer(hasSubtitle: true),
            const SettingsSwitchTileShimmer(hasSubtitle: true),
          ],
        ),
        const SizedBox(height: 24),
        const SettingsSectionHeaderShimmer(),
        SettingsCard(children: [const SettingsTileShimmer(hasSubtitle: true)]),
        const SizedBox(height: 24),
      ],
    );
  }

  String _visibilityLabel(Visibility visibility) {
    switch (visibility) {
      case Visibility.everyone:
        return 'Everyone';
      case Visibility.contacts:
        return 'Contacts';
      case Visibility.nobody:
        return 'Nobody';
    }
  }
}
