// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_member_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GroupMemberModel _$GroupMemberModelFromJson(Map<String, dynamic> json) =>
    GroupMemberModel(
      groupId: json['group_id'] as String,
      userId: json['user_id'] as String,
      username: json['username'] as String,
      displayName: json['display_name'] as String?,
      avatar: json['avatar'] as String?,
      role: $enumDecode(_$MemberRoleEnumMap, json['role']),
      permissions: json['permissions'] as Map<String, dynamic>?,
      joinedAt: DateTime.parse(json['joined_at'] as String),
    );

Map<String, dynamic> _$GroupMemberModelToJson(GroupMemberModel instance) =>
    <String, dynamic>{
      'group_id': instance.groupId,
      'user_id': instance.userId,
      'username': instance.username,
      'display_name': instance.displayName,
      'avatar': instance.avatar,
      'role': _$MemberRoleEnumMap[instance.role]!,
      'permissions': instance.permissions,
      'joined_at': instance.joinedAt.toIso8601String(),
    };

const _$MemberRoleEnumMap = {
  MemberRole.admin: 'admin',
  MemberRole.moderator: 'moderator',
  MemberRole.member: 'member',
};
