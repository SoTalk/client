import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/blocked_user.dart';
import '../repositories/privacy_repository.dart';

@lazySingleton
class GetBlockedUsers {
  final PrivacyRepository repository;

  GetBlockedUsers(this.repository);

  Future<Either<Failure, List<BlockedUser>>> call() {
    return repository.getBlockedUsers();
  }
}
