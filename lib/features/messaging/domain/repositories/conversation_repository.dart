import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/conversation.dart';
import '../entities/message.dart';

/// Conversation repository interface
/// Defines contract for conversation operations
abstract class ConversationRepository {
  /// Get all conversations for current user
  Future<Either<Failure, List<Conversation>>> getConversations();

  /// Get a single conversation by ID
  Future<Either<Failure, Conversation>> getConversation(String id);

  /// Create a new direct conversation
  Future<Either<Failure, Conversation>> createDirectConversation({
    required String participantId,
  });

  /// Get or create direct conversation with a user
  Future<Either<Failure, Conversation>> getOrCreateDirectConversation({
    required String participantId,
  });

  /// Delete a conversation
  Future<Either<Failure, void>> deleteConversation(String id);

  /// Archive a conversation
  Future<Either<Failure, void>> archiveConversation(String id);

  /// Unarchive a conversation
  Future<Either<Failure, void>> unarchiveConversation(String id);

  /// Mark conversation as favorite
  Future<Either<Failure, void>> favoriteConversation(String id);

  /// Remove conversation from favorites
  Future<Either<Failure, void>> unfavoriteConversation(String id);

  /// Get shared media in conversation
  Future<Either<Failure, List<String>>> getSharedMedia({
    required String conversationId,
    String? mediaType,
  });

  /// Get pinned messages in conversation
  Future<Either<Failure, List<Message>>> getPinnedMessages(String conversationId);
}
