import 'package:equatable/equatable.dart';
import '../../domain/entities/group_member.dart';
import '../../domain/entities/group_settings.dart';

abstract class GroupEvent extends Equatable {
  const GroupEvent();

  @override
  List<Object?> get props => [];
}

class LoadUserGroups extends GroupEvent {
  const LoadUserGroups();
}

class CreateGroupEvent extends GroupEvent {
  final String name;
  final String? description;
  final String? avatar;
  final int maxMembers;
  final GroupSettings? settings;

  const CreateGroupEvent({
    required this.name,
    this.description,
    this.avatar,
    this.maxMembers = 256,
    this.settings,
  });

  @override
  List<Object?> get props => [name, description, avatar, maxMembers, settings];
}

class LoadGroupDetails extends GroupEvent {
  final String groupId;

  const LoadGroupDetails(this.groupId);

  @override
  List<Object?> get props => [groupId];
}

class UpdateGroupEvent extends GroupEvent {
  final String groupId;
  final String? name;
  final String? description;
  final String? avatar;
  final int? maxMembers;

  const UpdateGroupEvent({
    required this.groupId,
    this.name,
    this.description,
    this.avatar,
    this.maxMembers,
  });

  @override
  List<Object?> get props => [groupId, name, description, avatar, maxMembers];
}

class DeleteGroupEvent extends GroupEvent {
  final String groupId;

  const DeleteGroupEvent(this.groupId);

  @override
  List<Object?> get props => [groupId];
}

class AddMemberEvent extends GroupEvent {
  final String groupId;
  final String userId;
  final MemberRole role;

  const AddMemberEvent({
    required this.groupId,
    required this.userId,
    this.role = MemberRole.member,
  });

  @override
  List<Object?> get props => [groupId, userId, role];
}

class RemoveMemberEvent extends GroupEvent {
  final String groupId;
  final String userId;

  const RemoveMemberEvent({
    required this.groupId,
    required this.userId,
  });

  @override
  List<Object?> get props => [groupId, userId];
}

class LoadGroupMembers extends GroupEvent {
  final String groupId;

  const LoadGroupMembers(this.groupId);

  @override
  List<Object?> get props => [groupId];
}

class UpdateMemberRoleEvent extends GroupEvent {
  final String groupId;
  final String userId;
  final MemberRole role;

  const UpdateMemberRoleEvent({
    required this.groupId,
    required this.userId,
    required this.role,
  });

  @override
  List<Object?> get props => [groupId, userId, role];
}

class UpdateGroupSettingsEvent extends GroupEvent {
  final String groupId;
  final GroupSettings settings;

  const UpdateGroupSettingsEvent({
    required this.groupId,
    required this.settings,
  });

  @override
  List<Object?> get props => [groupId, settings];
}

class LeaveGroupEvent extends GroupEvent {
  final String groupId;

  const LeaveGroupEvent(this.groupId);

  @override
  List<Object?> get props => [groupId];
}

// WebSocket real-time events
class GroupUpdatedFromWebSocket extends GroupEvent {
  final String groupId;

  const GroupUpdatedFromWebSocket(this.groupId);

  @override
  List<Object?> get props => [groupId];
}

class GroupMemberJoinedFromWebSocket extends GroupEvent {
  final String groupId;
  final String userId;
  final String? username;

  const GroupMemberJoinedFromWebSocket({
    required this.groupId,
    required this.userId,
    this.username,
  });

  @override
  List<Object?> get props => [groupId, userId, username];
}

class GroupMemberLeftFromWebSocket extends GroupEvent {
  final String groupId;
  final String userId;

  const GroupMemberLeftFromWebSocket({
    required this.groupId,
    required this.userId,
  });

  @override
  List<Object?> get props => [groupId, userId];
}
