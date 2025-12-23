import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user_profile.dart';
import '../repositories/user_repository.dart';

/// Use case to update user profile
@injectable
class UpdateProfile {
  final UserRepository repository;

  UpdateProfile(this.repository);

  Future<Either<Failure, UserProfile>> call({
    String? username,
    String? displayName,
    String? avatar,
    String? bio,
  }) async {
    return await repository.updateProfile(
      username: username,
      displayName: displayName,
      avatar: avatar,
      bio: bio,
    );
  }
}
