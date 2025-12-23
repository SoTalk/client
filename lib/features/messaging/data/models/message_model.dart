import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/message.dart';

part 'message_model.g.dart';

/// Message data model for API responses
@JsonSerializable()
class MessageModel {
  final String id;
  @JsonKey(name: 'conversation_id')
  final String conversationId;
  @JsonKey(name: 'sender_id')
  final String senderId;
  @JsonKey(fromJson: _contentFromJson)
  final String content;
  @JsonKey(name: 'content_type')
  final String contentType;
  final String? signature;
  @JsonKey(name: 'reply_to_id')
  final String? replyToId;
  final String status;
  @JsonKey(name: 'created_at', fromJson: _dateTimeFromJson)
  final DateTime createdAt;
  @JsonKey(name: 'updated_at', fromJson: _dateTimeFromJson)
  final DateTime updatedAt;
  @JsonKey(fromJson: _reactionsFromJson)
  final Map<String, List<String>>? reactions;
  @JsonKey(name: 'is_pinned')
  final bool isPinned;
  @JsonKey(name: 'pinned_by')
  final List<String>? pinnedBy;

  MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    required this.contentType,
    this.signature,
    this.replyToId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.reactions,
    this.isPinned = false,
    this.pinnedBy,
  });

  /// Content is now plain text - no decoding needed
  static String _contentFromJson(dynamic content) {
    if (content is String) return content;
    return '';
  }

  /// Handle nullable datetime parsing
  static DateTime _dateTimeFromJson(dynamic dateTime) {
    if (dateTime == null) return DateTime.now();
    if (dateTime is String) return DateTime.parse(dateTime);
    return DateTime.now();
  }

  /// Parse reactions map from JSON
  static Map<String, List<String>>? _reactionsFromJson(dynamic reactions) {
    if (reactions == null) return null;
    if (reactions is! Map) return null;

    final Map<String, List<String>> result = {};
    reactions.forEach((key, value) {
      if (key is String && value is List) {
        result[key] = value.map((e) => e.toString()).toList();
      }
    });

    return result.isEmpty ? null : result;
  }

  factory MessageModel.fromJson(Map<String, dynamic> json) =>
      _$MessageModelFromJson(json);

  Map<String, dynamic> toJson() => _$MessageModelToJson(this);

  /// Convert model to domain entity
  Message toEntity() {
    return Message(
      id: id,
      conversationId: conversationId,
      senderId: senderId,
      content: content,
      contentType: MessageType.fromString(contentType),
      signature: signature,
      replyToId: replyToId,
      status: MessageStatus.fromString(status),
      createdAt: createdAt,
      updatedAt: updatedAt,
      reactions: reactions,
      isPinned: isPinned,
      pinnedBy: pinnedBy,
    );
  }

  /// Create model from domain entity (for caching)
  factory MessageModel.fromEntity(Message message) {
    return MessageModel(
      id: message.id,
      conversationId: message.conversationId,
      senderId: message.senderId,
      content: message.content,
      contentType: message.contentType.value,
      signature: message.signature,
      replyToId: message.replyToId,
      status: message.status.value,
      createdAt: message.createdAt,
      updatedAt: message.updatedAt,
      reactions: message.reactions,
      isPinned: message.isPinned,
      pinnedBy: message.pinnedBy,
    );
  }
}
