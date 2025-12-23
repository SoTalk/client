// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'referral_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReferralItemModel _$ReferralItemModelFromJson(Map<String, dynamic> json) =>
    ReferralItemModel(
      id: json['id'] as String,
      refereeId: json['referee_id'] as String,
      username: json['username'] as String,
      status: json['status'] as String,
      rewardAmount: (json['reward_amount'] as num).toInt(),
      createdAt: json['created_at'] as String,
    );

Map<String, dynamic> _$ReferralItemModelToJson(ReferralItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'referee_id': instance.refereeId,
      'username': instance.username,
      'status': instance.status,
      'reward_amount': instance.rewardAmount,
      'created_at': instance.createdAt,
    };
