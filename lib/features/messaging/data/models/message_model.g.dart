// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageModel _$MessageModelFromJson(Map<String, dynamic> json) => MessageModel(
  id: json['id'] as String,
  conversationId: json['conversation_id'] as String,
  senderId: json['sender_id'] as String,
  content: MessageModel._contentFromJson(json['content']),
  contentType: json['content_type'] as String,
  signature: json['signature'] as String?,
  replyToId: json['reply_to_id'] as String?,
  status: json['status'] as String,
  createdAt: MessageModel._dateTimeFromJson(json['created_at']),
  updatedAt: MessageModel._dateTimeFromJson(json['updated_at']),
  reactions: MessageModel._reactionsFromJson(json['reactions']),
  isPinned: json['is_pinned'] as bool? ?? false,
  pinnedBy: (json['pinned_by'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$MessageModelToJson(MessageModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'conversation_id': instance.conversationId,
      'sender_id': instance.senderId,
      'content': instance.content,
      'content_type': instance.contentType,
      'signature': instance.signature,
      'reply_to_id': instance.replyToId,
      'status': instance.status,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'reactions': instance.reactions,
      'is_pinned': instance.isPinned,
      'pinned_by': instance.pinnedBy,
    };
