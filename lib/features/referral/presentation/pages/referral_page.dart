import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import 'package:compact_toast/compact_toast.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/settings/settings_widgets.dart';
import '../../../../injection.dart';
import '../bloc/referral_bloc.dart';
import '../bloc/referral_event.dart';
import '../bloc/referral_state.dart';
import '../widgets/referral_history_item.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';

/// Referral page showing user's referral code, stats, and history
class ReferralPage extends StatefulWidget {
  const ReferralPage({super.key});

  @override
  State<ReferralPage> createState() => _ReferralPageState();
}

class _ReferralPageState extends State<ReferralPage> {
  bool _showHowItWorks = false;

  @override
  void initState() {
    super.initState();
    // Load referral history on init
    Future.microtask(() {
      context.read<ReferralBloc>().add(const LoadReferralHistoryEvent());
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider(
      create: (_) => getIt<ReferralBloc>()
        ..add(const LoadReferralCodeEvent())
        ..add(const LoadReferralStatsEvent()),
      child: AdaptiveScaffold(
        title: 'Referrals',
        actions: [
          IconButton(
            icon: AppSvgIcon(
              iconName: AppIcons.info,
              size: 20,
              color: theme.colorScheme.onSurface,
            ),
            onPressed: () => setState(() => _showHowItWorks = !_showHowItWorks),
            tooltip: 'How it works',
          ),
          const SizedBox(width: 4),
        ],
        body: BlocBuilder<ReferralBloc, ReferralState>(
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Referral Code Section
                _buildReferralCodeSection(context, theme, state),
                const SizedBox(height: 16),

                // Stats Section
                SettingsSectionHeader(title: 'Statistics'),
                _buildStatsCard(theme, state),
                const SizedBox(height: 16),

                // How it works (collapsible)
                if (_showHowItWorks) ...[
                  SettingsSectionHeader(title: 'How It Works'),
                  _buildHowItWorksSection(theme),
                  const SizedBox(height: 16),
                ],

                // Recent Referrals
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'RECENT REFERRALS',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      if (state is ReferralHistoryLoaded &&
                          state.history.items.isNotEmpty)
                        TextButton(
                          onPressed: () => _showAllHistory(context, state),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'View All',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.solanaPurple,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                _buildRecentReferrals(theme, state),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildReferralCodeSection(
    BuildContext context,
    ThemeData theme,
    ReferralState state,
  ) {
    String code = '--------';
    String shareUrl = '';

    if (state is ReferralCodeLoaded) {
      code = state.referralCode.code;
      shareUrl = state.referralCode.shareUrl;
    }

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Referral Code',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.solanaGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        code,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 3,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: const AppSvgIcon(iconName: AppIcons.qrCode, size: 24),
                onPressed: () => _showQrCode(context, code),
                tooltip: 'Show QR Code',
                style: IconButton.styleFrom(
                  backgroundColor:
                      AppColors.solanaPurple.withValues(alpha: 0.1),
                  foregroundColor: AppColors.solanaPurple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: code));
                    CompactToast.success(context, message: 'Code copied');
                  },
                  icon: const AppSvgIcon(iconName: AppIcons.copy, size: 16),
                  label: const Text('Copy Code'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    side: BorderSide(
                      color: theme.colorScheme.outline.withValues(alpha: 0.3),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    Share.share(
                      'Join me on SoTalk using my referral code: $code\n\n$shareUrl',
                      subject: 'Join SoTalk',
                    );
                  },
                  icon: const AppSvgIcon(
                    iconName: AppIcons.share,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: const Text('Share'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    backgroundColor: AppColors.solanaPurple,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildStatsCard(ThemeData theme, ReferralState state) {
    int totalReferrals = 0;
    int pendingCount = 0;
    int completedCount = 0;

    if (state is ReferralStatsLoaded) {
      totalReferrals = state.stats.totalReferrals;
      pendingCount = state.stats.pendingCount;
      completedCount = state.stats.completedCount;
    }

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
        children: [
          _buildStatItem(theme, '$totalReferrals', 'Total', AppIcons.group),
          _buildStatItem(
              theme, '$completedCount', 'Completed', AppIcons.checkCircle),
          _buildStatItem(theme, '$pendingCount', 'Pending', AppIcons.clock),
        ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    ThemeData theme,
    String value,
    String label,
    String icon,
  ) {
    return Expanded(
      child: Column(
        children: [
          AppSvgIcon(
            iconName: icon,
            size: 20,
            color: AppColors.solanaPurple,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontSize: 16,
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

  Widget _buildHowItWorksSection(ThemeData theme) {
    return SettingsCard(
      children: [
        _buildHowItWorksTile(
          theme,
          icon: AppIcons.share,
          title: 'Share your code',
          description: 'Share your unique referral code with friends',
          step: '1',
        ),
        _buildHowItWorksTile(
          theme,
          icon: AppIcons.userPlus,
          title: 'They sign up',
          description: 'Your friends join using your referral code',
          step: '2',
        ),
        _buildHowItWorksTile(
          theme,
          icon: AppIcons.verified,
          title: 'Earn rewards',
          description: 'Both get rewards after verification',
          step: '3',
          isLast: true,
        ),
      ],
    );
  }

  Widget _buildHowItWorksTile(
    ThemeData theme, {
    required String icon,
    required String title,
    required String description,
    required String step,
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: !isLast
            ? Border(
                bottom: BorderSide(
                  color: theme.colorScheme.outline.withValues(alpha: 0.1),
                  width: 1,
                ),
              )
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: AppColors.solanaGradient,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                step,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          AppSvgIcon(
            iconName: icon,
            color: AppColors.solanaPurple,
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentReferrals(ThemeData theme, ReferralState state) {
    if (state is ReferralLoading) {
      return Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.solanaPurple,
            ),
          ),
        ),
      );
    }

    if (state is ReferralError) {
      return Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: AppEmptyState(
            icon: AppIcons.errorOutline,
            title: 'Error',
            description: state.message,
            actionLabel: 'Retry',
            onAction: () {
              context.read<ReferralBloc>().add(const LoadReferralHistoryEvent());
            },
          ),
        ),
      );
    }

    if (state is ReferralHistoryLoaded) {
      if (state.history.items.isEmpty) {
        return Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: AppEmptyState(
              icon: AppIcons.group,
              title: 'No Referrals Yet',
              description: 'Start sharing your code to see your referrals here',
            ),
          ),
        );
      }

      // Show only first 5 referrals
      final recentItems = state.history.items.take(5).toList();

      return Column(
        children: recentItems.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ReferralHistoryItem(item: item),
          );
        }).toList(),
      );
    }

    return const SizedBox.shrink();
  }

  void _showQrCode(BuildContext context, String code) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) {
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
                  'Referral QR Code',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Share this QR code for easy referrals',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: QrImageView(
                    data: code,
                    version: QrVersions.auto,
                    size: 200.0,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    code,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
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

  void _showAllHistory(BuildContext context, ReferralHistoryLoaded state) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: theme.colorScheme.outline.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'All Referrals (${state.history.items.length})',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: state.history.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = state.history.items[index];
                      return ReferralHistoryItem(item: item);
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
