import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/payment_confirm_response.dart';
import '../entities/payment_send_response.dart';
import '../entities/transaction.dart';
import '../entities/wallet.dart';

/// Wallet repository interface
/// Defines contract for wallet operations
abstract class WalletRepository {
  /// Get wallets for current user
  /// Returns list of wallets with balances
  Future<Either<Failure, List<Wallet>>> getWallets();

  /// Get wallet by ID
  /// [walletId] - ID of the wallet to fetch
  Future<Either<Failure, Wallet>> getWallet({required String walletId});

  /// Get wallet by address
  /// [address] - Solana wallet address
  Future<Either<Failure, Wallet>> getWalletByAddress({required String address});

  /// Refresh wallet balance
  /// [walletId] - ID of the wallet to refresh
  Future<Either<Failure, Wallet>> refreshWallet({required String walletId});

  /// Get transaction history for a wallet
  /// [walletId] - ID of the wallet
  /// [limit] - Number of transactions to fetch (default: 50)
  /// [beforeId] - Pagination cursor
  Future<Either<Failure, List<Transaction>>> getTransactions({
    required String walletId,
    int limit = 50,
    String? beforeId,
  });

  /// Get transaction by ID
  /// [transactionId] - ID of the transaction
  Future<Either<Failure, Transaction>> getTransaction({
    required String transactionId,
  });

  /// Get transaction by signature
  /// [signature] - Solana transaction signature
  Future<Either<Failure, Transaction>> getTransactionBySignature({
    required String signature,
  });

  /// Send payment (prepares unsigned transaction)
  /// Returns transaction details for client-side signing
  /// [walletId] - ID of the sender's wallet
  /// [toAddress] - Recipient's wallet address
  /// [amount] - Amount in lamports
  /// [toUserId] - Optional recipient user ID
  /// [tokenMint] - Optional SPL token mint address
  /// [message] - Optional message/memo
  Future<Either<Failure, PaymentSendResponse>> sendPayment({
    required String walletId,
    required String toAddress,
    required int amount,
    String? toUserId,
    String? tokenMint,
    String? message,
  });

  /// Confirm payment transaction after signing
  /// [transactionId] - Internal transaction ID from backend
  /// [transactionSignature] - Solana transaction signature
  Future<Either<Failure, PaymentConfirmResponse>> confirmPayment({
    required String transactionId,
    required String transactionSignature,
  });
}
