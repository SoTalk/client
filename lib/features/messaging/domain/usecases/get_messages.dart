import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/message.dart';
import '../repositories/message_repository.dart';

/// Use case to get messages for a conversation
@injectable
class GetMessages {
  final MessageRepository repository;

  GetMessages(this.repository);

  Future<Either<Failure, List<Message>>> call({
    required String conversationId,
    int limit = 50,
    String? beforeId,
  }) async {
    return await repository.getMessages(
      conversationId: conversationId,
      limit: limit,
      beforeId: beforeId,
    );
  }
}
