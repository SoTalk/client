// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'referral_stats_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReferralStatsModel _$ReferralStatsModelFromJson(Map<String, dynamic> json) =>
    ReferralStatsModel(
      totalReferrals: (json['total_referrals'] as num).toInt(),
      pendingCount: (json['pending_count'] as num).toInt(),
      completedCount: (json['completed_count'] as num).toInt(),
      rewardedCount: (json['rewarded_count'] as num).toInt(),
      totalRewards: (json['total_rewards'] as num).toInt(),
    );

Map<String, dynamic> _$ReferralStatsModelToJson(ReferralStatsModel instance) =>
    <String, dynamic>{
      'total_referrals': instance.totalReferrals,
      'pending_count': instance.pendingCount,
      'completed_count': instance.completedCount,
      'rewarded_count': instance.rewardedCount,
      'total_rewards': instance.totalRewards,
    };
