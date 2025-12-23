import 'package:equatable/equatable.dart';

import 'message.dart';

/// Participant entity - minimal user info for conversations
class Participant extends Equatable {
  final String id;
  final String username;
  final String? avatar;
  final bool isOnline; // Real-time online status from WebSocket Hub
  final DateTime? lastSeen; // Last time user was online
  final String? status; // User status text ("online", "offline", "away")
  final bool canSeeAvatar; // Privacy: can current user see their avatar?
  final bool canSeeLastSeen; // Privacy: can current user see their last seen?
  final bool canSeeStatus; // Privacy: can current user see their status?

  const Participant({
    required this.id,
    required this.username,
    this.avatar,
    this.isOnline = false,
    this.lastSeen,
    this.status,
    this.canSeeAvatar = true, // Default to visible for backwards compatibility
    this.canSeeLastSeen = true,
    this.canSeeStatus = true,
  });

  @override
  List<Object?> get props => [
    id,
    username,
    avatar,
    isOnline,
    lastSeen,
    status,
    canSeeAvatar,
    canSeeLastSeen,
    canSeeStatus,
  ];
}

/// Conversation domain entity
/// Represents a chat conversation (direct, group, or channel)
class Conversation extends Equatable {
  final String id;
  final ConversationType type;
  final List<String> participantIds;
  final List<Participant> participants; // Full participant info
  final Message? lastMessage; // Optional: for display purposes
  final DateTime? lastMessageAt; // Computed from last message
  final int unreadCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Group/Channel specific fields
  final String? groupName; // Name of the group (null for direct)
  final String? groupAvatar; // Avatar of the group (null for direct)
  final String? groupId; // ID of the group (null for direct)

  // Status fields
  final bool isFavorite; // Is conversation marked as favorite
  final bool isArchived; // Is conversation archived

  const Conversation({
    required this.id,
    required this.type,
    required this.participantIds,
    this.participants = const [],
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
    required this.createdAt,
    required this.updatedAt,
    this.groupName,
    this.groupAvatar,
    this.groupId,
    this.isFavorite = false,
    this.isArchived = false,
  });

  @override
  List<Object?> get props => [
        id,
        type,
        participantIds,
        participants,
        lastMessage,
        lastMessageAt,
        unreadCount,
        createdAt,
        updatedAt,
        groupName,
        groupAvatar,
        groupId,
        isFavorite,
        isArchived,
      ];

  Conversation copyWith({
    String? id,
    ConversationType? type,
    List<String>? participantIds,
    List<Participant>? participants,
    Message? lastMessage,
    DateTime? lastMessageAt,
    int? unreadCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? groupName,
    String? groupAvatar,
    String? groupId,
    bool? isFavorite,
    bool? isArchived,
  }) {
    return Conversation(
      id: id ?? this.id,
      type: type ?? this.type,
      participantIds: participantIds ?? this.participantIds,
      participants: participants ?? this.participants,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      groupName: groupName ?? this.groupName,
      groupAvatar: groupAvatar ?? this.groupAvatar,
      groupId: groupId ?? this.groupId,
      isFavorite: isFavorite ?? this.isFavorite,
      isArchived: isArchived ?? this.isArchived,
    );
  }
}

/// Conversation type
enum ConversationType {
  direct,
  group,
  channel;

  String get value {
    switch (this) {
      case ConversationType.direct:
        return 'direct';
      case ConversationType.group:
        return 'group';
      case ConversationType.channel:
        return 'channel';
    }
  }

  static ConversationType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'direct':
        return ConversationType.direct;
      case 'group':
        return ConversationType.group;
      case 'channel':
        return ConversationType.channel;
      default:
        return ConversationType.direct;
    }
  }
}
