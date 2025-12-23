import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/message.dart';
import '../repositories/conversation_repository.dart';

@injectable
class GetPinnedMessages {
  final ConversationRepository repository;

  GetPinnedMessages(this.repository);

  Future<Either<Failure, List<Message>>> call(String conversationId) async {
    return await repository.getPinnedMessages(conversationId);
  }
}
