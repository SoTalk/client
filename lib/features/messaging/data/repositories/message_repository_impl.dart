import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/message_repository.dart';
import '../datasources/message_local_datasource.dart';
import '../datasources/messaging_api.dart';
import '../models/message_model.dart';
import '../models/send_message_request.dart';

/// Implementation of MessageRepository
@LazySingleton(as: MessageRepository)
class MessageRepositoryImpl implements MessageRepository {
  final MessagingApi api;
  final MessageLocalDataSource localDataSource;

  MessageRepositoryImpl({
    required this.api,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, Message>> sendMessage({
    required String recipientId,
    required String content,
    required MessageType contentType,
    String? replyToId,
  }) async {
    try {
      final request = SendMessageRequest(
        recipientId: recipientId,
        content: content,
        contentType: contentType.value,
        signature: null,
        replyToId: replyToId,
      );

      final messageModel = await api.sendMessage(request);

      return Right(messageModel.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Message>>> getMessages({
    required String conversationId,
    int limit = 50,
    String? beforeId,
  }) async {
    try {
      // STEP 1: Return cached messages immediately (only for initial load)
      if (beforeId == null) {
        final cachedMessages = localDataSource.getCachedMessages(conversationId);
        if (cachedMessages != null && cachedMessages.isNotEmpty) {
          print('💾 Returning ${cachedMessages.length} cached messages');

          // Return cache immediately
          final cachedEntities = cachedMessages.map((m) => m.toEntity()).toList();

          // STEP 2: Trigger background refresh (don't await)
          _refreshMessagesInBackground(conversationId, limit);

          return Right(cachedEntities);
        }
      }

      // STEP 3: No cache available, fetch from API
      print('🌐 Fetching messages from backend...');
      final messages = await api.getMessages(
        conversationId: conversationId,
        limit: limit,
        beforeId: beforeId,
      );

      // STEP 4: Cache the fetched messages (only for initial load)
      if (beforeId == null) {
        await localDataSource.cacheMessages(conversationId, messages);
        print('💾 Cached ${messages.length} messages');
      }

      return Right(messages.map((m) => m.toEntity()).toList());
    } on DioException catch (e) {
      // If network fails, try to return cache as fallback
      if (beforeId == null) {
        final cachedMessages = localDataSource.getCachedMessages(conversationId);
        if (cachedMessages != null && cachedMessages.isNotEmpty) {
          print('⚠️ Network failed, returning ${cachedMessages.length} cached messages');
          return Right(cachedMessages.map((m) => m.toEntity()).toList());
        }
      }
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  /// Background refresh messages (don't block UI)
  Future<void> _refreshMessagesInBackground(String conversationId, int limit) async {
    try {
      print('🔄 Background: Refreshing messages from API...');
      final messages = await api.getMessages(
        conversationId: conversationId,
        limit: limit,
      );

      // Update cache
      await localDataSource.cacheMessages(conversationId, messages);
      print('✅ Background: Cache updated with ${messages.length} messages');
    } catch (e) {
      print('⚠️ Background refresh failed: $e');
      // Silently fail - user already sees cached data
    }
  }

  @override
  Future<Either<Failure, void>> markAsRead({
    required String conversationId,
    required List<String> messageIds,
  }) async {
    try {
      await api.markAsRead({
        'conversation_id': conversationId,
        'message_ids': messageIds,
      });

      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMessage(String messageId) async {
    try {
      await api.deleteMessage(messageId);

      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Message>>> searchMessages({
    required String conversationId,
    required String query,
  }) async {
    try {
      final messages = await api.searchMessages({
        'conversation_id': conversationId,
        'query': query,
      });

      return Right(messages.map((m) => m.toEntity()).toList());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Message>> getMessage(String messageId) async {
    try {
      final message = await api.getMessage(messageId);
      return Right(message.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> reactToMessage({
    required String messageId,
    required String emoji,
  }) async {
    try {
      await api.addReaction(messageId, emoji);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> removeReaction({
    required String messageId,
    required String emoji,
  }) async {
    try {
      await api.removeReaction(messageId, emoji);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> pinMessage({
    required String messageId,
    required String conversationId,
  }) async {
    try {
      await api.pinMessage(messageId, conversationId);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> unpinMessage({
    required String messageId,
    required String conversationId,
  }) async {
    try {
      await api.unpinMessage(messageId, conversationId);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Message>> forwardMessage({
    required String messageId,
    required List<String> conversationIds,
  }) async {
    try {
      final message = await api.forwardMessage(messageId, conversationIds);
      return Right(message.toEntity());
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
        final message = error.response?.data['message'] ?? 'Server error';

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
