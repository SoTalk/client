import 'package:equatable/equatable.dart';

import '../../domain/entities/message.dart';

/// Messaging events
abstract class MessagingEvent extends Equatable {
  const MessagingEvent();

  @override
  List<Object?> get props => [];
}

/// Load messages for a conversation
class LoadMessagesEvent extends MessagingEvent {
  final String conversationId;
  final bool loadMore;
  final String? currentUserId;

  const LoadMessagesEvent({
    required this.conversationId,
    this.loadMore = false,
    this.currentUserId,
  });

  @override
  List<Object?> get props => [conversationId, loadMore, currentUserId];
}

/// Send a new message
class SendMessageEvent extends MessagingEvent {
  final String conversationId;
  final String recipientId;
  final String senderId;
  final String content;
  final MessageType contentType;
  final String? replyToId;

  const SendMessageEvent({
    required this.conversationId,
    required this.recipientId,
    required this.senderId,
    required this.content,
    this.contentType = MessageType.text,
    this.replyToId,
  });

  @override
  List<Object?> get props => [conversationId, recipientId, senderId, content, contentType, replyToId];
}

/// Message received via WebSocket
class MessageReceivedEvent extends MessagingEvent {
  final Message message;

  const MessageReceivedEvent(this.message);

  @override
  List<Object?> get props => [message];
}

/// Mark messages as read
class MarkAsReadEvent extends MessagingEvent {
  final String conversationId;
  final List<String> messageIds;

  const MarkAsReadEvent({
    required this.conversationId,
    required this.messageIds,
  });

  @override
  List<Object?> get props => [conversationId, messageIds];
}

/// Delete a message
class DeleteMessageEvent extends MessagingEvent {
  final String messageId;

  const DeleteMessageEvent(this.messageId);

  @override
  List<Object?> get props => [messageId];
}

/// User is typing
class UserTypingEvent extends MessagingEvent {
  final String conversationId;
  final bool isTyping;

  const UserTypingEvent({
    required this.conversationId,
    required this.isTyping,
  });

  @override
  List<Object?> get props => [conversationId, isTyping];
}

/// Search messages
class SearchMessagesEvent extends MessagingEvent {
  final String conversationId;
  final String query;

  const SearchMessagesEvent({
    required this.conversationId,
    required this.query,
  });

  @override
  List<Object?> get props => [conversationId, query];
}

/// Reaction added via WebSocket
class ReactionAddedEvent extends MessagingEvent {
  final String messageId;
  final String emoji;
  final String userId;

  const ReactionAddedEvent({
    required this.messageId,
    required this.emoji,
    required this.userId,
  });

  @override
  List<Object?> get props => [messageId, emoji, userId];
}

/// Reaction removed via WebSocket
class ReactionRemovedEvent extends MessagingEvent {
  final String messageId;
  final String emoji;
  final String userId;

  const ReactionRemovedEvent({
    required this.messageId,
    required this.emoji,
    required this.userId,
  });

  @override
  List<Object?> get props => [messageId, emoji, userId];
}

/// Message pinned via WebSocket
class MessagePinnedEvent extends MessagingEvent {
  final String messageId;
  final String userId; // User who pinned the message

  const MessagePinnedEvent({required this.messageId, required this.userId});

  @override
  List<Object?> get props => [messageId, userId];
}

/// Message unpinned via WebSocket
class MessageUnpinnedEvent extends MessagingEvent {
  final String messageId;
  final String userId; // User who unpinned the message

  const MessageUnpinnedEvent({required this.messageId, required this.userId});

  @override
  List<Object?> get props => [messageId, userId];
}

// ============================================================================
// USER ACTION EVENTS (Call API)
// ============================================================================

/// User wants to add a reaction to a message
class AddReactionToMessageEvent extends MessagingEvent {
  final String messageId;
  final String emoji;

  const AddReactionToMessageEvent({
    required this.messageId,
    required this.emoji,
  });

  @override
  List<Object?> get props => [messageId, emoji];
}

/// User wants to remove a reaction from a message
class RemoveReactionFromMessageEvent extends MessagingEvent {
  final String messageId;
  final String emoji;

  const RemoveReactionFromMessageEvent({
    required this.messageId,
    required this.emoji,
  });

  @override
  List<Object?> get props => [messageId, emoji];
}

/// User wants to pin a message
class PinMessageEvent extends MessagingEvent {
  final String messageId;
  final String conversationId;

  const PinMessageEvent({
    required this.messageId,
    required this.conversationId,
  });

  @override
  List<Object?> get props => [messageId, conversationId];
}

/// User wants to unpin a message
class UnpinMessageEvent extends MessagingEvent {
  final String messageId;
  final String conversationId;

  const UnpinMessageEvent({
    required this.messageId,
    required this.conversationId,
  });

  @override
  List<Object?> get props => [messageId, conversationId];
}

/// Edit a message (user action)
class EditMessageEvent extends MessagingEvent {
  final String messageId;
  final String newContent;

  const EditMessageEvent({
    required this.messageId,
    required this.newContent,
  });

  @override
  List<Object?> get props => [messageId, newContent];
}

/// Message updated via WebSocket
class MessageUpdatedEvent extends MessagingEvent {
  final Message message;

  const MessageUpdatedEvent({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Load pinned messages for a conversation
class LoadPinnedMessagesEvent extends MessagingEvent {
  final String conversationId;

  const LoadPinnedMessagesEvent({required this.conversationId});

  @override
  List<Object?> get props => [conversationId];
}
