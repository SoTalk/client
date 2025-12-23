import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/payment_send_response.dart';
import '../repositories/wallet_repository.dart';

@injectable
class SendPayment {
  final WalletRepository repository;

  SendPayment(this.repository);

  Future<Either<Failure, PaymentSendResponse>> call({
    required String walletId,
    required String toAddress,
    required int amount, // in lamports
    String? toUserId,
    String? tokenMint,
    String? message,
  }) async {
    return await repository.sendPayment(
      walletId: walletId,
      toAddress: toAddress,
      amount: amount,
      toUserId: toUserId,
      tokenMint: tokenMint,
      message: message,
    );
  }
}
