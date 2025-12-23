import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/group_repository.dart';

@lazySingleton
class LeaveGroup {
  final GroupRepository repository;

  LeaveGroup(this.repository);

  Future<Either<Failure, void>> call(String groupId) {
    return repository.leaveGroup(groupId);
  }
}
