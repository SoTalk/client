import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/notification_settings.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_api.dart';

/// Implementation of NotificationRepository
/// Handles notification operations using API
@LazySingleton(as: NotificationRepository)
class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationApi api;

  NotificationRepositoryImpl({required this.api});

  @override
  Future<Either<Failure, NotificationSettings>> getSettings() async {
    try {
      final model = await api.getSettings();
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, NotificationSettings>> updateSettings({
    bool? messagesEnabled,
    bool? groupsEnabled,
    bool? channelsEnabled,
    bool? paymentsEnabled,
    bool? mentionsEnabled,
    bool? reactionsEnabled,
    bool? soundEnabled,
    bool? vibrationEnabled,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (messagesEnabled != null) body['messages_enabled'] = messagesEnabled;
      if (groupsEnabled != null) body['groups_enabled'] = groupsEnabled;
      if (channelsEnabled != null) body['channels_enabled'] = channelsEnabled;
      if (paymentsEnabled != null) body['payments_enabled'] = paymentsEnabled;
      if (mentionsEnabled != null) body['mentions_enabled'] = mentionsEnabled;
      if (reactionsEnabled != null) body['reactions_enabled'] = reactionsEnabled;
      if (soundEnabled != null) body['sound_enabled'] = soundEnabled;
      if (vibrationEnabled != null) body['vibration_enabled'] = vibrationEnabled;

      final model = await api.updateSettings(body);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> getUnreadCount() async {
    try {
      final count = await api.getUnreadCount();
      return Right(count);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markAsRead(String notificationId) async {
    try {
      await api.markAsRead(notificationId);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markAllAsRead() async {
    try {
      await api.markAllAsRead();
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteNotification(String notificationId) async {
    try {
      await api.deleteNotification(notificationId);
      return const Right(null);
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
