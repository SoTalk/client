import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/conversation.dart';
import 'message_model.dart';

part 'conversation_model.g.dart';

/// Simple user DTO for participants
@JsonSerializable()
class ParticipantDTO {
  final String id;
  final String username;
  final String? avatar;
  @JsonKey(name: 'is_online')
  final bool isOnline;
  @JsonKey(name: 'last_seen')
  final DateTime? lastSeen;
  final String? status; // "online", "offline", "away"
  @JsonKey(name: 'can_see_avatar')
  final bool? canSeeAvatar; // Privacy: can current user see their avatar?
  @JsonKey(name: 'can_see_last_seen')
  final bool? canSeeLastSeen; // Privacy: can current user see their last seen?
  @JsonKey(name: 'can_see_status')
  final bool? canSeeStatus; // Privacy: can current user see their status?

  ParticipantDTO({
    required this.id,
    required this.username,
    this.avatar,
    this.isOnline = false,
    this.lastSeen,
    this.status,
    this.canSeeAvatar,
    this.canSeeLastSeen,
    this.canSeeStatus,
  });

  factory ParticipantDTO.fromJson(Map<String, dynamic> json) =>
      _$ParticipantDTOFromJson(json);

  Map<String, dynamic> toJson() => _$ParticipantDTOToJson(this);
}

/// Conversation data model for API responses
@JsonSerializable()
class ConversationModel {
  final String id;
  final String type;
  @JsonKey(name: 'participants')
  final List<ParticipantDTO> participants;
  @JsonKey(name: 'last_message')
  final MessageModel? lastMessage;
  @JsonKey(name: 'unread_count')
  final int unreadCount;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  // Group/Channel specific fields
  @JsonKey(name: 'group_name')
  final String? groupName;
  @JsonKey(name: 'group_avatar')
  final String? groupAvatar;
  @JsonKey(name: 'group_id')
  final String? groupId;

  // Status fields
  @JsonKey(name: 'is_favorite')
  final bool isFavorite;
  @JsonKey(name: 'is_archived')
  final bool isArchived;

  // Computed property for participant IDs
  List<String> get participantIds => participants.map((p) => p.id).toList();

  // Computed property for last message timestamp
  DateTime? get lastMessageAt => lastMessage?.createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  ConversationModel({
    required this.id,
    required this.type,
    this.participants = const [],
    this.lastMessage,
    this.unreadCount = 0,
    required this.createdAt,
    required this.updatedAt,
    this.groupName,
    this.groupAvatar,
    this.groupId,
    this.isFavorite = false,
    this.isArchived = false,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) =>
      _$ConversationModelFromJson(json);

  Map<String, dynamic> toJson() => _$ConversationModelToJson(this);

  /// Convert model to domain entity
  Conversation toEntity() {
    return Conversation(
      id: id,
      type: ConversationType.fromString(type),
      participantIds: participantIds,
      participants: participants
          .map((p) => Participant(
                id: p.id,
                username: p.username,
                avatar: p.avatar,
                isOnline: p.isOnline,
                lastSeen: p.lastSeen,
                status: p.status,
                canSeeAvatar: p.canSeeAvatar ?? true,
                canSeeLastSeen: p.canSeeLastSeen ?? true,
                canSeeStatus: p.canSeeStatus ?? true,
              ))
          .toList(),
      lastMessage: lastMessage?.toEntity(),
      lastMessageAt: lastMessageAt, // Use computed property
      unreadCount: unreadCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
      groupName: groupName,
      groupAvatar: groupAvatar,
      groupId: groupId,
      isFavorite: isFavorite,
      isArchived: isArchived,
    );
  }

  /// Create model from domain entity
  factory ConversationModel.fromEntity(Conversation conversation) {
    return ConversationModel(
      id: conversation.id,
      type: conversation.type.value,
      participants: conversation.participants
          .map((p) => ParticipantDTO(
                id: p.id,
                username: p.username,
                avatar: p.avatar,
                isOnline: p.isOnline,
                lastSeen: p.lastSeen,
                status: p.status,
                canSeeAvatar: p.canSeeAvatar,
                canSeeLastSeen: p.canSeeLastSeen,
                canSeeStatus: p.canSeeStatus,
              ))
          .toList(),
      lastMessage: conversation.lastMessage != null
          ? MessageModel.fromEntity(conversation.lastMessage!)
          : null,
      unreadCount: conversation.unreadCount,
      createdAt: conversation.createdAt,
      updatedAt: conversation.updatedAt,
      groupName: conversation.groupName,
      groupAvatar: conversation.groupAvatar,
      groupId: conversation.groupId,
      isFavorite: conversation.isFavorite,
      isArchived: conversation.isArchived,
    );
  }
}
