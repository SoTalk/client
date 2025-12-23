import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Use case to get currently logged in user
/// Returns cached user or fetches from API
@injectable
class GetCurrentUser {
  final AuthRepository repository;

  GetCurrentUser(this.repository);

  /// Get current authenticated user
  /// Returns User entity if authenticated, or Failure if not
  Future<Either<Failure, User>> call() async {
    return await repository.getCurrentUser();
  }
}
