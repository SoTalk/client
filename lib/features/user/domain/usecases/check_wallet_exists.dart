import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/user_repository.dart';

@injectable
class CheckWalletExists {
  final UserRepository repository;

  CheckWalletExists(this.repository);

  Future<Either<Failure, Map<String, dynamic>>> call(
    String walletAddress,
  ) async {
    return await repository.checkWalletExists(walletAddress);
  }
}
