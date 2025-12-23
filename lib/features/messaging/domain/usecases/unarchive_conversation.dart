import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/conversation_repository.dart';

/// Use case to unarchive a conversation
@injectable
class UnarchiveConversation {
  final ConversationRepository repository;

  UnarchiveConversation(this.repository);

  /// Unarchive a conversation by ID
  Future<Either<Failure, void>> call({
    required String conversationId,
  }) async {
    return await repository.unarchiveConversation(conversationId);
  }
}
