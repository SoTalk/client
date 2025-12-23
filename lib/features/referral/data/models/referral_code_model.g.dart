// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'referral_code_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReferralCodeModel _$ReferralCodeModelFromJson(Map<String, dynamic> json) =>
    ReferralCodeModel(
      code: json['code'] as String,
      referralCount: (json['referral_count'] as num).toInt(),
      shareUrl: json['share_url'] as String,
    );

Map<String, dynamic> _$ReferralCodeModelToJson(ReferralCodeModel instance) =>
    <String, dynamic>{
      'code': instance.code,
      'referral_count': instance.referralCount,
      'share_url': instance.shareUrl,
    };
