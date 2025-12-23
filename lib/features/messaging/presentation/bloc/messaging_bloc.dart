import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/websocket/websocket_client.dart';
import '../../../../core/websocket/websocket_event.dart';
import '../../data/datasources/message_local_datasource.dart';
import '../../data/datasources/messaging_api.dart';
import '../../data/models/message_model.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/message_repository.dart';
import '../../domain/usecases/get_messages.dart';
import '../../domain/usecases/mark_messages_as_read.dart';
import 'messaging_event.dart';
import 'messaging_state.dart';

/// Messaging BLoC
/// Handles message sending, receiving, and state management (PLAINTEXT - no encryption)
@injectable
class MessagingBloc extends Bloc<MessagingEvent, MessagingState> {
  final MessageRepository messageRepository;
  final GetMessages getMessages;
  final MarkMessagesAsRead markMessagesAsRead;
  final MessageLocalDataSource messageLocalDataSource;
  final MessagingApi messagingApi;
  final WebSocketClient webSocketClient;

  // WebSocket event subscription
  StreamSubscription<WebSocketEvent>? _wsEventSubscription;

  // Track local typing state to avoid showing own typing indicator
  bool _isLocalUserTyping = false;
  DateTime? _lastTypingSentAt;

  // Store current user ID for optimistic updates
  String? _currentUserId;

  MessagingBloc({
    required this.messageRepository,
    required this.getMessages,
    required this.markMessagesAsRead,
    required this.messageLocalDataSource,
    required this.messagingApi,
    required this.webSocketClient,
  }) : super(const MessagingInitial()) {
    on<LoadMessagesEvent>(_onLoadMessages);
    on<SendMessageEvent>(_onSendMessage);
    on<MessageReceivedEvent>(_onMessageReceived);
    on<MarkAsReadEvent>(_onMarkAsRead);
    on<UserTypingEvent>(_onUserTyping);
    on<ReactionAddedEvent>(_onReactionAdded);
    on<ReactionRemovedEvent>(_onReactionRemoved);
    on<MessagePinnedEvent>(_onMessagePinned);
    on<MessageUnpinnedEvent>(_onMessageUnpinned);
    on<MessageUpdatedEvent>(_onMessageUpdated);

    // User action events that call API
    on<AddReactionToMessageEvent>(_onAddReactionToMessage);
    on<RemoveReactionFromMessageEvent>(_onRemoveReactionFromMessage);
    on<PinMessageEvent>(_onPinMessage);
    on<UnpinMessageEvent>(_onUnpinMessage);
    on<LoadPinnedMessagesEvent>(_onLoadPinnedMessages);
    on<DeleteMessageEvent>(_onDeleteMessage);
    on<EditMessageEvent>(_onEditMessage);

    // Listen to WebSocket events
    _listenToWebSocketEvents();
  }

  /// Listen to WebSocket events
  void _listenToWebSocketEvents() {
    print('🎧 MessagingBloc: Setting up WebSocket listener');
    _wsEventSubscription = webSocketClient.eventStream.listen((event) {
      try {
        print('📥 MessagingBloc: Received WS event: ${event.type}');

        switch (event.type) {
          case WebSocketEventType.messageNew:
            _handleNewMessage(event.payload);
            break;

          case WebSocketEventType.messageDelivered:
            _handleMessageDelivered(event.payload);
            break;

          case WebSocketEventType.messageRead:
            _handleMessageRead(event.payload);
            break;

          case WebSocketEventType.reactionAdded:
            _handleReactionAdded(event.payload);
            break;

          case WebSocketEventType.reactionRemoved:
            _handleReactionRemoved(event.payload);
            break;

          case WebSocketEventType.messagePinned:
            _handleMessagePinned(event.payload);
            break;

          case WebSocketEventType.messageUnpinned:
            _handleMessageUnpinned(event.payload);
            break;

          case WebSocketEventType.messageUpdated:
            _handleMessageUpdated(event.payload);
            break;

          case WebSocketEventType.typingStart:
            _handleTypingStart(event.payload);
            break;

          case WebSocketEventType.typingStop:
            _handleTypingStop(event.payload);
            break;

          default:
            print('⚠️ MessagingBloc: Unhandled event type: ${event.type}');
        }
      } catch (e, stackTrace) {
        print('❌ MessagingBloc: Error handling WebSocket event: $e');
        print('Stack trace: $stackTrace');
      }
    }, onError: (error) {
      print('❌ MessagingBloc: WebSocket stream error: $error');
    }, onDone: () {
      print('⚠️ MessagingBloc: WebSocket stream closed');
    });
  }

  /// Handle new message from WebSocket
  void _handleNewMessage(Map<String, dynamic> payload) {
    try {
      final messagePayload = MessagePayload.fromJson(payload);
      final messageModel = MessageModel(
        id: messagePayload.id,
        conversationId: messagePayload.conversationId,
        senderId: messagePayload.senderId,
        content: messagePayload.content,
        contentType: messagePayload.contentType,
        status: messagePayload.status,
        createdAt: messagePayload.createdAt,
        updatedAt: messagePayload.createdAt,
        reactions: messagePayload.reactions,
        isPinned: messagePayload.isPinned,
        replyToId: messagePayload.replyToId,
      );
      add(MessageReceivedEvent(messageModel.toEntity()));
    } catch (e) {
      print('❌ Error parsing new message: $e');
    }
  }

  /// Handle message delivered from WebSocket
  void _handleMessageDelivered(Map<String, dynamic> payload) {
    try {
      final statusPayload = MessageStatusPayload.fromJson(payload);
      if (state is MessagesLoaded && !isClosed) {
        final currentState = state as MessagesLoaded;
        final updatedMessages = currentState.messages.map((m) {
          if (m.id == statusPayload.messageId && m.status != MessageStatus.read) {
            return m.copyWith(status: MessageStatus.delivered);
          }
          return m;
        }).toList();

        emit(currentState.copyWith(messages: updatedMessages));
      }
    } catch (e) {
      print('❌ Error handling message delivered: $e');
    }
  }

  /// Handle message read from WebSocket
  void _handleMessageRead(Map<String, dynamic> payload) {
    try {
      final statusPayload = MessageStatusPayload.fromJson(payload);
      if (state is MessagesLoaded && !isClosed) {
        final currentState = state as MessagesLoaded;
        final updatedMessages = currentState.messages.map((m) {
          if (m.id == statusPayload.messageId) {
            return m.copyWith(status: MessageStatus.read);
          }
          return m;
        }).toList();

        emit(currentState.copyWith(messages: updatedMessages));
      }
    } catch (e) {
      print('❌ Error handling message read: $e');
    }
  }

  /// Handle reaction added from WebSocket
  void _handleReactionAdded(Map<String, dynamic> payload) {
    try {
      final reactionPayload = ReactionPayload.fromJson(payload);
      add(ReactionAddedEvent(
        messageId: reactionPayload.messageId,
        emoji: reactionPayload.emoji,
        userId: reactionPayload.userId,
      ));
    } catch (e) {
      print('❌ Error handling reaction added: $e');
    }
  }

  /// Handle reaction removed from WebSocket
  void _handleReactionRemoved(Map<String, dynamic> payload) {
    try {
      final reactionPayload = ReactionPayload.fromJson(payload);
      add(ReactionRemovedEvent(
        messageId: reactionPayload.messageId,
        emoji: reactionPayload.emoji,
        userId: reactionPayload.userId,
      ));
    } catch (e) {
      print('❌ Error handling reaction removed: $e');
    }
  }

  /// Handle message pinned from WebSocket
  void _handleMessagePinned(Map<String, dynamic> payload) {
    try {
      final pinPayload = PinPayload.fromJson(payload);
      add(MessagePinnedEvent(messageId: pinPayload.messageId, userId: pinPayload.userId));
    } catch (e) {
      print('❌ Error handling message pinned: $e');
    }
  }

  /// Handle message unpinned from WebSocket
  void _handleMessageUnpinned(Map<String, dynamic> payload) {
    try {
      final pinPayload = PinPayload.fromJson(payload);
      add(MessageUnpinnedEvent(messageId: pinPayload.messageId, userId: pinPayload.userId));
    } catch (e) {
      print('❌ Error handling message unpinned: $e');
    }
  }

  /// Handle message updated from WebSocket
  void _handleMessageUpdated(Map<String, dynamic> payload) {
    try {
      final messageModel = MessageModel.fromJson(payload);
      add(MessageUpdatedEvent(message: messageModel.toEntity()));
    } catch (e) {
      print('❌ Error handling message updated: $e');
    }
  }

  /// Handle typing start from WebSocket
  void _handleTypingStart(Map<String, dynamic> payload) {
    try {
      final typingPayload = TypingPayload.fromJson(payload);

      // Don't show typing indicator if local user is typing
      if (_isLocalUserTyping) {
        return;
      }

      if (state is MessagesLoaded && !isClosed) {
        final currentState = state as MessagesLoaded;
        if (currentState.conversationId == typingPayload.conversationId) {
          final updatedTypingUsers = Set<String>.from(currentState.typingUsers)
            ..add(typingPayload.userId);
          emit(currentState.copyWith(typingUsers: updatedTypingUsers));
        }
      }
    } catch (e) {
      print('❌ Error handling typing start: $e');
    }
  }

  /// Handle typing stop from WebSocket
  void _handleTypingStop(Map<String, dynamic> payload) {
    try {
      final typingPayload = TypingPayload.fromJson(payload);

      if (state is MessagesLoaded && !isClosed) {
        final currentState = state as MessagesLoaded;
        if (currentState.conversationId == typingPayload.conversationId) {
          final updatedTypingUsers = Set<String>.from(currentState.typingUsers)
            ..remove(typingPayload.userId);
          emit(currentState.copyWith(typingUsers: updatedTypingUsers));
        }
      }
    } catch (e) {
      print('❌ Error handling typing stop: $e');
    }
  }

  /// Load messages for a conversation (PLAINTEXT - no decryption)
  Future<void> _onLoadMessages(
    LoadMessagesEvent event,
    Emitter<MessagingState> emit,
  ) async {
    // Store current user ID for optimistic updates
    if (event.currentUserId != null) {
      _currentUserId = event.currentUserId;
    }

    if (!event.loadMore) {
      emit(const MessagingLoading());
    }

    String? beforeId;
    if (event.loadMore && state is MessagesLoaded) {
      final currentState = state as MessagesLoaded;
      if (currentState.messages.isNotEmpty) {
        beforeId = currentState.messages.last.id;
      }
    }

    final result = await getMessages(
      conversationId: event.conversationId,
      limit: 50,
      beforeId: beforeId,
    );

    await result.fold(
      (failure) async => emit(MessagingError(failure.message)),
      (messages) async {
        // Merge with existing messages if loading more
        List<Message> allMessages = messages;
        if (event.loadMore && state is MessagesLoaded) {
          final currentState = state as MessagesLoaded;
          allMessages = [...currentState.messages, ...messages];
        }

        // Send delivery acknowledgments via WebSocket
        if (event.currentUserId != null) {
          final undeliveredMessages = messages.where((msg) {
            return msg.senderId != event.currentUserId &&
                   msg.status == MessageStatus.sent;
          }).toList();

          for (final msg in undeliveredMessages) {
            webSocketClient.sendMessageDelivered(
              msg.id,
              msg.conversationId,
            );
          }

          if (undeliveredMessages.isNotEmpty) {
            print('📬 Sent delivery acks for ${undeliveredMessages.length} messages');
          }
        }

        emit(
          MessagesLoaded(
            messages: allMessages,
            conversationId: event.conversationId,
            hasMore: messages.length >= 50,
          ),
        );
      },
    );
  }

  /// Send a message (PLAINTEXT - no encryption)
  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<MessagingState> emit,
  ) async {
    // Create pending message with "sent" status (no loading spinner)
    final pendingMessage = Message(
      id: 'pending_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: event.conversationId,
      senderId: event.senderId,
      content: event.content,
      contentType: event.contentType,
      replyToId: event.replyToId,
      status: MessageStatus.sent, // Start with sent (no spinner)
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    // Get current messages
    final currentMessages = state is MessagesLoaded
        ? (state as MessagesLoaded).messages
        : <Message>[];

    // Add pending message to list
    emit(
      SendingMessage(
        messages: [pendingMessage, ...currentMessages],
        pendingMessage: pendingMessage,
      ),
    );

    // Send plain text message to backend
    final result = await messageRepository.sendMessage(
      recipientId: event.recipientId,
      content: event.content,
      contentType: event.contentType,
      replyToId: event.replyToId,
    );

    await result.fold(
      (failure) async {
        // Mark message as failed
        final failedMessage = pendingMessage.copyWith(
          status: MessageStatus.failed,
        );
        // Replace pending message with failed message
        final messagesWithPending = [pendingMessage, ...currentMessages];
        final updatedMessages = messagesWithPending.map((m) {
          return m.id == pendingMessage.id ? failedMessage : m;
        }).toList();

        emit(MessagingError(failure.message));
        emit(
          MessagesLoaded(
            messages: updatedMessages,
            conversationId: event.conversationId,
          ),
        );
      },
      (sentMessage) async {
        // Replace pending message with sent message from backend
        final messagesWithPending = [pendingMessage, ...currentMessages];
        final updatedMessages = messagesWithPending.map((m) {
          return m.id == pendingMessage.id ? sentMessage : m;
        }).toList();

        print('✅ Message sent successfully (plaintext)');

        emit(MessageSent(messages: updatedMessages, sentMessage: sentMessage));

        // Get typingUsers from current state if available
        final currentState = state is MessagesLoaded
            ? state as MessagesLoaded
            : null;
        emit(
          MessagesLoaded(
            messages: updatedMessages,
            conversationId: event.conversationId,
            typingUsers: currentState?.typingUsers ?? {},
          ),
        );
      },
    );
  }

  /// Handle received message from WebSocket (PLAINTEXT - no decryption)
  Future<void> _onMessageReceived(
    MessageReceivedEvent event,
    Emitter<MessagingState> emit,
  ) async {
    print(
      '📥 MessageReceivedEvent: message ${event.message.id} for conversation ${event.message.conversationId}',
    );

    if (state is! MessagesLoaded) {
      print('⚠️ State is not MessagesLoaded, ignoring message');
      return;
    }

    final currentState = state as MessagesLoaded;

    // IMPORTANT: Only add message if it's for the current conversation
    if (event.message.conversationId != currentState.conversationId) {
      print(
        '⚠️ Message is for different conversation (${event.message.conversationId} != ${currentState.conversationId}), ignoring',
      );
      return;
    }

    // Check if message already exists
    final exists = currentState.messages.any((m) => m.id == event.message.id);
    if (exists) {
      print('⚠️ Message already exists, ignoring');
      return;
    }

    // Add new message to the top
    final updatedMessages = [event.message, ...currentState.messages];

    print('✅ Adding message to conversation');

    // Send delivery receipt via WebSocket
    webSocketClient.sendMessageDelivered(
      event.message.id,
      event.message.conversationId,
    );

    // Cache the new message
    await messageLocalDataSource.updateMessageInCache(
      event.message.conversationId,
      MessageModel.fromEntity(event.message),
    );
    print('💾 Cached new message ${event.message.id}');

    emit(MessageReceived(messages: updatedMessages, newMessage: event.message));
    emit(
      MessagesLoaded(
        messages: updatedMessages,
        conversationId: currentState.conversationId,
        typingUsers: currentState.typingUsers, // Keep typing users
      ),
    );
  }

  /// Mark messages as read
  Future<void> _onMarkAsRead(
    MarkAsReadEvent event,
    Emitter<MessagingState> emit,
  ) async {
    // Send read receipt via WebSocket (real-time)
    webSocketClient.sendMessageRead(
      event.messageIds,
      event.conversationId,
    );

    // Call HTTP API to persist
    final result = await markMessagesAsRead(
      conversationId: event.conversationId,
      messageIds: event.messageIds,
    );

    result.fold(
      (failure) => null, // Silently fail, not critical
      (_) {
        // Update message statuses locally
        if (state is MessagesLoaded) {
          final currentState = state as MessagesLoaded;
          final updatedMessages = currentState.messages.map((m) {
            if (event.messageIds.contains(m.id)) {
              return m.copyWith(status: MessageStatus.read);
            }
            return m;
          }).toList();

          emit(
            MessagesLoaded(
              messages: updatedMessages,
              conversationId: event.conversationId,
              typingUsers: currentState.typingUsers, // Preserve typing users
            ),
          );
        }
      },
    );
  }

  /// Handle typing indicator
  Future<void> _onUserTyping(
    UserTypingEvent event,
    Emitter<MessagingState> emit,
  ) async {
    if (event.isTyping) {
      _isLocalUserTyping = true;
      _lastTypingSentAt = DateTime.now();
      webSocketClient.sendTypingStart(event.conversationId);
      print('🔵 Local user started typing, flag set');
    } else {
      _isLocalUserTyping = false;
      webSocketClient.sendTypingStop(event.conversationId);
      print('🔵 Local user stopped typing, flag cleared');
    }
  }

  /// Handle reaction added (real-time update)
  Future<void> _onReactionAdded(
    ReactionAddedEvent event,
    Emitter<MessagingState> emit,
  ) async {
    print('✅ BLOC: Handling ReactionAddedEvent - messageId: ${event.messageId}, emoji: ${event.emoji}, userId: ${event.userId}');

    if (state is! MessagesLoaded) {
      print('❌ BLOC: State is not MessagesLoaded, skipping');
      return;
    }

    final currentState = state as MessagesLoaded;
    print('🔍 BLOC: Current conversation: ${currentState.conversationId}, messages count: ${currentState.messages.length}');

    final updatedMessages = currentState.messages.map((message) {
      if (message.id == event.messageId) {
        print('🎯 BLOC: Found message ${message.id}');
        print('📊 BLOC: Before - reactions: ${message.reactions}');

        final reactions = Map<String, List<String>>.from(
          message.reactions ?? {},
        );
        final userIds = List<String>.from(reactions[event.emoji] ?? []);
        if (!userIds.contains(event.userId)) {
          userIds.add(event.userId);
          print('➕ BLOC: Added user ${event.userId} to emoji ${event.emoji}');
        }
        reactions[event.emoji] = userIds;

        print('📊 BLOC: After - reactions: $reactions');
        return message.copyWith(reactions: reactions);
      }
      return message;
    }).toList();

    print('🔄 BLOC: Emitting updated state for reaction added');
    emit(
      MessagesLoaded(
        messages: updatedMessages,
        conversationId: currentState.conversationId,
        hasMore: currentState.hasMore,
        typingUsers: currentState.typingUsers,
      ),
    );

    // Cache the modified message
    final modifiedMessage = updatedMessages.firstWhere(
      (m) => m.id == event.messageId,
      orElse: () => updatedMessages.first,
    );
    await messageLocalDataSource.updateMessageInCache(
      currentState.conversationId,
      MessageModel.fromEntity(modifiedMessage),
    );
    print('💾 Updated cached message reactions ${event.messageId}');
  }

  /// Handle reaction removed (real-time update)
  Future<void> _onReactionRemoved(
    ReactionRemovedEvent event,
    Emitter<MessagingState> emit,
  ) async {
    print('🗑️ BLOC: Handling ReactionRemovedEvent - messageId: ${event.messageId}, emoji: ${event.emoji}, userId: ${event.userId}');

    if (state is! MessagesLoaded) {
      print('❌ BLOC: State is not MessagesLoaded, skipping');
      return;
    }

    final currentState = state as MessagesLoaded;
    print('🔍 BLOC: Current conversation: ${currentState.conversationId}, messages count: ${currentState.messages.length}');

    final updatedMessages = currentState.messages.map((message) {
      if (message.id == event.messageId) {
        print('🎯 BLOC: Found message ${message.id}');
        print('📊 BLOC: Before - reactions: ${message.reactions}');

        final reactions = Map<String, List<String>>.from(
          message.reactions ?? {},
        );
        final userIds = List<String>.from(reactions[event.emoji] ?? []);

        print('🔍 BLOC: Users with emoji ${event.emoji} before remove: $userIds');
        userIds.remove(event.userId);
        print('➖ BLOC: Removed user ${event.userId}, remaining: $userIds');

        if (userIds.isEmpty) {
          reactions.remove(event.emoji);
          print('🗑️ BLOC: No users left, removed emoji ${event.emoji}');
        } else {
          reactions[event.emoji] = userIds;
          print('✅ BLOC: Updated users for emoji ${event.emoji}: $userIds');
        }

        print('📊 BLOC: After - reactions: ${reactions.isEmpty ? "null" : reactions.toString()}');
        return message.copyWith(
          reactions: reactions.isEmpty ? null : reactions,
          clearReactions: reactions.isEmpty, // Explicitly clear reactions if empty
        );
      }
      return message;
    }).toList();

    print('🔄 BLOC: Emitting updated state for reaction removed');
    emit(
      MessagesLoaded(
        messages: updatedMessages,
        conversationId: currentState.conversationId,
        hasMore: currentState.hasMore,
        typingUsers: currentState.typingUsers,
      ),
    );

    // Cache the modified message
    final modifiedMessage = updatedMessages.firstWhere(
      (m) => m.id == event.messageId,
      orElse: () => updatedMessages.first,
    );
    await messageLocalDataSource.updateMessageInCache(
      currentState.conversationId,
      MessageModel.fromEntity(modifiedMessage),
    );
    print('💾 Updated cached message reactions ${event.messageId}');
  }

  /// Handle message pinned (real-time update)
  Future<void> _onMessagePinned(
    MessagePinnedEvent event,
    Emitter<MessagingState> emit,
  ) async {
    if (state is! MessagesLoaded) return;

    final currentState = state as MessagesLoaded;

    print('📌 WebSocket: User ${event.userId} pinned message ${event.messageId}');

    final updatedMessages = currentState.messages.map((message) {
      if (message.id == event.messageId) {
        // Add userId to pinnedBy list if not already present
        final currentPinnedBy = message.pinnedBy ?? [];
        print('📌 Current pinnedBy for message: $currentPinnedBy');
        if (!currentPinnedBy.contains(event.userId)) {
          final updatedPinnedBy = [...currentPinnedBy, event.userId];
          print('📌 Updated pinnedBy: $updatedPinnedBy');
          return message.copyWith(pinnedBy: updatedPinnedBy);
        } else {
          print('📌 User ${event.userId} already in pinnedBy list, skipping');
        }
      }
      return message;
    }).toList();

    emit(
      MessagesLoaded(
        messages: updatedMessages,
        conversationId: currentState.conversationId,
        hasMore: currentState.hasMore,
        typingUsers: currentState.typingUsers,
      ),
    );
    print('✅ WebSocket pin: State emitted with ${updatedMessages.length} messages');

    // Cache the modified message
    final modifiedMessage = updatedMessages.firstWhere(
      (m) => m.id == event.messageId,
      orElse: () => updatedMessages.first,
    );
    await messageLocalDataSource.updateMessageInCache(
      currentState.conversationId,
      MessageModel.fromEntity(modifiedMessage),
    );
    print('💾 Updated cached message pinned status ${event.messageId}');
  }

  /// Handle message unpinned (real-time update)
  Future<void> _onMessageUnpinned(
    MessageUnpinnedEvent event,
    Emitter<MessagingState> emit,
  ) async {
    if (state is! MessagesLoaded) return;

    final currentState = state as MessagesLoaded;

    print('📌 WebSocket: User ${event.userId} unpinned message ${event.messageId}');
    print('📌 Current _currentUserId: $_currentUserId');
    print('📌 Total messages in state: ${currentState.messages.length}');

    final updatedMessages = currentState.messages.map((message) {
      if (message.id == event.messageId) {
        // Remove userId from pinnedBy list
        final currentPinnedBy = message.pinnedBy ?? [];
        print('📌 Current pinnedBy for message: $currentPinnedBy');
        if (currentPinnedBy.contains(event.userId)) {
          final updatedPinnedBy = currentPinnedBy.where((id) => id != event.userId).toList();
          print('📌 Updated pinnedBy after removal: $updatedPinnedBy');
          return message.copyWith(
            pinnedBy: updatedPinnedBy.isEmpty ? null : updatedPinnedBy,
            clearPinnedBy: updatedPinnedBy.isEmpty,
          );
        } else {
          print('📌 User ${event.userId} NOT in pinnedBy list, skipping');
        }
      }
      return message;
    }).toList();

    emit(
      MessagesLoaded(
        messages: updatedMessages,
        conversationId: currentState.conversationId,
        hasMore: currentState.hasMore,
        typingUsers: currentState.typingUsers,
      ),
    );
    print('✅ WebSocket unpin: State emitted with ${updatedMessages.length} messages');

    // Cache the modified message
    final modifiedMessage = updatedMessages.firstWhere(
      (m) => m.id == event.messageId,
      orElse: () => updatedMessages.first,
    );
    await messageLocalDataSource.updateMessageInCache(
      currentState.conversationId,
      MessageModel.fromEntity(modifiedMessage),
    );
    print('💾 Updated cached message pinned status ${event.messageId}');
  }

  /// Handle message updated (real-time update)
  Future<void> _onMessageUpdated(
    MessageUpdatedEvent event,
    Emitter<MessagingState> emit,
  ) async {
    if (state is! MessagesLoaded) return;

    final currentState = state as MessagesLoaded;

    print('✏️ WebSocket: Message ${event.message.id} updated');

    final updatedMessages = currentState.messages.map((message) {
      if (message.id == event.message.id) {
        // Update the message with new content
        return event.message;
      }
      return message;
    }).toList();

    // Cache the updated message
    await messageLocalDataSource.updateMessageInCache(
      event.message.conversationId,
      MessageModel.fromEntity(event.message),
    );
    print('💾 Updated cached message ${event.message.id}');

    emit(
      MessagesLoaded(
        messages: updatedMessages,
        conversationId: currentState.conversationId,
        hasMore: currentState.hasMore,
        typingUsers: currentState.typingUsers,
      ),
    );
    print('✅ WebSocket update: State emitted with updated message');
  }


  // ==========================================================================
  // USER ACTION HANDLERS (Call API)
  // ==========================================================================

  /// Handle user adding a reaction to a message
  Future<void> _onAddReactionToMessage(
    AddReactionToMessageEvent event,
    Emitter<MessagingState> emit,
  ) async {
    // OPTIMISTIC UPDATE: Update UI immediately
    if (state is MessagesLoaded) {
      final currentState = state as MessagesLoaded;
      final currentUserId = _getCurrentUserId();

      if (currentUserId != null) {
        print('⚡ OPTIMISTIC: Adding reaction ${event.emoji} to message ${event.messageId}');

        final updatedMessages = currentState.messages.map((message) {
          if (message.id == event.messageId) {
            final reactions = Map<String, List<String>>.from(message.reactions ?? {});
            final userIds = List<String>.from(reactions[event.emoji] ?? []);
            if (!userIds.contains(currentUserId)) {
              userIds.add(currentUserId);
            }
            reactions[event.emoji] = userIds;
            return message.copyWith(reactions: reactions);
          }
          return message;
        }).toList();

        emit(MessagesLoaded(
          messages: updatedMessages,
          conversationId: currentState.conversationId,
          hasMore: currentState.hasMore,
          typingUsers: currentState.typingUsers,
        ));
      }
    }

    // Then call API in background
    try {
      print('👍 Adding reaction: ${event.emoji} to message ${event.messageId}');
      await messagingApi.addReaction(event.messageId, event.emoji);
      print('✅ Reaction added successfully');
      // WebSocket will broadcast the update to all clients for confirmation
    } catch (e) {
      print('❌ Failed to add reaction: $e');
      // TODO: Rollback optimistic update if API fails
    }
  }

  /// Handle user removing a reaction from a message
  Future<void> _onRemoveReactionFromMessage(
    RemoveReactionFromMessageEvent event,
    Emitter<MessagingState> emit,
  ) async {
    // OPTIMISTIC UPDATE: Update UI immediately
    if (state is MessagesLoaded) {
      final currentState = state as MessagesLoaded;
      final currentUserId = _getCurrentUserId();

      if (currentUserId != null) {
        print('⚡ OPTIMISTIC: Removing reaction ${event.emoji} from message ${event.messageId}');

        final updatedMessages = currentState.messages.map((message) {
          if (message.id == event.messageId) {
            final reactions = Map<String, List<String>>.from(message.reactions ?? {});
            final userIds = List<String>.from(reactions[event.emoji] ?? []);
            userIds.remove(currentUserId);

            if (userIds.isEmpty) {
              reactions.remove(event.emoji);
            } else {
              reactions[event.emoji] = userIds;
            }

            return message.copyWith(
              reactions: reactions.isEmpty ? null : reactions,
              clearReactions: reactions.isEmpty,
            );
          }
          return message;
        }).toList();

        emit(MessagesLoaded(
          messages: updatedMessages,
          conversationId: currentState.conversationId,
          hasMore: currentState.hasMore,
          typingUsers: currentState.typingUsers,
        ));
      }
    }

    // Then call API in background
    try {
      print(
        '👎 Removing reaction: ${event.emoji} from message ${event.messageId}',
      );
      await messagingApi.removeReaction(event.messageId, event.emoji);
      print('✅ Reaction removed successfully');
      // WebSocket will broadcast the update to all clients for confirmation
    } catch (e) {
      print('❌ Failed to remove reaction: $e');
      // TODO: Rollback optimistic update if API fails
    }
  }

  /// Handle user pinning a message
  Future<void> _onPinMessage(
    PinMessageEvent event,
    Emitter<MessagingState> emit,
  ) async {
    // OPTIMISTIC UPDATE: Update UI immediately
    if (state is MessagesLoaded) {
      final currentState = state as MessagesLoaded;
      print('⚡ OPTIMISTIC: Pinning message ${event.messageId}');

      final updatedMessages = currentState.messages.map((message) {
        if (message.id == event.messageId && _currentUserId != null) {
          // Add current user to pinnedBy list
          final currentPinnedBy = message.pinnedBy ?? [];
          print('📌 Current pinnedBy: $currentPinnedBy, adding: $_currentUserId');
          if (!currentPinnedBy.contains(_currentUserId)) {
            final updatedPinnedBy = [...currentPinnedBy, _currentUserId!];
            print('📌 Updated pinnedBy: $updatedPinnedBy');
            return message.copyWith(pinnedBy: updatedPinnedBy);
          }
        }
        return message;
      }).toList();

      emit(MessagesLoaded(
        messages: updatedMessages,
        conversationId: currentState.conversationId,
        hasMore: currentState.hasMore,
        typingUsers: currentState.typingUsers,
      ));
    }

    // Then call API in background
    try {
      print('📌 Pinning message: ${event.messageId}');
      await messagingApi.pinMessage(event.messageId, event.conversationId);
      print('✅ Message pinned successfully');
      // WebSocket will broadcast the update to all clients for confirmation
    } catch (e) {
      print('❌ Failed to pin message: $e');
      // TODO: Rollback optimistic update if API fails
    }
  }

  /// Handle user unpinning a message
  Future<void> _onUnpinMessage(
    UnpinMessageEvent event,
    Emitter<MessagingState> emit,
  ) async {
    // OPTIMISTIC UPDATE: Update UI immediately
    if (state is MessagesLoaded) {
      final currentState = state as MessagesLoaded;
      print('⚡ OPTIMISTIC: Unpinning message ${event.messageId}');

      final updatedMessages = currentState.messages.map((message) {
        if (message.id == event.messageId && _currentUserId != null) {
          // Remove current user from pinnedBy list
          final currentPinnedBy = message.pinnedBy ?? [];
          print('📌 Current pinnedBy: $currentPinnedBy, removing: $_currentUserId');
          if (currentPinnedBy.contains(_currentUserId)) {
            final updatedPinnedBy = currentPinnedBy.where((id) => id != _currentUserId).toList();
            print('📌 Updated pinnedBy: $updatedPinnedBy');
            return message.copyWith(
              pinnedBy: updatedPinnedBy.isEmpty ? null : updatedPinnedBy,
              clearPinnedBy: updatedPinnedBy.isEmpty,
            );
          }
        }
        return message;
      }).toList();

      emit(MessagesLoaded(
        messages: updatedMessages,
        conversationId: currentState.conversationId,
        hasMore: currentState.hasMore,
        typingUsers: currentState.typingUsers,
      ));
    }

    // Then call API in background
    try {
      print('📌 Unpinning message: ${event.messageId}');
      await messagingApi.unpinMessage(event.messageId, event.conversationId);
      print('✅ Message unpinned successfully');
      // WebSocket will broadcast the update to all clients for confirmation
    } catch (e) {
      print('❌ Failed to unpin message: $e');
      // TODO: Rollback optimistic update if API fails
    }
  }

  /// Handle user editing a message
  Future<void> _onEditMessage(
    EditMessageEvent event,
    Emitter<MessagingState> emit,
  ) async {
    // OPTIMISTIC UPDATE: Update UI immediately
    if (state is MessagesLoaded) {
      final currentState = state as MessagesLoaded;
      print('⚡ OPTIMISTIC: Editing message ${event.messageId}');

      final updatedMessages = currentState.messages.map((message) {
        if (message.id == event.messageId) {
          print('✏️ Updating message content to: ${event.newContent}');
          return message.copyWith(
            content: event.newContent,
            updatedAt: DateTime.now(),
          );
        }
        return message;
      }).toList();

      emit(MessagesLoaded(
        messages: updatedMessages,
        conversationId: currentState.conversationId,
        hasMore: currentState.hasMore,
        typingUsers: currentState.typingUsers,
      ));
    }

    // Then call API in background
    try {
      print('✏️ Editing message: ${event.messageId}');
      await messagingApi.editMessage(event.messageId, event.newContent);
      print('✅ Message edited successfully');
      // WebSocket will broadcast the update to all clients for confirmation
    } catch (e) {
      print('❌ Failed to edit message: $e');
      // TODO: Rollback optimistic update if API fails
    }
  }

  /// Load pinned messages for a conversation
  Future<void> _onLoadPinnedMessages(
    LoadPinnedMessagesEvent event,
    Emitter<MessagingState> emit,
  ) async {
    try {
      print(
        '📌 Loading pinned messages for conversation: ${event.conversationId}',
      );
      final pinnedModels = await messagingApi.getPinnedMessages(
        event.conversationId,
      );
      print('📌 Loaded ${pinnedModels.length} pinned messages');

      // We don't emit a special state for pinned messages
      // They're included in the regular messages list with isPinned flag
      // If you need a separate state, you can create PinnedMessagesLoaded state
    } catch (e) {
      print('❌ Failed to load pinned messages: $e');
      // Don't emit error state - just log it
    }
  }

  /// Handle user deleting a message
  Future<void> _onDeleteMessage(
    DeleteMessageEvent event,
    Emitter<MessagingState> emit,
  ) async {
    try {
      print('🗑️ Deleting message: ${event.messageId}');
      await messagingApi.deleteMessage(event.messageId);
      print('✅ Message deleted successfully');

      // Remove message from local state
      if (state is MessagesLoaded) {
        final currentState = state as MessagesLoaded;

        // Delete from cache
        await messageLocalDataSource.deleteMessageFromCache(
          currentState.conversationId,
          event.messageId,
        );
        print('💾 Deleted cached message ${event.messageId}');
        final updatedMessages = currentState.messages
            .where((m) => m.id != event.messageId)
            .toList();

        emit(
          MessagesLoaded(
            messages: updatedMessages,
            conversationId: currentState.conversationId,
            hasMore: currentState.hasMore,
            typingUsers: currentState.typingUsers,
          ),
        );
      }
    } catch (e) {
      print('❌ Failed to delete message: $e');
      // Don't emit error state - just log it
    }
  }

  // ==========================================================================
  // HELPER METHODS
  // ==========================================================================

  /// Get the current user ID stored in the BLoC
  String? _getCurrentUserId() {
    return _currentUserId;
  }

  @override
  Future<void> close() {
    _wsEventSubscription?.cancel();
    return super.close();
  }
}
