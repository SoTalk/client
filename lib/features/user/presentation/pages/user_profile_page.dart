import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:compact_toast/compact_toast.dart';
import 'package:shimmer/shimmer.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sotalk/core/theme/app_theme.dart';
import 'package:sotalk/injection.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/settings/settings_widgets.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../bloc/user_bloc.dart';
import '../bloc/user_event.dart';
import '../bloc/user_state.dart';
import '../../../referral/presentation/bloc/referral_bloc.dart';
import '../../../referral/presentation/bloc/referral_event.dart';
import '../../../referral/presentation/bloc/referral_state.dart';

class UserProfilePage extends StatelessWidget {
  const UserProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<UserBloc>()..add(const LoadUserProfileEvent()),
        ),
        BlocProvider(
          create: (_) => getIt<ReferralBloc>()
            ..add(const LoadReferralCodeEvent())
            ..add(const LoadReferralStatsEvent()),
        ),
      ],
      child: AdaptiveScaffold(
        title: 'Profile',
        actions: [
          IconButton(
            icon: AppSvgIcon(
              iconName: AppIcons.edit,
              size: 20,
              color: theme.colorScheme.onSurface,
            ),
            onPressed: () => context.push('/user/edit-profile'),
          ),
          const SizedBox(width: 4),
        ],
        body: BlocBuilder<UserBloc, UserState>(
          builder: (context, state) {
            if (state is UserProfileLoading) {
              return _buildLoadingState(theme);
            }

            if (state is UserProfileLoaded) {
              return _buildProfileContent(context, theme, state);
            }

            if (state is UserError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppSvgIcon(
                      iconName: AppIcons.error,
                      size: 40,
                      color: theme.colorScheme.error,
                    ),
                    AppSpacing.gapV12,
                    Text(
                      state.message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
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

  Widget _buildLoadingState(ThemeData theme) {
    final baseColor = theme.colorScheme.surfaceContainerHighest.withOpacity(
      0.3,
    );
    final highlightColor = theme.colorScheme.surfaceContainerHighest
        .withOpacity(0.1);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Profile header shimmer
        Row(
          children: [
            Shimmer.fromColors(
              baseColor: baseColor,
              highlightColor: highlightColor,
              child: Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Shimmer.fromColors(
                    baseColor: baseColor,
                    highlightColor: highlightColor,
                    child: Container(
                      width: 120,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Shimmer.fromColors(
                    baseColor: baseColor,
                    highlightColor: highlightColor,
                    child: Container(
                      width: 180,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...List.generate(3, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Shimmer.fromColors(
              baseColor: baseColor,
              highlightColor: highlightColor,
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildProfileContent(
    BuildContext context,
    ThemeData theme,
    UserProfileLoaded state,
  ) {
    final profile = state.profile;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Profile Header - Compact
        Row(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: AppColors.solanaGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.solanaPurple.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(2),
              child: CircleAvatar(
                radius: 30,
                backgroundImage: profile.avatar != null
                    ? NetworkImage(profile.avatar!)
                    : null,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                child: profile.avatar == null
                    ? const AppSvgIcon(
                        iconName: AppIcons.user,
                        size: 28,
                        color: AppColors.solanaPurple,
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.username,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(
                        ClipboardData(text: profile.walletAddress),
                      );
                      CompactToast.success(context, message: 'Address copied');
                    },
                    child: Row(
                      children: [
                        Text(
                          _truncateAddress(profile.walletAddress),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const AppSvgIcon(iconName: AppIcons.copy, size: 12),
                      ],
                    ),
                  ),
                  if (profile.bio != null && profile.bio!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      profile.bio!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            // QR Code button
            IconButton(
              icon: const AppSvgIcon(iconName: AppIcons.qrCode, size: 24),
              onPressed: () =>
                  _showQrCode(context, profile.walletAddress, profile.username),
              tooltip: 'Show QR Code',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.solanaPurple.withValues(alpha: 0.1),
                foregroundColor: AppColors.solanaPurple,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(profile.status).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _getStatusColor(profile.status),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: _getStatusColor(profile.status),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    profile.status.toString().toUpperCase(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: _getStatusColor(profile.status),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Activity Stats
        SettingsSectionHeader(title: 'Activity'),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.3,
            ),
          ),
          child: Row(
            children: [
              _buildStatItem(
                theme,
                _formatNumber(profile.messageCount),
                'Messages',
              ),
              _buildStatItem(theme, profile.groupCount.toString(), 'Groups'),
              _buildStatItem(
                theme,
                profile.channelCount.toString(),
                'Channels',
              ),
              _buildStatItem(
                theme,
                profile.contactCount.toString(),
                'Contacts',
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Referral
        SettingsSectionHeader(title: 'Referral'),
        BlocBuilder<ReferralBloc, ReferralState>(
          builder: (context, state) {
            String referralCode = '--------';
            int referralCount = 0;

            if (state is ReferralCodeLoaded) {
              referralCode = state.referralCode.code;
            }

            if (state is ReferralStatsLoaded) {
              referralCount = state.stats.totalReferrals;
            }

            return SettingsCard(
              children: [
                SettingsTile(
                  icon: AppIcons.userPlus,
                  title: referralCode,
                  subtitle: '$referralCount Referrals',
                  onTap: () => context.push('/referrals'),
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 16),

        // Wallet
        SettingsSectionHeader(title: 'Wallet'),
        SettingsCard(
          children: [
            SettingsTile(
              icon: AppIcons.wallet,
              title: 'Wallet Transactions',
              subtitle: 'View transaction history',
              onTap: () => context.push('/wallet/transactions'),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Quick Actions
        SettingsSectionHeader(title: 'Quick Access'),
        SettingsCard(
          children: [
            SettingsTile(
              icon: AppIcons.shield,
              title: 'Security',
              subtitle: 'Passkeys & Authentication',
              onTap: () => context.push('/security/settings'),
            ),
            SettingsTile(
              icon: AppIcons.lock,
              title: 'Privacy Settings',
              onTap: () => context.push('/privacy/settings'),
            ),
            SettingsTile(
              icon: AppIcons.bell,
              title: 'Notifications',
              onTap: () => context.push('/notifications/settings'),
            ),
            SettingsTile(
              icon: AppIcons.database,
              title: 'Storage & Data',
              onTap: () {
                CompactToast.info(context, message: 'Coming soon');
              },
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Join Date
        Center(
          child: Text(
            'Member since ${_formatDate(profile.createdAt)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildStatItem(ThemeData theme, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  void _showQrCode(
    BuildContext context,
    String walletAddress,
    String? username,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'My QR Code',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Share this QR code to receive SOL or start a chat',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                // QR Code
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: QrImageView(
                    data: walletAddress,
                    version: QrVersions.auto,
                    size: 250.0,
                  ),
                ),
                const SizedBox(height: 16),
                // Wallet address
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          walletAddress,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                            fontSize: 11,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: walletAddress));
                          CompactToast.success(
                            context,
                            message: 'Address copied',
                          );
                        },
                        child: const AppSvgIcon(
                          iconName: AppIcons.copy,
                          size: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Close button
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _truncateAddress(String address) {
    if (address.length <= 16) return address;
    return '${address.substring(0, 6)}...${address.substring(address.length - 6)}';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'online':
        return AppColors.success;
      case 'away':
        return AppColors.warning;
      default:
        return AppColors.textSecondary;
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }
}
