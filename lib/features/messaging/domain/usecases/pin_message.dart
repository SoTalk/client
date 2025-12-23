import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/message_repository.dart';

@injectable
class PinMessage {
  final MessageRepository repository;

  PinMessage(this.repository);

  Future<Either<Failure, void>> call({
    required String messageId,
    required String conversationId,
  }) async {
    return await repository.pinMessage(
      messageId: messageId,
      conversationId: conversationId,
    );
  }
}
