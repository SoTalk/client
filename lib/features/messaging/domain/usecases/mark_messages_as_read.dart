import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/message_repository.dart';

/// Use case to mark messages as read
@injectable
class MarkMessagesAsRead {
  final MessageRepository repository;

  MarkMessagesAsRead(this.repository);

  Future<Either<Failure, void>> call({
    required String conversationId,
    required List<String> messageIds,
  }) async {
    return await repository.markAsRead(
      conversationId: conversationId,
      messageIds: messageIds,
    );
  }
}
