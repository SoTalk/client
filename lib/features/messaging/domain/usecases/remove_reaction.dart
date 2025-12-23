import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/message_repository.dart';

@injectable
class RemoveReaction {
  final MessageRepository repository;

  RemoveReaction(this.repository);

  Future<Either<Failure, void>> call({
    required String messageId,
    required String emoji,
  }) async {
    return await repository.removeReaction(
      messageId: messageId,
      emoji: emoji,
    );
  }
}
