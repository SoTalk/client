import 'package:equatable/equatable.dart';

/// Message domain entity
/// Represents a single message in a conversation (PLAINTEXT - no encryption)
class Message extends Equatable {
  final String id;
  final String conversationId;
  final String senderId;
  final String content; // Plain text content
  final MessageType contentType;
  final String? signature; // Solana signature for verification
  final String? replyToId;
  final MessageStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, List<String>>? reactions; // emoji -> list of user IDs
  final bool isPinned; // Deprecated: use pinnedBy instead
  final List<String>? pinnedBy; // List of user IDs who pinned this message

  const Message({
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

  @override
  List<Object?> get props => [
        id,
        conversationId,
        senderId,
        content,
        contentType,
        signature,
        replyToId,
        status,
        createdAt,
        updatedAt,
        reactions,
        isPinned,
        pinnedBy,
      ];

  Message copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? content,
    MessageType? contentType,
    String? signature,
    String? replyToId,
    MessageStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, List<String>>? reactions,
    bool? isPinned,
    List<String>? pinnedBy,
    bool clearReactions = false, // Flag to explicitly set reactions to null
    bool clearPinnedBy = false, // Flag to explicitly set pinnedBy to null
  }) {
    return Message(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      contentType: contentType ?? this.contentType,
      signature: signature ?? this.signature,
      replyToId: replyToId ?? this.replyToId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      reactions: clearReactions ? null : (reactions ?? this.reactions),
      isPinned: isPinned ?? this.isPinned,
      pinnedBy: clearPinnedBy ? null : (pinnedBy ?? this.pinnedBy),
    );
  }
}

/// Message content type
enum MessageType {
  text,
  image,
  video,
  audio,
  file,
  voice;

  String get value {
    switch (this) {
      case MessageType.text:
        return 'text';
      case MessageType.image:
        return 'image';
      case MessageType.video:
        return 'video';
      case MessageType.audio:
        return 'audio';
      case MessageType.file:
        return 'file';
      case MessageType.voice:
        return 'voice';
    }
  }

  static MessageType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'text':
        return MessageType.text;
      case 'image':
        return MessageType.image;
      case 'video':
        return MessageType.video;
      case 'audio':
        return MessageType.audio;
      case 'file':
        return MessageType.file;
      case 'voice':
        return MessageType.voice;
      default:
        return MessageType.text;
    }
  }
}

/// Message delivery/read status
enum MessageStatus {
  sending,
  sent,
  delivered,
  read,
  failed;

  String get value {
    switch (this) {
      case MessageStatus.sending:
        return 'sending';
      case MessageStatus.sent:
        return 'sent';
      case MessageStatus.delivered:
        return 'delivered';
      case MessageStatus.read:
        return 'read';
      case MessageStatus.failed:
        return 'failed';
    }
  }

  static MessageStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'sending':
        return MessageStatus.sending;
      case 'sent':
        return MessageStatus.sent;
      case 'delivered':
        return MessageStatus.delivered;
      case 'read':
        return MessageStatus.read;
      case 'failed':
        return MessageStatus.failed;
      default:
        return MessageStatus.sent;
    }
  }
}
