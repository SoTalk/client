import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/group.dart';
import '../entities/group_settings.dart';
import '../repositories/group_repository.dart';

@lazySingleton
class CreateGroup {
  final GroupRepository repository;

  CreateGroup(this.repository);

  Future<Either<Failure, Group>> call({
    required String name,
    String? description,
    String? avatar,
    int maxMembers = 256,
    GroupSettings? settings,
  }) {
    return repository.createGroup(
      name: name,
      description: description,
      avatar: avatar,
      maxMembers: maxMembers,
      settings: settings,
    );
  }
}
