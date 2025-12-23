import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:sotalk/core/errors/failures.dart';
import '../entities/payment_request.dart';
import '../repositories/payment_repository.dart';

@lazySingleton
class CreatePaymentRequest {
  final PaymentRepository repository;

  CreatePaymentRequest(this.repository);

  Future<Either<Failure, PaymentRequest>> call({
    required String conversationId,
    required String toUserId,
    required int amount,
    String? tokenMint,
    required String message,
  }) {
    return repository.createPaymentRequest(
      conversationId: conversationId,
      toUserId: toUserId,
      amount: amount,
      tokenMint: tokenMint,
      message: message,
    );
  }
}
