import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/user_repository.dart';

@injectable
class SendInvitation {
  final UserRepository repository;

  SendInvitation(this.repository);

  Future<Either<Failure, Map<String, dynamic>>> call({
    required String walletAddress,
    required String email,
  }) async {
    return await repository.sendInvitation(
      walletAddress: walletAddress,
      email: email,
    );
  }
}
