import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/group_member.dart';
import '../repositories/group_repository.dart';

@lazySingleton
class AddMember {
  final GroupRepository repository;

  AddMember(this.repository);

  Future<Either<Failure, void>> call({
    required String groupId,
    required String userId,
    MemberRole role = MemberRole.member,
  }) {
    return repository.addMember(
      groupId: groupId,
      userId: userId,
      role: role,
    );
  }
}
