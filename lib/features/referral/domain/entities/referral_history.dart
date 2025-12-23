import 'package:equatable/equatable.dart';

import 'referral_item.dart';

/// Domain entity for referral history
class ReferralHistory extends Equatable {
  final List<ReferralItem> items;
  final int total;

  const ReferralHistory({
    required this.items,
    required this.total,
  });

  @override
  List<Object?> get props => [items, total];
}
