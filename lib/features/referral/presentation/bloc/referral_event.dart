import 'package:equatable/equatable.dart';

/// Referral events
abstract class ReferralEvent extends Equatable {
  const ReferralEvent();

  @override
  List<Object?> get props => [];
}

/// Load user's referral code
class LoadReferralCodeEvent extends ReferralEvent {
  const LoadReferralCodeEvent();
}

/// Load referral statistics
class LoadReferralStatsEvent extends ReferralEvent {
  const LoadReferralStatsEvent();
}

/// Load referral history
class LoadReferralHistoryEvent extends ReferralEvent {
  final int? limit;
  final int? offset;

  const LoadReferralHistoryEvent({
    this.limit,
    this.offset,
  });

  @override
  List<Object?> get props => [limit, offset];
}

/// Validate a referral code
class ValidateReferralCodeEvent extends ReferralEvent {
  final String code;

  const ValidateReferralCodeEvent(this.code);

  @override
  List<Object?> get props => [code];
}
