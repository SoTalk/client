import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/conversation_repository.dart';

/// Use case to archive a conversation
@injectable
class ArchiveConversation {
  final ConversationRepository repository;

  ArchiveConversation(this.repository);

  /// Archive a conversation by ID
  Future<Either<Failure, void>> call({
    required String conversationId,
  }) async {
    return await repository.archiveConversation(conversationId);
  }
}
