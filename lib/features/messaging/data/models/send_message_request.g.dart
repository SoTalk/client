// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_message_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendMessageRequest _$SendMessageRequestFromJson(Map<String, dynamic> json) =>
    SendMessageRequest(
      recipientId: json['recipient_id'] as String,
      content: SendMessageRequest._contentFromJson(json['content']),
      contentType: json['content_type'] as String,
      signature: json['signature'] as String?,
      replyToId: json['reply_to_id'] as String?,
    );

Map<String, dynamic> _$SendMessageRequestToJson(SendMessageRequest instance) =>
    <String, dynamic>{
      'recipient_id': instance.recipientId,
      'content': SendMessageRequest._contentToJson(instance.content),
      'content_type': instance.contentType,
      'signature': instance.signature,
      'reply_to_id': instance.replyToId,
    };
