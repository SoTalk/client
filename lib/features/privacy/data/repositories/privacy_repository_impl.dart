import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/blocked_user.dart';
import '../../domain/entities/privacy_settings.dart';
import '../../domain/repositories/privacy_repository.dart';
import '../datasources/privacy_api.dart';

@LazySingleton(as: PrivacyRepository)
class PrivacyRepositoryImpl implements PrivacyRepository {
  final PrivacyApi api;

  PrivacyRepositoryImpl(this.api);

  @override
  Future<Either<Failure, PrivacySettings>> getPrivacySettings() async {
    try {
      final model = await api.getPrivacySettings();
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, PrivacySettings>> updatePrivacySettings({
    Visibility? profilePhotoVisibility,
    Visibility? lastSeenVisibility,
    Visibility? statusVisibility,
    bool? readReceiptsEnabled,
    bool? typingIndicatorEnabled,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (profilePhotoVisibility != null) {
        body['profile_photo_visibility'] = profilePhotoVisibility.name;
      }
      if (lastSeenVisibility != null) {
        body['last_seen_visibility'] = lastSeenVisibility.name;
      }
      if (statusVisibility != null) {
        body['status_visibility'] = statusVisibility.name;
      }
      if (readReceiptsEnabled != null) {
        body['read_receipts_enabled'] = readReceiptsEnabled;
      }
      if (typingIndicatorEnabled != null) {
        body['typing_indicator_enabled'] = typingIndicatorEnabled;
      }

      final model = await api.updatePrivacySettings(body);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, void>> blockUser(String userId) async {
    try {
      await api.blockUser(userId);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, void>> unblockUser(String userId) async {
    try {
      await api.unblockUser(userId);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<BlockedUser>>> getBlockedUsers() async {
    try {
      final models = await api.getBlockedUsers();
      return Right(models.map((m) => m.toEntity()).toList());
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> isUserBlocked(String userId) async {
    try {
      final isBlocked = await api.isUserBlocked(userId);
      return Right(isBlocked);
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  Failure _handleError(DioException error) {
    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final data = error.response!.data;

      // Handle both String and Map response data
      final message = data is Map<String, dynamic>
          ? (data['message'] ?? 'An error occurred')
          : (data?.toString() ?? 'An error occurred');

      if (statusCode == 401) {
        return const AuthFailure('Unauthorized');
      } else if (statusCode == 404) {
        return ServerFailure(message);
      } else if (statusCode! >= 500) {
        return const ServerFailure('Server error');
      }

      return ServerFailure(message);
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return const NetworkFailure('Connection timeout');
    }

    return const NetworkFailure('Network error');
  }
}
