import 'dart:convert';

/// WebSocket event types (matching backend)
class WebSocketEventType {
  // Message events
  static const String messageNew = 'message.new';
  static const String messageDelivered = 'message.delivered';
  static const String messageRead = 'message.read';
  static const String messageDeleted = 'message.deleted';
  static const String messageUpdated = 'message.updated';

  // Reaction events
  static const String reactionAdded = 'reaction.added';
  static const String reactionRemoved = 'reaction.removed';

  // Pin events
  static const String messagePinned = 'message.pinned';
  static const String messageUnpinned = 'message.unpinned';

  // Typing events
  static const String typingStart = 'typing.start';
  static const String typingStop = 'typing.stop';

  // Presence events
  static const String userOnline = 'user.online';
  static const String userOffline = 'user.offline';

  // Conversation events
  static const String conversationUpdated = 'conversation.updated';

  // Group events
  static const String groupCreated = 'group.created';
  static const String groupUpdated = 'group.updated';
  static const String groupDeleted = 'group.deleted';
  static const String groupSettingsUpdated = 'group.settings_updated';
  static const String groupMemberJoined = 'group.member_joined';
  static const String groupMemberLeft = 'group.member_left';
  static const String groupMemberRemoved = 'group.member_removed';
  static const String groupMemberRoleChanged = 'group.member_role_changed';

  // Payment events
  static const String paymentRequest = 'payment.request';
  static const String paymentAccepted = 'payment.accepted';
  static const String paymentRejected = 'payment.rejected';
  static const String paymentCanceled = 'payment.canceled';
  static const String paymentConfirmed = 'payment.confirmed';

  // System events
  static const String error = 'error';
  static const String ping = 'ping';
  static const String pong = 'pong';
  static const String ack = 'ack'; // Acknowledgment for client messages
}

/// WebSocket event wrapper
class WebSocketEvent {
  final String type;
  final Map<String, dynamic> payload;
  final DateTime timestamp;

  WebSocketEvent({
    required this.type,
    required this.payload,
    required this.timestamp,
  });

  factory WebSocketEvent.fromJson(Map<String, dynamic> json) {
    return WebSocketEvent(
      type: json['type'] as String,
      payload: json['payload'] as Map<String, dynamic>,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'payload': payload,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

/// Client message types (sent from client to server)
class ClientMessageType {
  static const String typing = 'typing';
  static const String stopTyping = 'stop_typing';
  static const String messageDelivered = 'message_delivered';
  static const String messageRead = 'message_read';
  static const String ping = 'ping';
}

/// Client message wrapper
class ClientMessage {
  final String type;
  final Map<String, dynamic> payload;
  final String? messageId; // Unique ID for tracking acknowledgments

  ClientMessage({
    required this.type,
    required this.payload,
    this.messageId,
  });

  String toJson() {
    final data = <String, dynamic>{
      'type': type,
      'payload': payload,
    };

    // Include message_id if provided (for tracking acknowledgments)
    final id = messageId;
    if (id != null) {
      data['message_id'] = id;
    }

    return jsonEncode(data);
  }
}

/// Payload models for specific event types

class MessagePayload {
  final String id;
  final String conversationId;
  final String senderId;
  final String content;
  final String contentType;
  final String status;
  final DateTime createdAt;
  final Map<String, List<String>>? reactions;
  final bool isPinned;
  final String? replyToId;

  MessagePayload({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    required this.contentType,
    required this.status,
    required this.createdAt,
    this.reactions,
    required this.isPinned,
    this.replyToId,
  });

  factory MessagePayload.fromJson(Map<String, dynamic> json) {
    return MessagePayload(
      id: json['id'] as String,
      conversationId: json['conversation_id'] as String,
      senderId: json['sender_id'] as String,
      content: json['content'] as String,
      contentType: json['content_type'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      reactions: json['reactions'] != null
          ? (json['reactions'] as Map<String, dynamic>).map(
              (key, value) => MapEntry(
                key,
                (value as List).cast<String>(),
              ),
            )
          : null,
      isPinned: json['is_pinned'] as bool? ?? false,
      replyToId: json['reply_to_id'] as String?,
    );
  }
}

class MessageStatusPayload {
  final String messageId;
  final String conversationId;
  final String userId;
  final String status; // "delivered" or "read"
  final DateTime timestamp;

  MessageStatusPayload({
    required this.messageId,
    required this.conversationId,
    required this.userId,
    required this.status,
    required this.timestamp,
  });

  factory MessageStatusPayload.fromJson(Map<String, dynamic> json) {
    return MessageStatusPayload(
      messageId: json['message_id'] as String,
      conversationId: json['conversation_id'] as String,
      userId: json['user_id'] as String,
      status: json['status'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}

class ReactionPayload {
  final String messageId;
  final String conversationId;
  final String userId;
  final String emoji;

  ReactionPayload({
    required this.messageId,
    required this.conversationId,
    required this.userId,
    required this.emoji,
  });

  factory ReactionPayload.fromJson(Map<String, dynamic> json) {
    return ReactionPayload(
      messageId: json['message_id'] as String,
      conversationId: json['conversation_id'] as String,
      userId: json['user_id'] as String,
      emoji: json['emoji'] as String,
    );
  }
}

class PinPayload {
  final String messageId;
  final String conversationId;
  final String userId;
  final bool isPinned;

  PinPayload({
    required this.messageId,
    required this.conversationId,
    required this.userId,
    required this.isPinned,
  });

  factory PinPayload.fromJson(Map<String, dynamic> json) {
    return PinPayload(
      messageId: json['message_id'] as String,
      conversationId: json['conversation_id'] as String,
      userId: json['user_id'] as String,
      isPinned: json['is_pinned'] as bool,
    );
  }
}

class TypingPayload {
  final String conversationId;
  final String userId;
  final String? username;
  final bool isTyping;

  TypingPayload({
    required this.conversationId,
    required this.userId,
    this.username,
    required this.isTyping,
  });

  factory TypingPayload.fromJson(Map<String, dynamic> json) {
    return TypingPayload(
      conversationId: json['conversation_id'] as String,
      userId: json['user_id'] as String,
      username: json['username'] as String?,
      isTyping: json['is_typing'] as bool,
    );
  }
}

class PaymentPayload {
  final String id;
  final String conversationId;
  final String fromUserId;
  final String toUserId;
  final int amount;
  final double amountSol;
  final String status;
  final String? message;
  final String? transactionSig;
  final DateTime createdAt;
  final DateTime updatedAt;

  PaymentPayload({
    required this.id,
    required this.conversationId,
    required this.fromUserId,
    required this.toUserId,
    required this.amount,
    required this.amountSol,
    required this.status,
    this.message,
    this.transactionSig,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PaymentPayload.fromJson(Map<String, dynamic> json) {
    return PaymentPayload(
      id: json['id'] as String,
      conversationId: json['conversation_id'] as String,
      fromUserId: json['from_user_id'] as String,
      toUserId: json['to_user_id'] as String,
      amount: json['amount'] as int,
      amountSol: (json['amount_sol'] as num).toDouble(),
      status: json['status'] as String,
      message: json['message'] as String?,
      transactionSig: json['transaction_sig'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}

/// Acknowledgment payload for tracking message delivery
class AckPayload {
  final String messageId;
  final bool success;
  final String? error;

  AckPayload({
    required this.messageId,
    required this.success,
    this.error,
  });

  factory AckPayload.fromJson(Map<String, dynamic> json) {
    return AckPayload(
      messageId: json['message_id'] as String,
      success: json['success'] as bool? ?? true,
      error: json['error'] as String?,
    );
  }
}

/// Presence payload for user online/offline events
class PresencePayload {
  final String userId;
  final String status; // "online", "offline", "away"
  final DateTime timestamp;

  PresencePayload({
    required this.userId,
    required this.status,
    required this.timestamp,
  });

  factory PresencePayload.fromJson(Map<String, dynamic> json) {
    return PresencePayload(
      userId: json['user_id'] as String,
      status: json['status'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}

/// Group payload for group events
class GroupPayload {
  final String id;
  final String conversationId;
  final String name;
  final String description;
  final String? avatar;
  final String creatorId;
  final int memberCount;
  final Map<String, dynamic>? settings;
  final DateTime createdAt;
  final DateTime updatedAt;

  GroupPayload({
    required this.id,
    required this.conversationId,
    required this.name,
    required this.description,
    this.avatar,
    required this.creatorId,
    required this.memberCount,
    this.settings,
    required this.createdAt,
    required this.updatedAt,
  });

  factory GroupPayload.fromJson(Map<String, dynamic> json) {
    return GroupPayload(
      id: json['id'] as String,
      conversationId: json['conversation_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      avatar: json['avatar'] as String?,
      creatorId: json['creator_id'] as String,
      memberCount: json['member_count'] as int,
      settings: json['settings'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}

/// Group member payload for member events
class GroupMemberPayload {
  final String groupId;
  final String conversationId;
  final String userId;
  final String? username;
  final String? role;
  final String? previousRole;
  final Map<String, dynamic>? permissions;
  final String? actionBy;
  final DateTime? joinedAt;

  GroupMemberPayload({
    required this.groupId,
    required this.conversationId,
    required this.userId,
    this.username,
    this.role,
    this.previousRole,
    this.permissions,
    this.actionBy,
    this.joinedAt,
  });

  factory GroupMemberPayload.fromJson(Map<String, dynamic> json) {
    return GroupMemberPayload(
      groupId: json['group_id'] as String,
      conversationId: json['conversation_id'] as String,
      userId: json['user_id'] as String,
      username: json['username'] as String?,
      role: json['role'] as String?,
      previousRole: json['previous_role'] as String?,
      permissions: json['permissions'] as Map<String, dynamic>?,
      actionBy: json['action_by'] as String?,
      joinedAt: json['joined_at'] != null
          ? DateTime.parse(json['joined_at'] as String)
          : null,
    );
  }
}

/// Group settings payload for settings update events
class GroupSettingsPayload {
  final String groupId;
  final String conversationId;
  final Map<String, dynamic> settings;
  final String updatedBy;

  GroupSettingsPayload({
    required this.groupId,
    required this.conversationId,
    required this.settings,
    required this.updatedBy,
  });

  factory GroupSettingsPayload.fromJson(Map<String, dynamic> json) {
    return GroupSettingsPayload(
      groupId: json['group_id'] as String,
      conversationId: json['conversation_id'] as String,
      settings: json['settings'] as Map<String, dynamic>,
      updatedBy: json['updated_by'] as String,
    );
  }
}
