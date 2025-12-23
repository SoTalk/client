import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/conversation_repository.dart';
import '../datasources/conversation_local_datasource.dart';
import '../datasources/message_local_datasource.dart';
import '../datasources/messaging_api.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

/// Implementation of ConversationRepository
@LazySingleton(as: ConversationRepository)
class ConversationRepositoryImpl implements ConversationRepository {
  final MessagingApi api;
  final ConversationLocalDataSource localDataSource;
  final MessageLocalDataSource messageLocalDataSource;

  ConversationRepositoryImpl({
    required this.api,
    required this.localDataSource,
    required this.messageLocalDataSource,
  });

  @override
  Future<Either<Failure, List<Conversation>>> getConversations() async {
    try {
      // STEP 1: Check if cache exists and is fresh
      final cachedConversations = localDataSource.getCachedConversations();
      final isCacheStale = localDataSource.isCacheStale();

      if (cachedConversations != null && cachedConversations.isNotEmpty && !isCacheStale) {
        print('💾 Returning ${cachedConversations.length} FRESH cached conversations');

        // Return fresh cache immediately
        final cachedEntities = cachedConversations.map((c) => c.toEntity()).toList();

        // STEP 2: Still trigger background refresh to stay updated
        _refreshConversationsInBackground();

        return Right(cachedEntities);
      }

      // STEP 3: Cache is stale or doesn't exist, fetch from API
      if (cachedConversations != null && cachedConversations.isNotEmpty) {
        print('⚠️ Cache is STALE (${cachedConversations.length} conversations), fetching fresh data...');
      } else {
        print('🌐 No cache available, fetching conversations from backend...');
      }

      final conversations = await api.getConversations();

      // STEP 4: Cache the fetched conversations
      await localDataSource.cacheConversations(conversations);
      print('💾 Cached ${conversations.length} conversations');

      return Right(conversations.map((c) => c.toEntity()).toList());
    } on DioException catch (e) {
      // If network fails, try to return cache as fallback (even if stale)
      final cachedConversations = localDataSource.getCachedConversations();
      if (cachedConversations != null && cachedConversations.isNotEmpty) {
        print('⚠️ Network failed, returning ${cachedConversations.length} cached conversations (may be stale)');
        return Right(cachedConversations.map((c) => c.toEntity()).toList());
      }
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  /// Background refresh conversations (don't block UI)
  Future<void> _refreshConversationsInBackground() async {
    try {
      print('🔄 Background: Refreshing conversations from API...');
      final conversations = await api.getConversations();

      // Update cache
      await localDataSource.cacheConversations(conversations);
      print('✅ Background: Cache updated with ${conversations.length} conversations');
    } catch (e) {
      print('⚠️ Background refresh failed: $e');
      // Silently fail - user already sees cached data
    }
  }

  @override
  Future<Either<Failure, Conversation>> getConversation(String id) async {
    try {
      final conversation = await api.getConversation(id);

      return Right(conversation.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Conversation>> createDirectConversation({
    required String participantId,
  }) async {
    try {
      // Backend expects participant_id (singular) not participant_ids (array)
      final conversation = await api.createConversation({
        'participant_id': participantId,
        'type': 'direct',
      });

      return Right(conversation.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Conversation>> getOrCreateDirectConversation({
    required String participantId,
  }) async {
    // Try to find existing conversation first
    final conversationsResult = await getConversations();

    return conversationsResult.fold(
      (failure) => Left(failure),
      (conversations) async {
        // Look for existing direct conversation with this participant
        final existing = conversations.where((c) {
          return c.type == ConversationType.direct &&
              c.participantIds.contains(participantId);
        }).toList();

        if (existing.isNotEmpty) {
          return Right(existing.first);
        }

        // Create new conversation
        return await createDirectConversation(participantId: participantId);
      },
    );
  }

  @override
  Future<Either<Failure, void>> deleteConversation(String id) async {
    try {
      await api.deleteConversation(id);

      // Clear from cache to force refresh
      await localDataSource.clearAll();

      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> archiveConversation(String id) async {
    try {
      await api.archiveConversation(id);

      // Clear cache to force refresh
      await localDataSource.clearAll();

      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> unarchiveConversation(String id) async {
    try {
      await api.unarchiveConversation(id);

      // Clear cache to force refresh
      await localDataSource.clearAll();

      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> favoriteConversation(String id) async {
    try {
      await api.favoriteConversation(id);

      // Clear cache to force refresh
      await localDataSource.clearAll();

      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> unfavoriteConversation(String id) async {
    try {
      await api.unfavoriteConversation(id);

      // Clear cache to force refresh
      await localDataSource.clearAll();

      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getSharedMedia({
    required String conversationId,
    String? mediaType,
  }) async {
    try {
      // TODO: Implement when backend endpoint is ready
      // For now, return empty list
      return const Right([]);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Message>>> getPinnedMessages(
      String conversationId) async {
    try {
      final messages = await api.getPinnedMessages(conversationId);
      return Right(messages.map((m) => m.toEntity()).toList());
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
