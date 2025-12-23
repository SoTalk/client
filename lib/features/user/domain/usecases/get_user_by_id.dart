import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user_profile.dart';
import '../repositories/user_repository.dart';

@injectable
class GetUserById {
  final UserRepository repository;

  GetUserById(this.repository);

  Future<Either<Failure, UserProfile>> call(String userId) async {
    return await repository.getUserById(userId);
  }
}
