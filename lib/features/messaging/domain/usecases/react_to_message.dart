import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/message_repository.dart';

@injectable
class ReactToMessage {
  final MessageRepository repository;

  ReactToMessage(this.repository);

  Future<Either<Failure, void>> call({
    required String messageId,
    required String emoji,
  }) async {
    return await repository.reactToMessage(
      messageId: messageId,
      emoji: emoji,
    );
  }
}
