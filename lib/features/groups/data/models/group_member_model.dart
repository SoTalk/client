import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/group_member.dart';

part 'group_member_model.g.dart';

/// Group member data model for API responses
@JsonSerializable()
class GroupMemberModel {
  @JsonKey(name: 'group_id')
  final String groupId;
  @JsonKey(name: 'user_id')
  final String userId;
  final String username;
  @JsonKey(name: 'display_name')
  final String? displayName;
  final String? avatar;
  final MemberRole role;
  final Map<String, dynamic>? permissions;
  @JsonKey(name: 'joined_at')
  final DateTime joinedAt;

  GroupMemberModel({
    required this.groupId,
    required this.userId,
    required this.username,
    this.displayName,
    this.avatar,
    required this.role,
    this.permissions,
    required this.joinedAt,
  });

  factory GroupMemberModel.fromJson(Map<String, dynamic> json) =>
      _$GroupMemberModelFromJson(json);

  Map<String, dynamic> toJson() => _$GroupMemberModelToJson(this);

  GroupMember toEntity() {
    return GroupMember(
      groupId: groupId,
      userId: userId,
      username: username,
      displayName: displayName,
      avatar: avatar,
      role: role,
      permissions: permissions,
      joinedAt: joinedAt,
    );
  }

  factory GroupMemberModel.fromEntity(GroupMember member) {
    return GroupMemberModel(
      groupId: member.groupId,
      userId: member.userId,
      username: member.username,
      displayName: member.displayName,
      avatar: member.avatar,
      role: member.role,
      permissions: member.permissions,
      joinedAt: member.joinedAt,
    );
  }
}
