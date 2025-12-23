import 'package:flutter/material.dart';
import 'package:sotalk/core/widgets/app_button.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/constants/app_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:compact_toast/compact_toast.dart';
import 'package:compact_dialog/compact_dialog.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../../../../injection.dart';
import '../../domain/entities/group_member.dart';
import '../../domain/entities/group_settings.dart';
import '../bloc/group_bloc.dart';
import '../bloc/group_event.dart';
import '../bloc/group_state.dart';
import '../widgets/group_member_item.dart';
import 'package:cached_network_image/cached_network_image.dart';

class GroupDetailsPage extends StatelessWidget {
  final String groupId;

  const GroupDetailsPage({super.key, required this.groupId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider(
      create: (_) => getIt<GroupBloc>()..add(LoadGroupDetails(groupId)),
      child: AdaptiveScaffold(
        title: 'Group Details',
        actions: [
          AppIconButton(
            icon: AppSvgIcon(iconName: AppIcons.dot, size: 20),
            onPressed: () => _showGroupMenu(context),
          ),
        ],
        body: BlocConsumer<GroupBloc, GroupState>(
          listener: (context, state) {
            if (state is GroupError) {
              CompactToast.error(context, message: state.message);
            } else if (state is MemberAdded) {
              CompactToast.success(
                context,
                message: 'Member added successfully',
              );
              context.read<GroupBloc>().add(LoadGroupDetails(groupId));
            } else if (state is MemberRemoved) {
              CompactToast.success(
                context,
                message: 'Member removed successfully',
              );
              context.read<GroupBloc>().add(LoadGroupDetails(groupId));
            } else if (state is MemberRoleUpdated) {
              CompactToast.success(
                context,
                message: 'Member role updated successfully',
              );
              context.read<GroupBloc>().add(LoadGroupDetails(groupId));
            } else if (state is GroupSettingsUpdated) {
              CompactToast.success(
                context,
                message: 'Group settings updated successfully',
              );
              context.read<GroupBloc>().add(LoadGroupDetails(groupId));
            } else if (state is GroupDeleted || state is GroupLeft) {
              context.pop();
            }
          },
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
                      'Loading group details...',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );
            }

            if (state is GroupDetailsLoaded) {
              final group = state.group;
              final members = state.members;

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Group header
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: AppColors.solanaGradient.scale(0.15),
                      ),
                      child: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              gradient: AppColors.solanaGradient,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.solanaPurple.withValues(alpha: 0.4),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(3),
                            child: CircleAvatar(
                              radius: 36,
                              backgroundImage: group.avatar != null
                                  ? CachedNetworkImageProvider(group.avatar!)
                                  : null,
                              child: group.avatar == null
                                  ? const AppSvgIcon(
                                      iconName: AppIcons.users,
                                      size: 36,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                          ),
                          AppSpacing.gapV16,
                          Text(
                            group.name,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (group.description != null) ...[
                            AppSpacing.gapV8,
                            Text(
                              group.description!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                          AppSpacing.gapV16,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _InfoChip(
                                theme: theme,
                                iconName: AppIcons.users,
                                label: '${group.memberCount} members',
                              ),
                              const SizedBox(width: 12),
                              _InfoChip(
                                theme: theme,
                                iconName: AppIcons.userPlus,
                                label: 'Max ${group.maxMembers}',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Members section
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Members',
                                style: theme.textTheme.headlineSmall,
                              ),
                              AppButton.outline(
                                size: AppButtonSize.small,
                                icon: AppIcons.userPlus,
                                text: 'Add',
                                onPressed: () =>
                                    _showAddMemberDialog(context, groupId),
                              ),
                            ],
                          ),
                          AppSpacing.gapV16,
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: members.length,
                            separatorBuilder: (_, __) => AppSpacing.gapV8,
                            itemBuilder: (context, index) {
                              final member = members[index];
                              return GroupMemberItem(
                                member: member,
                                onTap: () => _showMemberMenu(context, member),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  void _showGroupMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (modalContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const AppSvgIcon(iconName: AppIcons.messageCircle),
              title: const Text('New Chat'),
              onTap: () {
                Navigator.pop(modalContext);
                // Navigate to conversations page (chat list)
                context.go('/conversations');
              },
            ),
            ListTile(
              leading: const AppSvgIcon(iconName: AppIcons.pen),
              title: const Text('Edit Group'),
              onTap: () {
                Navigator.pop(modalContext);
                // TODO: Navigate to edit group page
                CompactToast.info(context, message: 'Edit group coming soon');
              },
            ),
            ListTile(
              leading: const AppSvgIcon(iconName: AppIcons.settings),
              title: const Text('Group Settings'),
              onTap: () {
                Navigator.pop(modalContext);
                _showGroupSettingsDialog(context);
              },
            ),
            ListTile(
              leading: const AppSvgIcon(iconName: AppIcons.logOut),
              title: const Text('Leave Group'),
              onTap: () {
                Navigator.pop(modalContext);
                _showLeaveGroupConfirmation(context);
              },
            ),
            ListTile(
              leading: const AppSvgIcon(
                iconName: AppIcons.trash,
                color: AppColors.error,
              ),
              title: const Text(
                'Delete Group',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () {
                Navigator.pop(modalContext);
                _showDeleteConfirmation(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showMemberMenu(BuildContext context, member) {
    showModalBottomSheet(
      context: context,
      builder: (modalContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const AppSvgIcon(iconName: AppIcons.messageCircle),
              title: const Text('Send Message'),
              onTap: () {
                Navigator.pop(modalContext);
                // TODO: Navigate to DM with this member
                CompactToast.info(context, message: 'Direct message coming soon');
              },
            ),
            if (member.canEditInfo)
              ListTile(
                leading: const AppSvgIcon(iconName: AppIcons.shield),
                title: const Text('Change Role'),
                onTap: () {
                  Navigator.pop(modalContext);
                  _showChangeRoleDialog(context, member);
                },
              ),
            if (member.canRemoveMembers)
              ListTile(
                leading: const AppSvgIcon(
                  iconName: AppIcons.userMinus,
                  color: AppColors.error,
                ),
                title: const Text(
                  'Remove from Group',
                  style: TextStyle(color: AppColors.error),
                ),
                onTap: () {
                  Navigator.pop(modalContext);
                  _showRemoveMemberConfirmation(context, member);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    CompactDialog.showDestructive(
      context: context,
      title: 'Delete Group',
      description:
          'Are you sure you want to delete this group? This action cannot be undone.',
      primaryButtonText: 'Delete',
      secondaryButtonText: 'Cancel',
      onConfirm: () {
        context.read<GroupBloc>().add(DeleteGroupEvent(groupId));
      },
    );
  }

  void _showAddMemberDialog(BuildContext context, String groupId) async {
    final userId = await CompactDialog.showInput(
      context: context,
      title: 'Add Member',
      description: 'Enter the user ID to add to this group',
      hint: 'User ID',
      primaryButtonText: 'Add',
      secondaryButtonText: 'Cancel',
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'User ID cannot be empty';
        }
        return null;
      },
    );

    if (userId != null && userId.trim().isNotEmpty) {
      context.read<GroupBloc>().add(
        AddMemberEvent(groupId: groupId, userId: userId.trim()),
      );
    }
  }

  void _showLeaveGroupConfirmation(BuildContext context) {
    CompactDialog.showDestructive(
      context: context,
      title: 'Leave Group',
      description:
          'Are you sure you want to leave this group? You will no longer receive messages from this group.',
      primaryButtonText: 'Leave',
      secondaryButtonText: 'Cancel',
      onConfirm: () {
        context.read<GroupBloc>().add(LeaveGroupEvent(groupId));
      },
    );
  }

  void _showRemoveMemberConfirmation(BuildContext context, member) {
    CompactDialog.showDestructive(
      context: context,
      title: 'Remove Member',
      description:
          'Are you sure you want to remove ${member.username ?? "this member"} from the group?',
      primaryButtonText: 'Remove',
      secondaryButtonText: 'Cancel',
      onConfirm: () {
        context.read<GroupBloc>().add(
          RemoveMemberEvent(groupId: groupId, userId: member.userId),
        );
      },
    );
  }

  void _showChangeRoleDialog(BuildContext context, member) {
    showModalBottomSheet(
      context: context,
      builder: (modalContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Change Role for ${member.username ?? "Member"}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ListTile(
              leading: const AppSvgIcon(iconName: AppIcons.shield),
              title: const Text('Admin'),
              subtitle: const Text('Can manage group settings and members'),
              onTap: () {
                Navigator.pop(modalContext);
                context.read<GroupBloc>().add(
                      UpdateMemberRoleEvent(
                        groupId: groupId,
                        userId: member.userId,
                        role: MemberRole.admin,
                      ),
                    );
              },
            ),
            ListTile(
              leading: const AppSvgIcon(iconName: AppIcons.shield),
              title: const Text('Moderator'),
              subtitle: const Text('Can remove members and manage content'),
              onTap: () {
                Navigator.pop(modalContext);
                context.read<GroupBloc>().add(
                      UpdateMemberRoleEvent(
                        groupId: groupId,
                        userId: member.userId,
                        role: MemberRole.moderator,
                      ),
                    );
              },
            ),
            ListTile(
              leading: const AppSvgIcon(iconName: AppIcons.user),
              title: const Text('Member'),
              subtitle: const Text('Regular group member'),
              onTap: () {
                Navigator.pop(modalContext);
                context.read<GroupBloc>().add(
                      UpdateMemberRoleEvent(
                        groupId: groupId,
                        userId: member.userId,
                        role: MemberRole.member,
                      ),
                    );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showGroupSettingsDialog(BuildContext context) async {
    final state = context.read<GroupBloc>().state;
    if (state is! GroupDetailsLoaded) return;

    final group = state.group;
    final settings = group.settings != null
        ? GroupSettings.fromJson(group.settings!)
        : const GroupSettings();

    final result = await showDialog<GroupSettings>(
      context: context,
      builder: (dialogContext) => _GroupSettingsDialog(
        currentSettings: settings,
      ),
    );

    if (result != null) {
      context.read<GroupBloc>().add(
            UpdateGroupSettingsEvent(
              groupId: groupId,
              settings: result,
            ),
          );
    }
  }
}

class _GroupSettingsDialog extends StatefulWidget {
  final GroupSettings currentSettings;

  const _GroupSettingsDialog({required this.currentSettings});

  @override
  State<_GroupSettingsDialog> createState() => _GroupSettingsDialogState();
}

class _GroupSettingsDialogState extends State<_GroupSettingsDialog> {
  late bool onlyAdminsCanMessage;
  late bool onlyAdminsCanAddMembers;
  late bool membersCanEditInfo;

  @override
  void initState() {
    super.initState();
    onlyAdminsCanMessage = widget.currentSettings.onlyAdminsCanMessage;
    onlyAdminsCanAddMembers = widget.currentSettings.onlyAdminsCanAddMembers;
    membersCanEditInfo = widget.currentSettings.membersCanEditInfo;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Group Settings'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              title: const Text('Only admins can message'),
              subtitle: const Text('Restrict messaging to admins only'),
              value: onlyAdminsCanMessage,
              onChanged: (value) =>
                  setState(() => onlyAdminsCanMessage = value),
            ),
            AppSpacing.gapV8,
            SwitchListTile(
              title: const Text('Only admins can add members'),
              subtitle: const Text('Restrict adding members to admins only'),
              value: onlyAdminsCanAddMembers,
              onChanged: (value) =>
                  setState(() => onlyAdminsCanAddMembers = value),
            ),
            AppSpacing.gapV8,
            SwitchListTile(
              title: const Text('Members can edit info'),
              subtitle: const Text('Allow members to edit group info'),
              value: membersCanEditInfo,
              onChanged: (value) =>
                  setState(() => membersCanEditInfo = value),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(
              GroupSettings(
                onlyAdminsCanMessage: onlyAdminsCanMessage,
                onlyAdminsCanAddMembers: onlyAdminsCanAddMembers,
                membersCanEditInfo: membersCanEditInfo,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final ThemeData theme;
  final String iconName;
  final String label;

  const _InfoChip({
    required this.theme,
    required this.iconName,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSvgIcon(
            iconName: iconName,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
