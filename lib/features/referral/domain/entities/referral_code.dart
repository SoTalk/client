import 'package:equatable/equatable.dart';

/// Domain entity for referral code
class ReferralCode extends Equatable {
  final String code;
  final int referralCount;
  final String shareUrl;

  const ReferralCode({
    required this.code,
    required this.referralCount,
    required this.shareUrl,
  });

  @override
  List<Object?> get props => [code, referralCount, shareUrl];
}
