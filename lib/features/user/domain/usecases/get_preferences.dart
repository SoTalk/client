import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user_preferences.dart';
import '../repositories/user_repository.dart';

/// Use case to get user preferences
@injectable
class GetPreferences {
  final UserRepository repository;

  GetPreferences(this.repository);

  Future<Either<Failure, UserPreferences>> call() async {
    return await repository.getPreferences();
  }
}
