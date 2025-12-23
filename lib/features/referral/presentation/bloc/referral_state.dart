import 'package:equatable/equatable.dart';

import '../../domain/entities/referral_code.dart';
import '../../domain/entities/referral_history.dart';
import '../../domain/entities/referral_stats.dart';

/// Referral states
abstract class ReferralState extends Equatable {
  const ReferralState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class ReferralInitial extends ReferralState {
  const ReferralInitial();
}

/// Loading state
class ReferralLoading extends ReferralState {
  const ReferralLoading();
}

/// Referral code loaded successfully
class ReferralCodeLoaded extends ReferralState {
  final ReferralCode referralCode;

  const ReferralCodeLoaded(this.referralCode);

  @override
  List<Object?> get props => [referralCode];
}

/// Referral stats loaded successfully
class ReferralStatsLoaded extends ReferralState {
  final ReferralStats stats;

  const ReferralStatsLoaded(this.stats);

  @override
  List<Object?> get props => [stats];
}

/// Referral history loaded successfully
class ReferralHistoryLoaded extends ReferralState {
  final ReferralHistory history;

  const ReferralHistoryLoaded(this.history);

  @override
  List<Object?> get props => [history];
}

/// Referral code validation result
class ReferralCodeValidated extends ReferralState {
  final bool isValid;

  const ReferralCodeValidated(this.isValid);

  @override
  List<Object?> get props => [isValid];
}

/// Error state
class ReferralError extends ReferralState {
  final String message;

  const ReferralError(this.message);

  @override
  List<Object?> get props => [message];
}
