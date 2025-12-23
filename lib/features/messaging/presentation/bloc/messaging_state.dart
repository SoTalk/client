import 'package:equatable/equatable.dart';

import '../../domain/entities/message.dart';

/// Messaging states
abstract class MessagingState extends Equatable {
  const MessagingState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class MessagingInitial extends MessagingState {
  const MessagingInitial();
}

/// Loading messages
class MessagingLoading extends MessagingState {
  const MessagingLoading();
}

/// Messages loaded successfully
class MessagesLoaded extends MessagingState {
  final List<Message> messages;
  final String conversationId;
  final bool hasMore;
  final Set<String> typingUsers; // Users currently typing

  const MessagesLoaded({
    required this.messages,
    required this.conversationId,
    this.hasMore = false,
    this.typingUsers = const {},
  });

  @override
  List<Object?> get props => [messages, conversationId, hasMore, typingUsers];

  /// Copy with method for updating state
  MessagesLoaded copyWith({
    List<Message>? messages,
    String? conversationId,
    bool? hasMore,
    Set<String>? typingUsers,
  }) {
    return MessagesLoaded(
      messages: messages ?? this.messages,
      conversationId: conversationId ?? this.conversationId,
      hasMore: hasMore ?? this.hasMore,
      typingUsers: typingUsers ?? this.typingUsers,
    );
  }
}

/// Sending a message
class SendingMessage extends MessagingState {
  final List<Message> messages;
  final Message pendingMessage;

  const SendingMessage({
    required this.messages,
    required this.pendingMessage,
  });

  @override
  List<Object?> get props => [messages, pendingMessage];
}

/// Message sent successfully
class MessageSent extends MessagingState {
  final List<Message> messages;
  final Message sentMessage;

  const MessageSent({
    required this.messages,
    required this.sentMessage,
  });

  @override
  List<Object?> get props => [messages, sentMessage];
}

/// Message received via WebSocket
class MessageReceived extends MessagingState {
  final List<Message> messages;
  final Message newMessage;

  const MessageReceived({
    required this.messages,
    required this.newMessage,
  });

  @override
  List<Object?> get props => [messages, newMessage];
}

/// Someone is typing
class UserTyping extends MessagingState {
  final String userId;
  final String conversationId;

  const UserTyping({
    required this.userId,
    required this.conversationId,
  });

  @override
  List<Object?> get props => [userId, conversationId];
}

/// Error state
class MessagingError extends MessagingState {
  final String message;

  const MessagingError(this.message);

  @override
  List<Object?> get props => [message];
}
