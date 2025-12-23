import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/message_repository.dart';

@injectable
class UnpinMessage {
  final MessageRepository repository;

  UnpinMessage(this.repository);

  Future<Either<Failure, void>> call({
    required String messageId,
    required String conversationId,
  }) async {
    return await repository.unpinMessage(
      messageId: messageId,
      conversationId: conversationId,
    );
  }
}
