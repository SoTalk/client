import 'package:equatable/equatable.dart';

/// Domain entity for referral statistics
class ReferralStats extends Equatable {
  final int totalReferrals;
  final int pendingCount;
  final int completedCount;
  final int rewardedCount;
  final int totalRewards;

  const ReferralStats({
    required this.totalReferrals,
    required this.pendingCount,
    required this.completedCount,
    required this.rewardedCount,
    required this.totalRewards,
  });

  @override
  List<Object?> get props => [
        totalReferrals,
        pendingCount,
        completedCount,
        rewardedCount,
        totalRewards,
      ];
}
