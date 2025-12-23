import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/referral_code.dart';
import '../../domain/entities/referral_history.dart';
import '../../domain/entities/referral_stats.dart';
import '../../domain/repositories/referral_repository.dart';
import '../datasources/referral_api.dart';

/// Implementation of ReferralRepository
@LazySingleton(as: ReferralRepository)
class ReferralRepositoryImpl implements ReferralRepository {
  final ReferralApi _api;

  ReferralRepositoryImpl(this._api);

  @override
  Future<Either<Failure, ReferralCode>> getMyReferralCode() async {
    try {
      final result = await _api.getMyReferralCode();
      return Right(result.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ReferralStats>> getMyReferralStats() async {
    try {
      final result = await _api.getMyReferralStats();
      return Right(result.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ReferralHistory>> getMyReferralHistory({
    int? limit,
    int? offset,
  }) async {
    try {
      final result = await _api.getMyReferralHistory(
        limit: limit,
        offset: offset,
      );
      return Right(result.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> validateReferralCode(String code) async {
    try {
      final result = await _api.validateReferralCode(code);
      return Right(result['valid'] as bool? ?? false);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
