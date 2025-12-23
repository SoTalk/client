import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/referral_history.dart';
import '../repositories/referral_repository.dart';

/// Use case to get referral history
@injectable
class GetMyReferralHistory {
  final ReferralRepository repository;

  GetMyReferralHistory(this.repository);

  /// Get the user's referral history with optional pagination
  Future<Either<Failure, ReferralHistory>> call({
    int? limit,
    int? offset,
  }) async {
    return await repository.getMyReferralHistory(
      limit: limit,
      offset: offset,
    );
  }
}
