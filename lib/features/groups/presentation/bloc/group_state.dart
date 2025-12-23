import 'package:equatable/equatable.dart';
import '../../domain/entities/group.dart';
import '../../domain/entities/group_member.dart';

abstract class GroupState extends Equatable {
  const GroupState();

  @override
  List<Object?> get props => [];
}

class GroupInitial extends GroupState {
  const GroupInitial();
}

class GroupLoading extends GroupState {
  const GroupLoading();
}

class GroupsLoaded extends GroupState {
  final List<Group> groups;

  const GroupsLoaded(this.groups);

  @override
  List<Object?> get props => [groups];
}

class GroupDetailsLoaded extends GroupState {
  final Group group;
  final List<GroupMember> members;

  const GroupDetailsLoaded({
    required this.group,
    required this.members,
  });

  @override
  List<Object?> get props => [group, members];
}

class GroupCreated extends GroupState {
  final Group group;

  const GroupCreated(this.group);

  @override
  List<Object?> get props => [group];
}

class GroupUpdated extends GroupState {
  final Group group;

  const GroupUpdated(this.group);

  @override
  List<Object?> get props => [group];
}

class GroupDeleted extends GroupState {
  const GroupDeleted();
}

class GroupLeft extends GroupState {
  const GroupLeft();
}

class MemberAdded extends GroupState {
  const MemberAdded();
}

class MemberRemoved extends GroupState {
  const MemberRemoved();
}

class MemberRoleUpdated extends GroupState {
  const MemberRoleUpdated();
}

class GroupSettingsUpdated extends GroupState {
  const GroupSettingsUpdated();
}

class GroupError extends GroupState {
  final String message;

  const GroupError(this.message);

  @override
  List<Object?> get props => [message];
}
