import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/conversation_repository.dart';

/// Use case to permanently delete a conversation
@injectable
class DeleteConversation {
  final ConversationRepository repository;

  DeleteConversation(this.repository);

  /// Delete a conversation by ID
  Future<Either<Failure, void>> call({
    required String conversationId,
  }) async {
    return await repository.deleteConversation(conversationId);
  }
}
