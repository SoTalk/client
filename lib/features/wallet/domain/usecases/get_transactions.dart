import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/transaction.dart';
import '../repositories/wallet_repository.dart';

/// Get Transactions Use Case
/// Fetches transaction history for a wallet
@lazySingleton
class GetTransactions {
  final WalletRepository repository;

  GetTransactions(this.repository);

  Future<Either<Failure, List<Transaction>>> call({
    required String walletId,
    int limit = 50,
    String? beforeId,
  }) async {
    return await repository.getTransactions(
      walletId: walletId,
      limit: limit,
      beforeId: beforeId,
    );
  }
}
