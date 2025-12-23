import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user_preferences.dart';
import '../repositories/user_repository.dart';

/// Use case to update user preferences
@injectable
class UpdatePreferences {
  final UserRepository repository;

  UpdatePreferences(this.repository);

  Future<Either<Failure, UserPreferences>> call({
    String? language,
    String? theme,
  }) async {
    return await repository.updatePreferences(
      language: language,
      theme: theme,
    );
  }
}
