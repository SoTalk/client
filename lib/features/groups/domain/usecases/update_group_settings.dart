import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/group_settings.dart';
import '../repositories/group_repository.dart';

@lazySingleton
class UpdateGroupSettings {
  final GroupRepository repository;

  UpdateGroupSettings(this.repository);

  Future<Either<Failure, void>> call({
    required String groupId,
    required GroupSettings settings,
  }) {
    return repository.updateGroupSettings(
      groupId: groupId,
      settings: settings,
    );
  }
}
