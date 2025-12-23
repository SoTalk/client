import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:sotalk/core/errors/failures.dart';
import '../entities/payment_request.dart';
import '../repositories/payment_repository.dart';

@lazySingleton
class GetPaymentHistory {
  final PaymentRepository repository;

  GetPaymentHistory(this.repository);

  Future<Either<Failure, List<PaymentRequest>>> call({
    String? conversationId,
    int limit = 50,
    String? beforeId,
  }) {
    if (conversationId != null) {
      return repository.getPaymentHistory(
        conversationId: conversationId,
        limit: limit,
        beforeId: beforeId,
      );
    } else {
      return repository.getAllPaymentHistory(
        limit: limit,
        beforeId: beforeId,
      );
    }
  }
}
