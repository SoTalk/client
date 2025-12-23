import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/wallet.dart';
import '../repositories/wallet_repository.dart';

/// Refresh Wallet Use Case
/// Refreshes wallet balance from blockchain
@lazySingleton
class RefreshWallet {
  final WalletRepository repository;

  RefreshWallet(this.repository);

  Future<Either<Failure, Wallet>> call({required String walletId}) async {
    return await repository.refreshWallet(walletId: walletId);
  }
}
