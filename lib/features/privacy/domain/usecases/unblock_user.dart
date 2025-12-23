import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/privacy_repository.dart';

@lazySingleton
class UnblockUser {
  final PrivacyRepository repository;

  UnblockUser(this.repository);

  Future<Either<Failure, void>> call(String userId) {
    return repository.unblockUser(userId);
  }
}
