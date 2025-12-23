import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/group.dart';
import '../entities/group_member.dart';
import '../entities/group_settings.dart';

abstract class GroupRepository {
  Future<Either<Failure, Group>> createGroup({
    required String name,
    String? description,
    String? avatar,
    int maxMembers = 256,
    GroupSettings? settings,
  });

  Future<Either<Failure, Group>> getGroupDetails(String groupId);

  Future<Either<Failure, Group>> updateGroup({
    required String groupId,
    String? name,
    String? description,
    String? avatar,
    int? maxMembers,
  });

  Future<Either<Failure, void>> deleteGroup(String groupId);

  Future<Either<Failure, void>> addMember({
    required String groupId,
    required String userId,
    MemberRole role = MemberRole.member,
  });

  Future<Either<Failure, void>> removeMember({
    required String groupId,
    required String userId,
  });

  Future<Either<Failure, List<GroupMember>>> getGroupMembers(String groupId);

  Future<Either<Failure, void>> updateMemberRole({
    required String groupId,
    required String userId,
    required MemberRole role,
  });

  Future<Either<Failure, void>> updateGroupSettings({
    required String groupId,
    required GroupSettings settings,
  });

  Future<Either<Failure, void>> leaveGroup(String groupId);

  Future<Either<Failure, List<Group>>> getUserGroups();
}
