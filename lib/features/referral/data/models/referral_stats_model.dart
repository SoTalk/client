import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/referral_stats.dart';

part 'referral_stats_model.g.dart';

/// Model for referral statistics response from API
@JsonSerializable()
class ReferralStatsModel {
  @JsonKey(name: 'total_referrals')
  final int totalReferrals;
  @JsonKey(name: 'pending_count')
  final int pendingCount;
  @JsonKey(name: 'completed_count')
  final int completedCount;
  @JsonKey(name: 'rewarded_count')
  final int rewardedCount;
  @JsonKey(name: 'total_rewards')
  final int totalRewards;

  const ReferralStatsModel({
    required this.totalReferrals,
    required this.pendingCount,
    required this.completedCount,
    required this.rewardedCount,
    required this.totalRewards,
  });

  factory ReferralStatsModel.fromJson(Map<String, dynamic> json) =>
      _$ReferralStatsModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReferralStatsModelToJson(this);

  /// Convert to domain entity
  ReferralStats toEntity() {
    return ReferralStats(
      totalReferrals: totalReferrals,
      pendingCount: pendingCount,
      completedCount: completedCount,
      rewardedCount: rewardedCount,
      totalRewards: totalRewards,
    );
  }
}
