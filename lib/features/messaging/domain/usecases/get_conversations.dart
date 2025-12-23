import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/conversation.dart';
import '../repositories/conversation_repository.dart';

/// Use case to get all conversations
@injectable
class GetConversations {
  final ConversationRepository repository;

  GetConversations(this.repository);

  Future<Either<Failure, List<Conversation>>> call() async {
    return await repository.getConversations();
  }
}
