import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/referral_code.dart';
import '../repositories/referral_repository.dart';

/// Use case to get user's referral code
@injectable
class GetMyReferralCode {
  final ReferralRepository repository;

  GetMyReferralCode(this.repository);

  /// Get the user's referral code
  Future<Either<Failure, ReferralCode>> call() async {
    return await repository.getMyReferralCode();
  }
}
