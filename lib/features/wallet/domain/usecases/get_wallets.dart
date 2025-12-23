import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/wallet.dart';
import '../repositories/wallet_repository.dart';

/// Get Wallets Use Case
/// Fetches all wallets for the current user
@lazySingleton
class GetWallets {
  final WalletRepository repository;

  GetWallets(this.repository);

  Future<Either<Failure, List<Wallet>>> call() async {
    return await repository.getWallets();
  }
}
