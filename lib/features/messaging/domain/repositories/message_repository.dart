import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/message.dart';

/// Message repository interface
/// Defines contract for message operations
abstract class MessageRepository {
  /// Send a new message
  Future<Either<Failure, Message>> sendMessage({
    required String recipientId,
    required String content,
    required MessageType contentType,
    String? replyToId,
  });

  /// Get messages for a conversation with pagination
  Future<Either<Failure, List<Message>>> getMessages({
    required String conversationId,
    int limit = 50,
    String? beforeId,
  });

  /// Mark messages as read
  Future<Either<Failure, void>> markAsRead({
    required String conversationId,
    required List<String> messageIds,
  });

  /// Delete a message
  Future<Either<Failure, void>> deleteMessage(String messageId);

  /// Search messages in a conversation
  Future<Either<Failure, List<Message>>> searchMessages({
    required String conversationId,
    required String query,
  });

  /// Get a single message by ID
  Future<Either<Failure, Message>> getMessage(String messageId);

  /// React to a message (add reaction)
  Future<Either<Failure, void>> reactToMessage({
    required String messageId,
    required String emoji,
  });

  /// Remove reaction from a message
  Future<Either<Failure, void>> removeReaction({
    required String messageId,
    required String emoji,
  });

  /// Pin a message in a conversation
  Future<Either<Failure, void>> pinMessage({
    required String messageId,
    required String conversationId,
  });

  /// Unpin a message from a conversation
  Future<Either<Failure, void>> unpinMessage({
    required String messageId,
    required String conversationId,
  });

  /// Forward a message to other conversations
  Future<Either<Failure, Message>> forwardMessage({
    required String messageId,
    required List<String> conversationIds,
  });
}
