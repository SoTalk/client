import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/message.dart';
import '../repositories/message_repository.dart';

/// Use case to send a message
@injectable
class SendMessage {
  final MessageRepository repository;

  SendMessage(this.repository);

  Future<Either<Failure, Message>> call({
    required String recipientId,
    required String content,
    required MessageType contentType,
    String? replyToId,
  }) async {
    return await repository.sendMessage(
      recipientId: recipientId,
      content: content,
      contentType: contentType,
      replyToId: replyToId,
    );
  }
}
