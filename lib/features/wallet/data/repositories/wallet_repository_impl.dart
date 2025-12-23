import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/payment_confirm_response.dart';
import '../../domain/entities/payment_send_response.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../datasources/wallet_api.dart';

/// Implementation of WalletRepository
@LazySingleton(as: WalletRepository)
class WalletRepositoryImpl implements WalletRepository {
  final WalletApi api;

  WalletRepositoryImpl({required this.api});

  @override
  Future<Either<Failure, List<Wallet>>> getWallets() async {
    try {
      final models = await api.getWallets();
      final wallets = models.map((m) => m.toEntity()).toList();
      return Right(wallets);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Wallet>> getWallet({required String walletId}) async {
    try {
      final model = await api.getWallet(walletId);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Wallet>> getWalletByAddress({
    required String address,
  }) async {
    try {
      final model = await api.getWalletByAddress(address);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Wallet>> refreshWallet({
    required String walletId,
  }) async {
    try {
      final model = await api.refreshWallet(walletId);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Transaction>>> getTransactions({
    required String walletId,
    int limit = 50,
    String? beforeId,
  }) async {
    try {
      final models = await api.getTransactions(
        walletId: walletId,
        limit: limit,
        beforeId: beforeId,
      );
      final transactions = models.map((m) => m.toEntity()).toList();
      return Right(transactions);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Transaction>> getTransaction({
    required String transactionId,
  }) async {
    try {
      final model = await api.getTransaction(transactionId);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Transaction>> getTransactionBySignature({
    required String signature,
  }) async {
    try {
      final model = await api.getTransactionBySignature(signature);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PaymentSendResponse>> sendPayment({
    required String walletId,
    required String toAddress,
    required int amount,
    String? toUserId,
    String? tokenMint,
    String? message,
  }) async {
    try {
      final model = await api.sendPayment(
        walletId: walletId,
        toAddress: toAddress,
        amount: amount,
        toUserId: toUserId,
        tokenMint: tokenMint,
        message: message,
      );
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PaymentConfirmResponse>> confirmPayment({
    required String transactionId,
    required String transactionSignature,
  }) async {
    try {
      final model = await api.confirmPayment(
        transactionId: transactionId,
        transactionSignature: transactionSignature,
      );
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Failure _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkFailure('Connection timeout');
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = error.response?.data?['error'] ??
            error.response?.data?['message'] ??
            'Server error';
        if (statusCode == 401) {
          return AuthFailure(message);
        } else if (statusCode == 404) {
          return ServerFailure('Resource not found');
        } else if (statusCode == 500) {
          return ServerFailure('Internal server error');
        }
        return ServerFailure(message);
      case DioExceptionType.cancel:
        return const NetworkFailure('Request cancelled');
      case DioExceptionType.connectionError:
        return const NetworkFailure('No internet connection');
      case DioExceptionType.badCertificate:
        return const NetworkFailure('Certificate error');
      case DioExceptionType.unknown:
      default:
        return ServerFailure(error.message ?? 'Unknown error');
    }
  }
}
