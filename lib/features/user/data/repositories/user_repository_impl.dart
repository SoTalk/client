import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_preferences.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_api.dart';

/// Implementation of UserRepository
/// Handles user profile and preferences operations using API
@LazySingleton(as: UserRepository)
class UserRepositoryImpl implements UserRepository {
  final UserApi api;

  UserRepositoryImpl({required this.api});

  @override
  Future<Either<Failure, UserProfile>> getProfile() async {
    try {
      final model = await api.getProfile();
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserProfile>> updateProfile({
    String? username,
    String? displayName, // Kept for compatibility but not sent to backend
    String? avatar,
    String? bio,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (username != null) body['username'] = username;
      // displayName is ignored - backend only uses username
      if (avatar != null) body['avatar'] = avatar;
      if (bio != null) body['bio'] = bio;

      final model = await api.updateProfile(body);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserPreferences>> getPreferences() async {
    try {
      final model = await api.getPreferences();
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserPreferences>> updatePreferences({
    String? language,
    String? theme,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (language != null) body['language'] = language;
      if (theme != null) body['theme'] = theme;

      final model = await api.updatePreferences(body);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserProfile>> getUserById(String userId) async {
    try {
      final model = await api.getUserById(userId);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> checkWalletExists(
    String walletAddress,
  ) async {
    try {
      final result = await api.checkWalletExists(walletAddress);
      return Right(result);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> sendInvitation({
    required String walletAddress,
    required String email,
  }) async {
    try {
      final result = await api.sendInvitation(
        walletAddress: walletAddress,
        email: email,
      );
      return Right(result);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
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
        } else if (statusCode == 404) {
          return ServerFailure('Not found');
        } else if (statusCode == 422) {
          return ValidationFailure(message);
        }
        return ServerFailure(message);

      case DioExceptionType.cancel:
        return const ServerFailure('Request cancelled');

      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
      default:
        return const NetworkFailure('No internet connection');
    }
  }
}
