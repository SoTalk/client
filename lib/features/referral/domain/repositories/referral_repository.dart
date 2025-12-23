import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/referral_code.dart';
import '../entities/referral_history.dart';
import '../entities/referral_stats.dart';

/// Repository interface for referral operations
abstract class ReferralRepository {
  /// Get user's referral code
  Future<Either<Failure, ReferralCode>> getMyReferralCode();

  /// Get referral statistics
  Future<Either<Failure, ReferralStats>> getMyReferralStats();

  /// Get referral history
  Future<Either<Failure, ReferralHistory>> getMyReferralHistory({
    int? limit,
    int? offset,
  });

  /// Validate a referral code
  Future<Either<Failure, bool>> validateReferralCode(String code);
}
