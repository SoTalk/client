import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/conversation.dart';
import '../repositories/conversation_repository.dart';

/// Use case to create or get existing direct conversation
@injectable
class CreateConversation {
  final ConversationRepository repository;

  CreateConversation(this.repository);

  /// Create a direct conversation with a participant
  /// If conversation already exists, returns the existing one
  Future<Either<Failure, Conversation>> call({
    required String participantId,
  }) async {
    return await repository.getOrCreateDirectConversation(
      participantId: participantId,
    );
  }
}
