import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/conversation_repository.dart';

/// Use case to mark a conversation as favorite
@injectable
class FavoriteConversation {
  final ConversationRepository repository;

  FavoriteConversation(this.repository);

  /// Mark a conversation as favorite by ID
  Future<Either<Failure, void>> call({
    required String conversationId,
  }) async {
    return await repository.favoriteConversation(conversationId);
  }
}
