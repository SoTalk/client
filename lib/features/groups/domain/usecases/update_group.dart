import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/group.dart';
import '../repositories/group_repository.dart';

@lazySingleton
class UpdateGroup {
  final GroupRepository repository;

  UpdateGroup(this.repository);

  Future<Either<Failure, Group>> call({
    required String groupId,
    String? name,
    String? description,
    String? avatar,
    int? maxMembers,
  }) {
    return repository.updateGroup(
      groupId: groupId,
      name: name,
      description: description,
      avatar: avatar,
      maxMembers: maxMembers,
    );
  }
}
