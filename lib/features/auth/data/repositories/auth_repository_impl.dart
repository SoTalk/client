import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_api.dart';
import '../datasources/auth_local_datasource.dart';

/// Implementation of AuthRepository
/// Handles auth operations using API and local data sources
@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthApi api;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.api,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, ({User user, String mnemonic})>> generateWallet({
    required String username,
    String? referralCode,
  }) async {
    try {
      final body = <String, dynamic>{
        'username': username,
      };
      if (referralCode != null && referralCode.isNotEmpty) {
        body['referral_code'] = referralCode;
      }

      final response = await api.generateWallet(body);

      // Store tokens and user data
      await localDataSource.saveAccessToken(response.accessToken);
      await localDataSource.saveRefreshToken(response.refreshToken);
      await localDataSource.saveUserId(response.user.id);
      await localDataSource.saveWalletAddress(response.user.walletAddress);
      await localDataSource.cacheUser(response.user);

      // Return user and mnemonic (NEVER store mnemonic!)
      return Right((
        user: response.user.toEntity(),
        mnemonic: response.mnemonic!,
      ));
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    try {
      // Try to get cached user first
      final cachedUser = localDataSource.getCachedUser();
      if (cachedUser != null) {
        return Right(cachedUser.toEntity());
      }

      // Fetch from API if not cached
      final userModel = await api.getCurrentUser();
      await localDataSource.cacheUser(userModel);

      return Right(userModel.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> refreshToken(String refreshToken) async {
    try {
      final response = await api.refreshToken({
        'refresh_token': refreshToken,
      });

      // Update stored tokens
      await localDataSource.saveAccessToken(response.accessToken);
      await localDataSource.saveRefreshToken(response.refreshToken);

      return Right(response.accessToken);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      // Call logout endpoint
      await api.logout();

      // Clear all local data
      await localDataSource.clearAll();

      return const Right(null);
    } on DioException catch (e) {
      // Even if API call fails, clear local data
      await localDataSource.clearAll();
      return Left(_handleDioError(e));
    } catch (e) {
      await localDataSource.clearAll();
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount() async {
    try {
      // Call delete account endpoint
      await api.deleteAccount();

      // Clear all local data
      await localDataSource.clearAll();

      return const Right(null);
    } on DioException catch (e) {
      // Even if API call fails, clear local data
      await localDataSource.clearAll();
      return Left(_handleDioError(e));
    } catch (e) {
      await localDataSource.clearAll();
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    return await localDataSource.isAuthenticated();
  }

  @override
  Future<String?> getAccessToken() async {
    return await localDataSource.getAccessToken();
  }

  @override
  Future<String?> getRefreshToken() async {
    return await localDataSource.getRefreshToken();
  }

  /// Handle DioException and convert to appropriate Failure
  Failure _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkFailure('Connection timeout');

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final responseData = error.response?.data;

        // Safely extract message from response
        String message = 'Server error';
        if (responseData is Map<String, dynamic>) {
          message = responseData['message'] ?? message;
        } else if (responseData is String) {
          message = responseData;
        }

        if (statusCode == 401) {
          return AuthFailure(message);
        } else if (statusCode == 403) {
          return AuthFailure(message);
        } else if (statusCode == 404) {
          return ServerFailure(message, statusCode: statusCode);
        } else if (statusCode == 422) {
          return ValidationFailure(message);
        }
        return ServerFailure(message, statusCode: statusCode);

      case DioExceptionType.cancel:
        return const UnknownFailure('Request cancelled');

      case DioExceptionType.connectionError:
        return const NetworkFailure('No internet connection');

      default:
        return ServerFailure(error.message ?? 'Unknown error');
    }
  }
}
