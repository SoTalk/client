// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GroupModel _$GroupModelFromJson(Map<String, dynamic> json) => GroupModel(
  id: json['id'] as String,
  conversationId: json['conversation_id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  avatar: json['avatar'] as String?,
  creatorId: json['creator_id'] as String,
  maxMembers: (json['max_members'] as num?)?.toInt() ?? 256,
  memberCount: (json['member_count'] as num?)?.toInt() ?? 0,
  settings: json['settings'] as Map<String, dynamic>?,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$GroupModelToJson(GroupModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'conversation_id': instance.conversationId,
      'name': instance.name,
      'description': instance.description,
      'avatar': instance.avatar,
      'creator_id': instance.creatorId,
      'max_members': instance.maxMembers,
      'member_count': instance.memberCount,
      'settings': instance.settings,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
