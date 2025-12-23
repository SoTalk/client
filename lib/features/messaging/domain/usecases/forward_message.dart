import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/message.dart';
import '../repositories/message_repository.dart';

@injectable
class ForwardMessage {
  final MessageRepository repository;

  ForwardMessage(this.repository);

  Future<Either<Failure, Message>> call({
    required String messageId,
    required List<String> conversationIds,
  }) async {
    return await repository.forwardMessage(
      messageId: messageId,
      conversationIds: conversationIds,
    );
  }
}
