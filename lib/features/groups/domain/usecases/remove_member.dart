import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/group_repository.dart';

@lazySingleton
class RemoveMember {
  final GroupRepository repository;

  RemoveMember(this.repository);

  Future<Either<Failure, void>> call({
    required String groupId,
    required String userId,
  }) {
    return repository.removeMember(
      groupId: groupId,
      userId: userId,
    );
  }
}
