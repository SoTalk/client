import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/referral_item.dart';

part 'referral_item_model.g.dart';

/// Model for a single referral item in history
@JsonSerializable()
class ReferralItemModel {
  final String id;
  @JsonKey(name: 'referee_id')
  final String refereeId;
  final String username;
  final String status;
  @JsonKey(name: 'reward_amount')
  final int rewardAmount;
  @JsonKey(name: 'created_at')
  final String createdAt;

  const ReferralItemModel({
    required this.id,
    required this.refereeId,
    required this.username,
    required this.status,
    required this.rewardAmount,
    required this.createdAt,
  });

  factory ReferralItemModel.fromJson(Map<String, dynamic> json) =>
      _$ReferralItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReferralItemModelToJson(this);

  /// Convert to domain entity
  ReferralItem toEntity() {
    return ReferralItem(
      id: id,
      refereeId: refereeId,
      username: username,
      status: status,
      rewardAmount: rewardAmount,
      createdAt: DateTime.parse(createdAt),
    );
  }
}
