import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sotalk/core/widgets/app_button.dart';
import 'package:sotalk/core/widgets/app_card.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/adaptive/adaptive_text_field.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../../../../injection.dart';
import '../bloc/channel_bloc.dart';
import '../bloc/channel_event.dart';
import '../bloc/channel_state.dart';
import '../widgets/channel_card.dart';

class ChannelListPage extends StatefulWidget {
  const ChannelListPage({super.key});

  @override
  State<ChannelListPage> createState() => _ChannelListPageState();
}

class _ChannelListPageState extends State<ChannelListPage> {
  final _searchController = TextEditingController();
  String _selectedTab = 'explore';

  void _onTabChanged(String tab) {
    setState(() {
      _selectedTab = tab;
    });
    if (tab == 'explore') {
      context.read<ChannelBloc>().add(const LoadPublicChannels());
    } else {
      context.read<ChannelBloc>().add(const LoadSubscribedChannels());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildChannelList(BuildContext context, int tabIndex) {
    final theme = Theme.of(context);

    return BlocBuilder<ChannelBloc, ChannelState>(
      builder: (context, state) {
        if (state is ChannelLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.solanaPurple,
                    ),
                  ),
                ),
                AppSpacing.gapV16,
                Text(
                  'Loading channels...',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        }

        if (state is ChannelError) {
          return Center(
            child: Padding(
              padding: AppSpacing.paddingH24,
              child: AppCard(
                padding: AppSpacing.paddingH24,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: AppSpacing.paddingH12,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: AppSvgIcon(
                        iconName: AppIcons.errorOutline,
                        size: 32,
                        color: theme.colorScheme.error,
                      ),
                    ),
                    AppSpacing.gapV16,
                    Text(
                      'Failed to load channels',
                      style: theme.textTheme.headlineSmall,
                    ),
                    AppSpacing.gapV8,
                    Text(
                      state.message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    AppSpacing.gapV24,
                    AppButton(
                      icon: AppIcons.refresh,
                      text: 'Retry',
                      onPressed: () {
                        if (tabIndex == 0) {
                          context.read<ChannelBloc>().add(
                            const LoadPublicChannels(),
                          );
                        } else {
                          context.read<ChannelBloc>().add(
                            const LoadSubscribedChannels(),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (state is ChannelsLoaded || state is ChannelSearchResults) {
          final channels = state is ChannelsLoaded
              ? state.channels
              : (state as ChannelSearchResults).results;

          if (channels.isEmpty) {
            return Center(
              child: Padding(
                padding: AppSpacing.paddingH24,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: AppSpacing.paddingH24,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      child: AppSvgIcon(
                        iconName: AppIcons.campaign,
                        size: 48,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    AppSpacing.gapV24,
                    Text(
                      'No Channels',
                      style: theme.textTheme.headlineMedium,
                    ),
                    AppSpacing.gapV8,
                    Text(
                      tabIndex == 0
                          ? 'No public channels available'
                          : 'You haven\'t subscribed to any channels yet',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (tabIndex == 0) ...[
                      AppSpacing.gapV24,
                      AppButton(
                        icon: AppIcons.add,
                        text: 'Create Channel',
                        onPressed: () => context.push('/channels/create'),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              if (tabIndex == 0) {
                context.read<ChannelBloc>().add(const LoadPublicChannels());
              } else {
                context.read<ChannelBloc>().add(const LoadSubscribedChannels());
              }
            },
            color: AppColors.solanaPurple,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: channels.length,
              itemBuilder: (context, index) {
                final channel = channels[index];
                return ChannelCard(
                  channel: channel,
                  onTap: () => context.push('/channels/${channel.username}'),
                );
              },
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isExploreTab = _selectedTab == 'explore';

    return BlocProvider(
      create: (_) => getIt<ChannelBloc>()..add(const LoadPublicChannels()),
      child: AdaptiveScaffold(
        title: 'Channels',
        actions: [
          AppIconButton(
            icon: const AppSvgIcon(iconName: AppIcons.add, size: 20),
            onPressed: () => context.push('/channels/create'),
          ),
        ],
        body: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: AdaptiveTextField(
                controller: _searchController,
                placeholder: 'Search channels...',
                prefix: const AppSvgIcon(iconName: AppIcons.search, size: 18),
                onChanged: (value) {
                  if (value.trim().isNotEmpty) {
                    context.read<ChannelBloc>().add(SearchChannelsEvent(value));
                  } else if (isExploreTab) {
                    context.read<ChannelBloc>().add(const LoadPublicChannels());
                  } else {
                    context.read<ChannelBloc>().add(
                      const LoadSubscribedChannels(),
                    );
                  }
                },
              ),
            ),

            // Tabs
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _onTabChanged('explore'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          gradient: _selectedTab == 'explore'
                              ? AppColors.solanaGradient
                              : null,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AppSvgIcon(
                              iconName: AppIcons.explore,
                              size: 16,
                              color: _selectedTab == 'explore'
                                  ? Colors.white
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Explore',
                              style: TextStyle(
                                color: _selectedTab == 'explore'
                                    ? Colors.white
                                    : theme.colorScheme.onSurfaceVariant,
                                fontWeight: _selectedTab == 'explore'
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _onTabChanged('subscribed'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          gradient: _selectedTab == 'subscribed'
                              ? AppColors.solanaGradient
                              : null,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AppSvgIcon(
                              iconName: AppIcons.bookmark,
                              size: 16,
                              color: _selectedTab == 'subscribed'
                                  ? Colors.white
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Subscribed',
                              style: TextStyle(
                                color: _selectedTab == 'subscribed'
                                    ? Colors.white
                                    : theme.colorScheme.onSurfaceVariant,
                                fontWeight: _selectedTab == 'subscribed'
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            AppSpacing.gapV16,

            // Tab Content
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _buildChannelList(context, isExploreTab ? 0 : 1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
