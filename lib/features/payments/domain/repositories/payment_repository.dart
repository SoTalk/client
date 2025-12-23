import 'package:dartz/dartz.dart';
import 'package:sotalk/core/errors/failures.dart';
import '../entities/payment_request.dart';

abstract class PaymentRepository {
  /// Create a payment request
  Future<Either<Failure, PaymentRequest>> createPaymentRequest({
    required String conversationId,
    required String toUserId,
    required int amount,
    String? tokenMint,
    required String message,
  });

  /// Send a payment
  Future<Either<Failure, PaymentRequest>> sendPayment({
    required String conversationId,
    required String toUserId,
    required int amount,
    String? tokenMint,
    String? message,
  });

  /// Accept a payment request
  Future<Either<Failure, PaymentRequest>> acceptPayment({
    required String paymentRequestId,
  });

  /// Reject a payment request
  Future<Either<Failure, PaymentRequest>> rejectPayment({
    required String paymentRequestId,
  });

  /// Get payment history for a conversation
  Future<Either<Failure, List<PaymentRequest>>> getPaymentHistory({
    required String conversationId,
    int limit = 50,
    String? beforeId,
  });

  /// Get all payment history for current user
  Future<Either<Failure, List<PaymentRequest>>> getAllPaymentHistory({
    int limit = 50,
    String? beforeId,
  });

  /// Get a specific payment request
  Future<Either<Failure, PaymentRequest>> getPaymentRequest({
    required String paymentRequestId,
  });
}
