import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/referral_repository.dart';

/// Use case to validate a referral code
@injectable
class ValidateReferralCode {
  final ReferralRepository repository;

  ValidateReferralCode(this.repository);

  /// Validate if a referral code is valid
  Future<Either<Failure, bool>> call(String code) async {
    return await repository.validateReferralCode(code);
  }
}
