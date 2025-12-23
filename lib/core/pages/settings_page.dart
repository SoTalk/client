import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:compact_toast/compact_toast.dart';
import 'package:compact_dialog/compact_dialog.dart';
import 'package:sotalk/core/theme/app_theme.dart';
import '../theme/app_spacing.dart';
import '../widgets/settings/settings_widgets.dart';
import '../constants/app_icons.dart';
import '../widgets/app_svg_icon.dart';
import '../widgets/adaptive/adaptive_scaffold.dart';
import '../widgets/app_gestures.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_event.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/user/presentation/bloc/user_bloc.dart';
import '../../features/user/presentation/bloc/user_event.dart';
import '../../features/user/presentation/bloc/user_state.dart';
import '../../injection.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider(
      create: (_) => getIt<UserBloc>()..add(const LoadUserProfileEvent()),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is LoggedOut || state is AccountDeleted) {
            context.go('/');
          } else if (state is AuthError) {
            CompactToast.error(context, message: state.message);
          }
        },
        child: AdaptiveScaffold(
          title: 'Settings',
          body: BlocBuilder<UserBloc, UserState>(
            builder: (context, userState) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Profile Card - Enhanced
                  _buildProfileCard(context, theme, userState),

                  const SizedBox(height: 20),

                  // Quick Stats
                  _buildQuickStats(theme),

                  const SizedBox(height: 20),

                  // Account Settings
                  _buildSectionHeader(theme, 'Account'),
                  SettingsCard(
                    children: [
                      SettingsTile(
                        icon: AppIcons.user,
                        title: 'Edit Profile',
                        subtitle: 'Update your profile information',
                        iconBackgroundColor: const Color(0xFF5B9FED),
                        onTap: () => context.push('/user/edit-profile'),
                      ),
                      SettingsTile(
                        icon: AppIcons.lock,
                        title: 'Privacy',
                        subtitle: 'Manage your privacy settings',
                        iconBackgroundColor: const Color(0xFF34C759),
                        onTap: () => context.push('/privacy/settings'),
                      ),
                      SettingsTile(
                        icon: AppIcons.bell,
                        title: 'Notifications',
                        subtitle: 'Control your notification preferences',
                        iconBackgroundColor: const Color(0xFFFF453A),
                        onTap: () => context.push('/notifications/settings'),
                      ),
                      SettingsTile(
                        icon: AppIcons.userPlus,
                        title: 'Referral Program',
                        subtitle: 'Invite friends and earn rewards',
                        iconBackgroundColor: AppColors.solanaPurple,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                gradient: AppColors.solanaGradient,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'New',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white, // Keep white for gradient background
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            AppSvgIcon(
                              iconName: AppIcons.chevronRight,
                              size: 16,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                        onTap: () => context.push('/referrals'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // App Settings
                  _buildSectionHeader(theme, 'Preferences'),
                  SettingsCard(
                    children: [
                      SettingsTile(
                        icon: AppIcons.languages,
                        title: 'Language',
                        subtitle: 'English',
                        iconBackgroundColor: const Color(0xFF64D2FF),
                        trailing: _buildComingSoonBadge(theme),
                        onTap: () {
                          CompactToast.info(context, message: 'Coming soon');
                        },
                      ),
                      SettingsTile(
                        icon: AppIcons.database,
                        title: 'Storage',
                        subtitle: 'Manage app storage and cache',
                        iconBackgroundColor: const Color(0xFFBF5AF2),
                        trailing: _buildComingSoonBadge(theme),
                        onTap: () {
                          CompactToast.info(context, message: 'Coming soon');
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Support & About
                  _buildSectionHeader(theme, 'Support'),
                  SettingsCard(
                    children: [
                      SettingsTile(
                        icon: AppIcons.info,
                        title: 'Help Center',
                        subtitle: 'Get help and support',
                        iconBackgroundColor: const Color(0xFF32ADE6),
                        onTap: () {
                          CompactToast.info(context, message: 'Coming soon');
                        },
                      ),
                      SettingsTile(
                        icon: AppIcons.shield,
                        title: 'Privacy Policy',
                        subtitle: 'Learn about our privacy practices',
                        iconBackgroundColor: const Color(0xFF34C759),
                        onTap: () {
                          CompactToast.info(context, message: 'Coming soon');
                        },
                      ),
                      SettingsTile(
                        icon: AppIcons.fileText,
                        title: 'Terms of Service',
                        subtitle: 'Read our terms and conditions',
                        iconBackgroundColor: const Color(0xFF8E8E93),
                        onTap: () {
                          CompactToast.info(context, message: 'Coming soon');
                        },
                      ),
                      SettingsTile(
                        icon: AppIcons.info,
                        title: 'About',
                        subtitle: 'Version 1.0.0',
                        iconBackgroundColor: const Color(0xFF5856D6),
                        onTap: () => _showAboutDialog(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Danger Zone
                  _buildSectionHeader(theme, 'Danger Zone'),
                  SettingsCard(
                    children: [
                      SettingsTile(
                        icon: AppIcons.logOut,
                        title: 'Logout',
                        subtitle: 'Sign out of your account',
                        textColor: theme.colorScheme.error,
                        iconColor: Colors.white,
                        iconBackgroundColor: theme.colorScheme.error,
                        onTap: () => _showLogoutDialog(context),
                      ),
                      SettingsTile(
                        icon: AppIcons.trash,
                        title: 'Delete Account',
                        subtitle: 'Permanently delete your account',
                        textColor: theme.colorScheme.error,
                        iconColor: Colors.white,
                        iconBackgroundColor: const Color(0xFFFF453A),
                        onTap: () => _showDeleteAccountDialog(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // App Info Footer
                  _buildAppInfoFooter(theme),

                  const SizedBox(height: 16),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(
    BuildContext context,
    ThemeData theme,
    UserState userState,
  ) {
    // Extract user data from state
    String username = 'User Name';
    String displayName = '@username';
    String? avatar;
    String status = 'ONLINE';

    if (userState is UserProfileLoaded) {
      username = userState.profile.username;
      displayName = '@${userState.profile.username}';
      avatar = userState.profile.avatar;
      status = userState.profile.status.toUpperCase();
    }

    return GestureDetector(
      onTap: () => context.push('/user/profile'),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.solanaPurple.withOpacity(0.1),
              AppColors.solanaBlue.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.solanaPurple.withOpacity(0.2),
            width: 1,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: AppColors.solanaGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.solanaPurple.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(3),
              child: CircleAvatar(
                radius: 32,
                backgroundImage: avatar != null ? NetworkImage(avatar) : null,
                child: avatar == null
                    ? AppSvgIcon(
                        iconName: AppIcons.user,
                        size: 32,
                        color: theme.colorScheme.onPrimary,
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    username,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    displayName,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.success, width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          status,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: AppSvgIcon(
                iconName: AppIcons.chevronRight,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            theme,
            icon: AppIcons.message,
            label: 'Messages',
            value: '1.2K',
            color: AppColors.solanaPurple,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            theme,
            icon: AppIcons.group,
            label: 'Groups',
            value: '8',
            color: AppColors.solanaBlue,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            theme,
            icon: AppIcons.wallet,
            label: 'SOL',
            value: '--',
            color: AppColors.success,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    ThemeData theme, {
    required String icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Column(
        children: [
          AppSvgIcon(
            iconName: icon,
            size: 20,
            color: color,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 16,
            decoration: BoxDecoration(
              gradient: AppColors.solanaGradient,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComingSoonBadge(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        'Soon',
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildAppInfoFooter(ThemeData theme) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: AppColors.solanaGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const AppSvgIcon(
                  iconName: AppIcons.message,
                  size: 24,
                  color: Colors.white, // Keep white for gradient background
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'SoTalk',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Secure messaging on Solana',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Version 1.0.0',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '© 2025 SoTalk. All rights reserved.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 10,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  void _showAboutDialog(BuildContext context) {
    CompactDialog.show(
      context: context,
      title: 'About SoTalk',
      description:
          'SoTalk - Secure Messaging on Solana\n\nVersion 1.0.0\n\nA privacy-focused messaging application built on the Solana blockchain. End-to-end encrypted, wallet-based authentication, and decentralized communication.\n\n© 2025 SoTalk. All rights reserved.',
      primaryButtonText: 'Close',
    );
  }

  void _showLogoutDialog(BuildContext context) {
    CompactDialog.showDestructive(
      context: context,
      title: 'Logout',
      description:
          'Are you sure you want to logout? You can always sign back in with your wallet.',
      primaryButtonText: 'Logout',
      secondaryButtonText: 'Cancel',
      onConfirm: () {
        context.read<AuthBloc>().add(const LogoutEvent());
      },
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    CompactDialog.showDestructive(
      context: context,
      title: 'Delete Account',
      description:
          'This action is permanent and cannot be undone. All your data, messages, and settings will be deleted forever.',
      primaryButtonText: 'Delete',
      secondaryButtonText: 'Cancel',
      onConfirm: () {
        context.read<AuthBloc>().add(const DeleteAccountEvent());
      },
    );
  }

}
