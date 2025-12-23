import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/referral_history.dart';
import 'referral_item_model.dart';

part 'referral_history_model.g.dart';

/// Model for referral history response from API
@JsonSerializable()
class ReferralHistoryModel {
  final List<ReferralItemModel> items;
  final int total;

  const ReferralHistoryModel({
    required this.items,
    required this.total,
  });

  factory ReferralHistoryModel.fromJson(Map<String, dynamic> json) =>
      _$ReferralHistoryModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReferralHistoryModelToJson(this);

  /// Convert to domain entity
  ReferralHistory toEntity() {
    return ReferralHistory(
      items: items.map((item) => item.toEntity()).toList(),
      total: total,
    );
  }
}
