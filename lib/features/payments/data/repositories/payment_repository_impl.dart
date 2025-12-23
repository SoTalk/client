import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:sotalk/core/errors/failures.dart';
import '../../domain/entities/payment_request.dart';
import '../../domain/repositories/payment_repository.dart';
import '../datasources/payment_api.dart';

@LazySingleton(as: PaymentRepository)
class PaymentRepositoryImpl implements PaymentRepository {
  final PaymentApi api;

  PaymentRepositoryImpl(this.api);

  @override
  Future<Either<Failure, PaymentRequest>> createPaymentRequest({
    required String conversationId,
    required String toUserId,
    required int amount,
    String? tokenMint,
    required String message,
  }) async {
    try {
      final result = await api.createPaymentRequest({
        'conversation_id': conversationId,
        'to_user_id': toUserId,
        'amount': amount,
        if (tokenMint != null) 'token_mint': tokenMint,
        'message': message,
      });
      return Right(result.toEntity());
    } on DioException catch (e) {
      return Left(ServerFailure(
        e.response?.data['error'] ?? 'Failed to create payment request',
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PaymentRequest>> sendPayment({
    required String conversationId,
    required String toUserId,
    required int amount,
    String? tokenMint,
    String? message,
  }) async {
    try {
      final result = await api.createPaymentRequest({
        'conversation_id': conversationId,
        'to_user_id': toUserId,
        'amount': amount,
        if (tokenMint != null) 'token_mint': tokenMint,
        if (message != null) 'message': message,
      });
      return Right(result.toEntity());
    } on DioException catch (e) {
      return Left(ServerFailure(
        e.response?.data['error'] ?? 'Failed to send payment',
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PaymentRequest>> acceptPayment({
    required String paymentRequestId,
  }) async {
    try {
      final result = await api.acceptPayment(paymentRequestId);
      return Right(result.toEntity());
    } on DioException catch (e) {
      return Left(ServerFailure(
        e.response?.data['error'] ?? 'Failed to accept payment',
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PaymentRequest>> rejectPayment({
    required String paymentRequestId,
  }) async {
    try {
      final result = await api.rejectPayment(paymentRequestId);
      return Right(result.toEntity());
    } on DioException catch (e) {
      return Left(ServerFailure(
        e.response?.data['error'] ?? 'Failed to reject payment',
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PaymentRequest>>> getPaymentHistory({
    required String conversationId,
    int limit = 50,
    String? beforeId,
  }) async {
    try {
      final result = await api.getPaymentHistory(
        conversationId,
        limit,
        beforeId,
      );
      return Right(result.map((model) => model.toEntity()).toList());
    } on DioException catch (e) {
      return Left(ServerFailure(
        e.response?.data['error'] ?? 'Failed to get payment history',
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PaymentRequest>>> getAllPaymentHistory({
    int limit = 50,
    String? beforeId,
  }) async {
    try {
      final result = await api.getAllPaymentHistory(limit, beforeId);
      return Right(result.map((model) => model.toEntity()).toList());
    } on DioException catch (e) {
      return Left(ServerFailure(
        e.response?.data['error'] ?? 'Failed to get payment history',
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PaymentRequest>> getPaymentRequest({
    required String paymentRequestId,
  }) async {
    try {
      final result = await api.getPaymentRequest(paymentRequestId);
      return Right(result.toEntity());
    } on DioException catch (e) {
      return Left(ServerFailure(
        e.response?.data['error'] ?? 'Failed to get payment request',
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
