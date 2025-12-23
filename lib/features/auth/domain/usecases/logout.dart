import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/auth_repository.dart';

/// Use case to logout user
/// Clears all stored tokens and user data
@injectable
class Logout {
  final AuthRepository repository;

  Logout(this.repository);

  /// Logout current user
  /// Clears access token, refresh token, and cached user data
  Future<Either<Failure, void>> call() async {
    return await repository.logout();
  }
}
