// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'referral_history_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReferralHistoryModel _$ReferralHistoryModelFromJson(
  Map<String, dynamic> json,
) => ReferralHistoryModel(
  items: (json['items'] as List<dynamic>)
      .map((e) => ReferralItemModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  total: (json['total'] as num).toInt(),
);

Map<String, dynamic> _$ReferralHistoryModelToJson(
  ReferralHistoryModel instance,
) => <String, dynamic>{'items': instance.items, 'total': instance.total};
