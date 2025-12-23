import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/referral_code.dart';

part 'referral_code_model.g.dart';

/// Model for referral code response from API
@JsonSerializable()
class ReferralCodeModel {
  final String code;
  @JsonKey(name: 'referral_count')
  final int referralCount;
  @JsonKey(name: 'share_url')
  final String shareUrl;

  const ReferralCodeModel({
    required this.code,
    required this.referralCount,
    required this.shareUrl,
  });

  factory ReferralCodeModel.fromJson(Map<String, dynamic> json) =>
      _$ReferralCodeModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReferralCodeModelToJson(this);

  /// Convert to domain entity
  ReferralCode toEntity() {
    return ReferralCode(
      code: code,
      referralCount: referralCount,
      shareUrl: shareUrl,
    );
  }
}
