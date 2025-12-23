import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/group.dart';
import '../repositories/group_repository.dart';

@lazySingleton
class GetGroupDetails {
  final GroupRepository repository;

  GetGroupDetails(this.repository);

  Future<Either<Failure, Group>> call(String groupId) {
    return repository.getGroupDetails(groupId);
  }
}
