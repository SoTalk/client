import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/referral_stats.dart';
import '../repositories/referral_repository.dart';

/// Use case to get referral statistics
@injectable
class GetMyReferralStats {
  final ReferralRepository repository;

  GetMyReferralStats(this.repository);

  /// Get the user's referral statistics
  Future<Either<Failure, ReferralStats>> call() async {
    return await repository.getMyReferralStats();
  }
}
