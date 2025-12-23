import 'package:equatable/equatable.dart';

/// Domain entity for a single referral item
class ReferralItem extends Equatable {
  final String id;
  final String refereeId;
  final String username;
  final String status;
  final int rewardAmount;
  final DateTime createdAt;

  const ReferralItem({
    required this.id,
    required this.refereeId,
    required this.username,
    required this.status,
    required this.rewardAmount,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        refereeId,
        username,
        status,
        rewardAmount,
        createdAt,
      ];
}
