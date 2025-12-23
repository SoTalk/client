import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/auth_repository.dart';

/// Use case to delete user account permanently
/// Removes account from backend and clears all local data
@injectable
class DeleteAccount {
  final AuthRepository repository;

  DeleteAccount(this.repository);

  /// Delete current user account
  /// Calls backend to delete account and clears all local data
  Future<Either<Failure, void>> call() async {
    return await repository.deleteAccount();
  }
}
