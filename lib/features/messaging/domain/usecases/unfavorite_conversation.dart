import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/conversation_repository.dart';

/// Use case to remove a conversation from favorites
@injectable
class UnfavoriteConversation {
  final ConversationRepository repository;

  UnfavoriteConversation(this.repository);

  /// Remove a conversation from favorites by ID
  Future<Either<Failure, void>> call({
    required String conversationId,
  }) async {
    return await repository.unfavoriteConversation(conversationId);
  }
}
