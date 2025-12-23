import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sotalk/core/widgets/app_button.dart';
import 'package:sotalk/core/widgets/app_card.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../../../../injection.dart';
import '../bloc/group_bloc.dart';
import '../bloc/group_event.dart';
import '../bloc/group_state.dart';
import '../widgets/group_card.dart';

class GroupListPage extends StatelessWidget {
  const GroupListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider(
      create: (_) => getIt<GroupBloc>()..add(const LoadUserGroups()),
      child: AdaptiveScaffold(
        title: 'Groups',
        actions: [
          AppIconButton(
            icon: const AppSvgIcon(iconName: AppIcons.search, size: 20),
            onPressed: () {
              // TODO: Search
            },
          ),
          AppIconButton(
            icon: const AppSvgIcon(iconName: AppIcons.add, size: 20),
            onPressed: () {
              context.push('/groups/create');
            },
          ),
        ],
        body: BlocBuilder<GroupBloc, GroupState>(
          builder: (context, state) {
            if (state is GroupLoading) {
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
                      'Loading groups...',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );
            }

            if (state is GroupError) {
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
                          'Failed to load groups',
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
                          onPressed: () => context.read<GroupBloc>().add(
                            const LoadUserGroups(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            if (state is GroupsLoaded) {
              if (state.groups.isEmpty) {
                return AppEmptyState(
                  icon: AppIcons.group,
                  title: 'No Groups',
                  description: 'Create a group to get started',
                  actionLabel: 'Create Group',
                  onAction: () => context.push('/groups/create'),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<GroupBloc>().add(const LoadUserGroups());
                },
                color: AppColors.solanaPurple,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.groups.length,
                  itemBuilder: (context, index) {
                    final group = state.groups[index];
                    return GroupCard(
                      group: group,
                      onTap: () => context.push('/groups/${group.id}'),
                    );
                  },
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
