import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/repositories/passkey_repository.dart';
import '../datasources/passkey_api.dart';
import '../models/passkey_models.dart';

/// Implementation of PasskeyRepository
@LazySingleton(as: PasskeyRepository)
class PasskeyRepositoryImpl implements PasskeyRepository {
  final PasskeyApi api;

  PasskeyRepositoryImpl({required this.api});

  @override
  Future<Either<Failure, RegisterPasskeyBeginResponse>>
      beginRegistration() async {
    try {
      final response = await api.registerBegin();
      return Right(response);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, RegisterPasskeyFinishResponse>> finishRegistration(
    Map<String, dynamic> credentialResponse,
  ) async {
    try {
      final request = RegisterPasskeyFinishRequest(
        credentialResponse: credentialResponse,
      );
      final response = await api.registerFinish(request);
      return Right(response);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthenticatePasskeyBeginResponse>>
      beginAuthentication() async {
    try {
      final response = await api.authenticateBegin();
      return Right(response);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthenticatePasskeyFinishResponse>>
      finishAuthentication(
    Map<String, dynamic> assertionResponse,
  ) async {
    try {
      final request = AuthenticatePasskeyFinishRequest(
        assertionResponse: assertionResponse,
      );
      final response = await api.authenticateFinish(request);
      return Right(response);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PasskeyModel>>> getPasskeys() async {
    try {
      final response = await api.getPasskeys();
      return Right(response.passkeys);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deletePasskey(String credentialId) async {
    try {
      await api.deletePasskey(credentialId);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Failure _handleDioError(DioException e) {
    if (e.response != null) {
      final statusCode = e.response!.statusCode;
      final data = e.response!.data;

      String message = 'An error occurred';
      if (data is Map && data.containsKey('message')) {
        message = data['message'].toString();
      } else if (data is Map && data.containsKey('error')) {
        message = data['error'].toString();
      }

      if (statusCode == 400) {
        return ValidationFailure(message);
      } else if (statusCode == 401) {
        return AuthFailure(message);
      } else if (statusCode == 404) {
        return ServerFailure(message, statusCode: 404);
      } else {
        return ServerFailure(message);
      }
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return NetworkFailure('Connection timeout');
    }

    if (e.type == DioExceptionType.connectionError) {
      return NetworkFailure('No internet connection');
    }

    return ServerFailure(e.message ?? 'Unknown error occurred');
  }
}
