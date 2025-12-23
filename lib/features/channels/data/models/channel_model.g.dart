// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChannelModel _$ChannelModelFromJson(Map<String, dynamic> json) => ChannelModel(
  id: json['id'] as String,
  conversationId: json['conversation_id'] as String,
  name: json['name'] as String,
  username: json['username'] as String,
  description: json['description'] as String?,
  avatar: json['avatar'] as String?,
  ownerId: json['owner_id'] as String,
  isPublic: json['is_public'] as bool? ?? true,
  subscriberCount: (json['subscriber_count'] as num?)?.toInt() ?? 0,
  settings: json['settings'] as Map<String, dynamic>?,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$ChannelModelToJson(ChannelModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'conversation_id': instance.conversationId,
      'name': instance.name,
      'username': instance.username,
      'description': instance.description,
      'avatar': instance.avatar,
      'owner_id': instance.ownerId,
      'is_public': instance.isPublic,
      'subscriber_count': instance.subscriberCount,
      'settings': instance.settings,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
