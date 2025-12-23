import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/referral_stats.dart';

/// Card displaying referral statistics
class ReferralStatsCard extends StatelessWidget {
  final ReferralStats stats;

  const ReferralStatsCard({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.spacing24),
      padding: EdgeInsets.all(AppSpacing.spacing24),
      backgroundColor: AppColors.darkSurface,
      borderRadius: 16,
      elevation: 0,
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              label: 'Total',
              value: stats.totalReferrals.toString(),
              color: AppColors.solanaPurple,
            ),
          ),
          Expanded(
            child: _buildStatItem(
              label: 'Pending',
              value: stats.pendingCount.toString(),
              color: Colors.orange,
            ),
          ),
          Expanded(
            child: _buildStatItem(
              label: 'Completed',
              value: stats.completedCount.toString(),
              color: Colors.green,
            ),
          ),
          Expanded(
            child: _buildStatItem(
              label: 'Rewarded',
              value: stats.rewardedCount.toString(),
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.h2.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondaryDark,
          ),
        ),
      ],
    );
  }
}
