import 'package:flutter/material.dart';
import 'package:sotalk/core/widgets/app_button.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:compact_toast/compact_toast.dart';
import 'package:compact_dialog/compact_dialog.dart';
import 'package:sotalk/core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../../../../injection.dart';
import '../bloc/privacy_bloc.dart';
import '../bloc/privacy_event.dart';
import '../bloc/privacy_state.dart';

class BlockedUsersPage extends StatelessWidget {
  const BlockedUsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PrivacyBloc>()..add(const LoadBlockedUsers()),
      child: AdaptiveScaffold(
        title: 'Blocked Users',
        body: BlocConsumer<PrivacyBloc, PrivacyState>(
          listener: (context, state) {
            if (state is UserUnblocked) {
              CompactToast.success(context, message: 'User unblocked');
              // Reload blocked users list
              context.read<PrivacyBloc>().add(const LoadBlockedUsers());
            } else if (state is PrivacyError) {
              CompactToast.error(context, message: state.message);
            }
          },
          builder: (context, state) {
            if (state is PrivacyLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is BlockedUsersLoaded) {
              if (state.blockedUsers.isEmpty) {
                return AppEmptyState(
                  icon: AppIcons.block,
                  title: 'No Blocked Users',
                  description: 'You haven\'t blocked anyone yet',
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<PrivacyBloc>().add(const LoadBlockedUsers());
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.blockedUsers.length,
                  itemBuilder: (context, index) {
                    final user = state.blockedUsers[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppColors.darkSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.textSecondaryDark.withOpacity(0.1),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundImage: user.avatar != null
                                ? NetworkImage(user.avatar!)
                                : null,
                              backgroundColor: AppColors.darkSurface,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.displayName ?? user.username,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimaryDark,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '@${user.username}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textSecondaryDark,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      AppSvgIcon(
                                        iconName: AppIcons.block,
                                        size: 12,
                                        color: AppColors.error.withOpacity(0.7),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Blocked ${_formatDate(user.blockedAt)}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.error.withOpacity(0.7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            TextButton(
                              onPressed: () => _showUnblockDialog(
                                context,
                                user.blockedUserId,
                                user.displayName ?? user.username,
                              ),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                backgroundColor: AppColors.solanaPurple
                                    .withOpacity(0.1),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Unblock',
                                style: TextStyle(
                                  color: AppColors.solanaPurple,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            }

            if (state is PrivacyError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      state.message,
                      style: const TextStyle(color: AppColors.error),
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      onPressed: () {
                        context.read<PrivacyBloc>().add(
                          const LoadBlockedUsers(),
                        );
                      },
                      child: const Text('Retry'),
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

  void _showUnblockDialog(BuildContext context, String userId, String name) {
    CompactDialog.show(
      context: context,
      title: 'Unblock User',
      description: 'Are you sure you want to unblock $name?',
      primaryButtonText: 'Unblock',
      secondaryButtonText: 'Cancel',
      onPrimaryPressed: () {
        context.read<PrivacyBloc>().add(UnblockUserEvent(userId));
      },
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'today';
    } else if (difference.inDays == 1) {
      return 'yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
