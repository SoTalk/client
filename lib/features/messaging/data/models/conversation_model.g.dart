// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParticipantDTO _$ParticipantDTOFromJson(Map<String, dynamic> json) =>
    ParticipantDTO(
      id: json['id'] as String,
      username: json['username'] as String,
      avatar: json['avatar'] as String?,
      isOnline: json['is_online'] as bool? ?? false,
      lastSeen: json['last_seen'] == null
          ? null
          : DateTime.parse(json['last_seen'] as String),
      status: json['status'] as String?,
      canSeeAvatar: json['can_see_avatar'] as bool?,
      canSeeLastSeen: json['can_see_last_seen'] as bool?,
      canSeeStatus: json['can_see_status'] as bool?,
    );

Map<String, dynamic> _$ParticipantDTOToJson(ParticipantDTO instance) =>
    <String, dynamic>{
      'id': instance.id,
      'username': instance.username,
      'avatar': instance.avatar,
      'is_online': instance.isOnline,
      'last_seen': instance.lastSeen?.toIso8601String(),
      'status': instance.status,
      'can_see_avatar': instance.canSeeAvatar,
      'can_see_last_seen': instance.canSeeLastSeen,
      'can_see_status': instance.canSeeStatus,
    };

ConversationModel _$ConversationModelFromJson(Map<String, dynamic> json) =>
    ConversationModel(
      id: json['id'] as String,
      type: json['type'] as String,
      participants:
          (json['participants'] as List<dynamic>?)
              ?.map((e) => ParticipantDTO.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      lastMessage: json['last_message'] == null
          ? null
          : MessageModel.fromJson(json['last_message'] as Map<String, dynamic>),
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      groupName: json['group_name'] as String?,
      groupAvatar: json['group_avatar'] as String?,
      groupId: json['group_id'] as String?,
      isFavorite: json['is_favorite'] as bool? ?? false,
      isArchived: json['is_archived'] as bool? ?? false,
    );

Map<String, dynamic> _$ConversationModelToJson(ConversationModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'participants': instance.participants,
      'last_message': instance.lastMessage,
      'unread_count': instance.unreadCount,
      'created_at': instance.createdAt.toIso8601String(),
      'group_name': instance.groupName,
      'group_avatar': instance.groupAvatar,
      'group_id': instance.groupId,
      'is_favorite': instance.isFavorite,
      'is_archived': instance.isArchived,
      'updated_at': instance.updatedAt.toIso8601String(),
    };
