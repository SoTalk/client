import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:sotalk/core/errors/failures.dart';
import '../entities/payment_request.dart';
import '../repositories/payment_repository.dart';

@lazySingleton
class AcceptPayment {
  final PaymentRepository repository;

  AcceptPayment(this.repository);

  Future<Either<Failure, PaymentRequest>> call({
    required String paymentRequestId,
  }) {
    return repository.acceptPayment(
      paymentRequestId: paymentRequestId,
    );
  }
}
