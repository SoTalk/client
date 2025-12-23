import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/payment_confirm_response.dart';
import '../repositories/wallet_repository.dart';

@injectable
class ConfirmPayment {
  final WalletRepository repository;

  ConfirmPayment(this.repository);

  Future<Either<Failure, PaymentConfirmResponse>> call({
    required String transactionId,
    required String transactionSignature,
  }) async {
    return await repository.confirmPayment(
      transactionId: transactionId,
      transactionSignature: transactionSignature,
    );
  }
}
