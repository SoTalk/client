import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/channel.dart';
import '../../domain/entities/channel_admin.dart';
import '../../domain/entities/channel_subscriber.dart';
import '../../domain/repositories/channel_repository.dart';
import '../datasources/channel_api.dart';

@LazySingleton(as: ChannelRepository)
class ChannelRepositoryImpl implements ChannelRepository {
  final ChannelApi api;

  ChannelRepositoryImpl(this.api);

  @override
  Future<Either<Failure, Channel>> createChannel({
    required String name,
    required String username,
    String? description,
    String? avatar,
    bool isPublic = true,
  }) async {
    try {
      final body = {
        'name': name,
        'username': username,
        if (description != null) 'description': description,
        if (avatar != null) 'avatar': avatar,
        'is_public': isPublic,
      };

      final model = await api.createChannel(body);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, Channel>> getChannelByUsername(String username) async {
    try {
      final model = await api.getChannelByUsername(username);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, Channel>> getChannelById(String channelId) async {
    try {
      final model = await api.getChannelById(channelId);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, Channel>> updateChannel({
    required String channelId,
    String? name,
    String? username,
    String? description,
    String? avatar,
    bool? isPublic,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (username != null) body['username'] = username;
      if (description != null) body['description'] = description;
      if (avatar != null) body['avatar'] = avatar;
      if (isPublic != null) body['is_public'] = isPublic;

      final model = await api.updateChannel(channelId, body);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, void>> deleteChannel(String channelId) async {
    try {
      await api.deleteChannel(channelId);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, void>> subscribe(String channelId) async {
    try {
      await api.subscribe(channelId);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, void>> unsubscribe(String channelId) async {
    try {
      await api.unsubscribe(channelId);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, void>> toggleNotifications({
    required String channelId,
    required bool enabled,
  }) async {
    try {
      await api.toggleNotifications(channelId, enabled);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<ChannelSubscriber>>> getSubscribers(
    String channelId,
  ) async {
    try {
      final models = await api.getSubscribers(channelId);
      return Right(models.map((m) => m.toEntity()).toList());
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, void>> addAdmin({
    required String channelId,
    required String userId,
    required List<AdminPermission> permissions,
  }) async {
    try {
      await api.addAdmin(channelId, userId, permissions);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, void>> removeAdmin({
    required String channelId,
    required String userId,
  }) async {
    try {
      await api.removeAdmin(channelId, userId);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<ChannelAdmin>>> getAdmins(
    String channelId,
  ) async {
    try {
      // TODO: Implement when backend has this endpoint
      return const Right([]);
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<Channel>>> getPublicChannels() async {
    try {
      final models = await api.getPublicChannels();
      return Right(models.map((m) => m.toEntity()).toList());
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<Channel>>> getSubscribedChannels() async {
    try {
      final models = await api.getSubscribedChannels();
      return Right(models.map((m) => m.toEntity()).toList());
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<Channel>>> searchChannels(String query) async {
    try {
      final models = await api.searchChannels(query);
      return Right(models.map((m) => m.toEntity()).toList());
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
