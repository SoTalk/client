import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/websocket/websocket_client.dart';
import '../../../../core/websocket/websocket_event.dart';
import '../../data/models/message_model.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/usecases/archive_conversation.dart';
import '../../domain/usecases/unarchive_conversation.dart';
import '../../domain/usecases/delete_conversation.dart';
import '../../domain/usecases/favorite_conversation.dart';
import '../../domain/usecases/unfavorite_conversation.dart';
import '../../domain/usecases/get_conversations.dart';
import '../../domain/usecases/create_conversation.dart';

/// Conversation events
abstract class ConversationEvent {}

class LoadConversationsEvent extends ConversationEvent {}

class RefreshConversationsEvent extends ConversationEvent {}

class CreateConversationEvent extends ConversationEvent {
  final String participantId;

  CreateConversationEvent(this.participantId);
}

class ArchiveConversationEvent extends ConversationEvent {
  final String conversationId;

  ArchiveConversationEvent(this.conversationId);
}

class UnarchiveConversationEvent extends ConversationEvent {
  final String conversationId;

  UnarchiveConversationEvent(this.conversationId);
}

class DeleteConversationEvent extends ConversationEvent {
  final String conversationId;

  DeleteConversationEvent(this.conversationId);
}

class FavoriteConversationEvent extends ConversationEvent {
  final String conversationId;

  FavoriteConversationEvent(this.conversationId);
}

class UnfavoriteConversationEvent extends ConversationEvent {
  final String conversationId;

  UnfavoriteConversationEvent(this.conversationId);
}

/// Conversation states
abstract class ConversationState {}

class ConversationInitial extends ConversationState {}

class ConversationLoading extends ConversationState {}

class ConversationsLoaded extends ConversationState {
  final List<Conversation> conversations;

  ConversationsLoaded(this.conversations);
}

class ConversationError extends ConversationState {
  final String message;

  ConversationError(this.message);
}

class ConversationCreating extends ConversationState {}

class ConversationCreated extends ConversationState {
  final Conversation conversation;
  final String message;

  ConversationCreated(this.conversation, {this.message = 'Chat created'});
}

class ConversationActionSuccess extends ConversationState {
  final String message;

  ConversationActionSuccess(this.message);
}

/// Conversation BLoC
/// Manages list of conversations
@injectable
class ConversationBloc extends Bloc<ConversationEvent, ConversationState> {
  final GetConversations getConversations;
  final CreateConversation createConversation;
  final ArchiveConversation archiveConversation;
  final UnarchiveConversation unarchiveConversation;
  final DeleteConversation deleteConversation;
  final FavoriteConversation favoriteConversation;
  final UnfavoriteConversation unfavoriteConversation;
  final WebSocketClient webSocketClient;

  // WebSocket event subscription
  StreamSubscription<WebSocketEvent>? _wsEventSubscription;

  ConversationBloc({
    required this.getConversations,
    required this.createConversation,
    required this.archiveConversation,
    required this.unarchiveConversation,
    required this.deleteConversation,
    required this.favoriteConversation,
    required this.unfavoriteConversation,
    required this.webSocketClient,
  }) : super(ConversationInitial()) {
    on<LoadConversationsEvent>(_onLoadConversations);
    on<RefreshConversationsEvent>(_onRefreshConversations);
    on<CreateConversationEvent>(_onCreateConversation);
    on<ArchiveConversationEvent>(_onArchiveConversation);
    on<UnarchiveConversationEvent>(_onUnarchiveConversation);
    on<DeleteConversationEvent>(_onDeleteConversation);
    on<FavoriteConversationEvent>(_onFavoriteConversation);
    on<UnfavoriteConversationEvent>(_onUnfavoriteConversation);

    // Listen to WebSocket events for real-time updates
    _listenToWebSocketEvents();
  }

  /// Listen to WebSocket events for conversation updates
  void _listenToWebSocketEvents() {
    _wsEventSubscription = webSocketClient.eventStream.listen((event) {
      try {
        print('📥 ConversationBloc: Received WS event: ${event.type}');

        switch (event.type) {
          case WebSocketEventType.messageNew:
            _handleNewMessage(event.payload);
            break;

          case WebSocketEventType.messageRead:
            _handleMessageRead(event.payload);
            break;

          case WebSocketEventType.userOnline:
            _handleUserOnline(event.payload);
            break;

          case WebSocketEventType.userOffline:
            _handleUserOffline(event.payload);
            break;

          case WebSocketEventType.groupDeleted:
            _handleGroupDeleted(event.payload);
            break;

          case WebSocketEventType.groupMemberLeft:
          case WebSocketEventType.groupMemberRemoved:
            _handleGroupMemberLeft(event.payload);
            break;

          default:
            // Ignore other events
            break;
        }
      } catch (e, stackTrace) {
        print('❌ ConversationBloc: Error handling WebSocket event: $e');
        print('Stack trace: $stackTrace');
      }
    });
  }

  /// Handle new message - update conversation list
  void _handleNewMessage(Map<String, dynamic> payload) {
    try {
      if (state is! ConversationsLoaded || isClosed) return;

      final messagePayload = MessagePayload.fromJson(payload);
      final currentState = state as ConversationsLoaded;

      // Find the conversation this message belongs to
      final conversationIndex = currentState.conversations.indexWhere(
        (conv) => conv.id == messagePayload.conversationId,
      );

      if (conversationIndex != -1) {
        final updatedConversations = List<Conversation>.from(
          currentState.conversations,
        );
        final conversation = updatedConversations[conversationIndex];

        // Create message entity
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
        final message = messageModel.toEntity();

        // Update conversation with new last message
        final updatedConversation = Conversation(
          id: conversation.id,
          type: conversation.type,
          participantIds: conversation.participantIds,
          participants: conversation.participants,
          lastMessage: message,
          lastMessageAt: message.createdAt,
          unreadCount: conversation.unreadCount + 1, // Increment unread count
          createdAt: conversation.createdAt,
          updatedAt: DateTime.now(),
          isFavorite: conversation.isFavorite,
          isArchived: conversation.isArchived,
        );

        // Remove old conversation and add updated one at the top
        updatedConversations.removeAt(conversationIndex);
        updatedConversations.insert(0, updatedConversation);

        print('✅ ConversationBloc: Updated conversation list with new message');

        if (!isClosed) {
          emit(ConversationsLoaded(updatedConversations));
        }
      }
    } catch (e, stackTrace) {
      print('❌ ConversationBloc: Error handling new message: $e');
      print('Stack trace: $stackTrace');
    }
  }

  /// Handle message read - clear unread count
  void _handleMessageRead(Map<String, dynamic> payload) {
    try {
      if (state is! ConversationsLoaded || isClosed) return;

      final statusPayload = MessageStatusPayload.fromJson(payload);
      final currentState = state as ConversationsLoaded;

      // Find the conversation
      final conversationIndex = currentState.conversations.indexWhere(
        (conv) => conv.id == statusPayload.conversationId,
      );

      if (conversationIndex != -1) {
        final updatedConversations = List<Conversation>.from(
          currentState.conversations,
        );
        final conversation = updatedConversations[conversationIndex];

        // Update conversation with unread count = 0
        final updatedConversation = Conversation(
          id: conversation.id,
          type: conversation.type,
          participantIds: conversation.participantIds,
          participants: conversation.participants,
          lastMessage: conversation.lastMessage,
          lastMessageAt: conversation.lastMessageAt,
          unreadCount: 0, // Reset unread count
          createdAt: conversation.createdAt,
          updatedAt: conversation.updatedAt,
          isFavorite: conversation.isFavorite,
          isArchived: conversation.isArchived,
        );

        updatedConversations[conversationIndex] = updatedConversation;

        print('✅ ConversationBloc: Reset unread count for conversation');

        if (!isClosed) {
          emit(ConversationsLoaded(updatedConversations));
        }
      }
    } catch (e, stackTrace) {
      print('❌ ConversationBloc: Error handling message read: $e');
      print('Stack trace: $stackTrace');
    }
  }

  /// Handle user online - update participant status in real-time
  void _handleUserOnline(Map<String, dynamic> payload) {
    try {
      print('🟢 ConversationBloc: RECEIVED user.online event');
      print('🟢 Payload: $payload');

      if (state is! ConversationsLoaded) {
        print('⚠️ ConversationBloc: State is not ConversationsLoaded, skipping');
        return;
      }

      if (isClosed) {
        print('⚠️ ConversationBloc: Bloc is closed, skipping');
        return;
      }

      final userId = payload['user_id'] as String;
      final currentState = state as ConversationsLoaded;

      print('✅ ConversationBloc: User $userId is now ONLINE');
      print('📊 Current conversations count: ${currentState.conversations.length}');

      // Update all conversations that have this participant
      int updatedCount = 0;
      final updatedConversations = currentState.conversations.map((conv) {
        // Check if this user is a participant
        final participantIndex = conv.participants.indexWhere((p) => p.id == userId);
        if (participantIndex == -1) {
          print('⏭️ Conversation ${conv.id} does not have user $userId');
          return conv;
        }

        print('🔄 Updating conversation ${conv.id} - user $userId to ONLINE');
        updatedCount++;

        // Update participant's online status
        final updatedParticipants = List<Participant>.from(conv.participants);
        final participant = updatedParticipants[participantIndex];
        updatedParticipants[participantIndex] = Participant(
          id: participant.id,
          username: participant.username,
          avatar: participant.avatar,
          isOnline: true,
        );

        return Conversation(
          id: conv.id,
          type: conv.type,
          participantIds: conv.participantIds,
          participants: updatedParticipants,
          lastMessage: conv.lastMessage,
          lastMessageAt: conv.lastMessageAt,
          unreadCount: conv.unreadCount,
          createdAt: conv.createdAt,
          updatedAt: conv.updatedAt,
          isFavorite: conv.isFavorite,
          isArchived: conv.isArchived,
        );
      }).toList();

      print('📝 Updated $updatedCount conversations');

      if (!isClosed) {
        print('✅ Emitting new ConversationsLoaded state');
        emit(ConversationsLoaded(updatedConversations));
      } else {
        print('⚠️ Bloc closed, not emitting');
      }
    } catch (e, stackTrace) {
      print('❌ ConversationBloc: Error handling user online: $e');
      print('Stack trace: $stackTrace');
    }
  }

  /// Handle user offline - update participant status in real-time
  void _handleUserOffline(Map<String, dynamic> payload) {
    try {
      print('🔴 ConversationBloc: RECEIVED user.offline event');
      print('🔴 Payload: $payload');

      if (state is! ConversationsLoaded) {
        print('⚠️ ConversationBloc: State is not ConversationsLoaded, skipping');
        return;
      }

      if (isClosed) {
        print('⚠️ ConversationBloc: Bloc is closed, skipping');
        return;
      }

      final userId = payload['user_id'] as String;
      final currentState = state as ConversationsLoaded;

      print('🔴 ConversationBloc: User $userId is now OFFLINE');
      print('📊 Current conversations count: ${currentState.conversations.length}');

      // Update all conversations that have this participant
      int updatedCount = 0;
      final updatedConversations = currentState.conversations.map((conv) {
        // Check if this user is a participant
        final participantIndex = conv.participants.indexWhere((p) => p.id == userId);
        if (participantIndex == -1) {
          print('⏭️ Conversation ${conv.id} does not have user $userId');
          return conv;
        }

        print('🔄 Updating conversation ${conv.id} - user $userId to OFFLINE');
        updatedCount++;

        // Update participant's online status
        final updatedParticipants = List<Participant>.from(conv.participants);
        final participant = updatedParticipants[participantIndex];
        updatedParticipants[participantIndex] = Participant(
          id: participant.id,
          username: participant.username,
          avatar: participant.avatar,
          isOnline: false,
        );

        return Conversation(
          id: conv.id,
          type: conv.type,
          participantIds: conv.participantIds,
          participants: updatedParticipants,
          lastMessage: conv.lastMessage,
          lastMessageAt: conv.lastMessageAt,
          unreadCount: conv.unreadCount,
          createdAt: conv.createdAt,
          updatedAt: conv.updatedAt,
          isFavorite: conv.isFavorite,
          isArchived: conv.isArchived,
        );
      }).toList();

      print('📝 Updated $updatedCount conversations');

      if (!isClosed) {
        print('✅ Emitting new ConversationsLoaded state');
        emit(ConversationsLoaded(updatedConversations));
      } else {
        print('⚠️ Bloc closed, not emitting');
      }
    } catch (e, stackTrace) {
      print('❌ ConversationBloc: Error handling user offline: $e');
      print('Stack trace: $stackTrace');
    }
  }

  /// Handle group deleted - remove conversation from list
  void _handleGroupDeleted(Map<String, dynamic> payload) {
    try {
      print('🗑️ ConversationBloc: RECEIVED group.deleted event');
      print('🗑️ Payload: $payload');

      if (state is! ConversationsLoaded) {
        print('⚠️ ConversationBloc: State is not ConversationsLoaded, skipping');
        return;
      }

      if (isClosed) {
        print('⚠️ ConversationBloc: Bloc is closed, skipping');
        return;
      }

      final conversationId = payload['conversation_id'] as String?;
      if (conversationId == null) {
        print('⚠️ ConversationBloc: No conversation_id in payload');
        return;
      }

      final currentState = state as ConversationsLoaded;
      print('🗑️ ConversationBloc: Removing conversation $conversationId from list');

      // IMMEDIATELY remove the conversation for instant UI update
      final updatedConversations = currentState.conversations
          .where((conv) => conv.id != conversationId)
          .toList();

      print('📝 Removed group conversation. Before: ${currentState.conversations.length}, After: ${updatedConversations.length}');

      if (!isClosed) {
        print('✅ Emitting new ConversationsLoaded state');
        emit(ConversationsLoaded(updatedConversations));

        // ALSO trigger a background refresh to update cache
        print('🔄 Triggering background refresh to update cache');
        add(RefreshConversationsEvent());
      } else {
        print('⚠️ Bloc closed, not emitting');
      }
    } catch (e, stackTrace) {
      print('❌ ConversationBloc: Error handling group deleted: $e');
      print('Stack trace: $stackTrace');
    }
  }

  /// Handle group member left/removed - potentially remove conversation
  void _handleGroupMemberLeft(Map<String, dynamic> payload) {
    try {
      print('👋 ConversationBloc: RECEIVED group member left/removed event');
      print('👋 Payload: $payload');

      if (state is! ConversationsLoaded) {
        print('⚠️ ConversationBloc: State is not ConversationsLoaded, skipping');
        return;
      }

      if (isClosed) {
        print('⚠️ ConversationBloc: Bloc is closed, skipping');
        return;
      }

      // If current user left the group, remove it from conversations
      // This will be handled by checking if the user is in the group anymore
      // For now, we'll trigger a refresh to ensure data consistency
      print('🔄 Triggering conversation refresh due to membership change');
      add(RefreshConversationsEvent());
    } catch (e, stackTrace) {
      print('❌ ConversationBloc: Error handling group member left: $e');
      print('Stack trace: $stackTrace');
    }
  }

  Future<void> _onLoadConversations(
    LoadConversationsEvent event,
    Emitter<ConversationState> emit,
  ) async {
    emit(ConversationLoading());

    final result = await getConversations();

    result.fold(
      (failure) => emit(ConversationError(failure.message)),
      (conversations) => emit(ConversationsLoaded(conversations)),
    );
  }

  Future<void> _onRefreshConversations(
    RefreshConversationsEvent event,
    Emitter<ConversationState> emit,
  ) async {
    // Keep current state while refreshing
    final result = await getConversations();

    result.fold(
      (failure) => emit(ConversationError(failure.message)),
      (conversations) => emit(ConversationsLoaded(conversations)),
    );
  }

  Future<void> _onCreateConversation(
    CreateConversationEvent event,
    Emitter<ConversationState> emit,
  ) async {
    emit(ConversationCreating());

    final result = await createConversation(participantId: event.participantId);

    result.fold(
      (failure) => emit(ConversationError(failure.message)),
      (conversation) => emit(ConversationCreated(conversation)),
    );
  }

  Future<void> _onArchiveConversation(
    ArchiveConversationEvent event,
    Emitter<ConversationState> emit,
  ) async {
    final result = await archiveConversation(conversationId: event.conversationId);

    await result.fold(
      (failure) async => emit(ConversationError(failure.message)),
      (_) async {
        // Remove from current list and refresh
        if (state is ConversationsLoaded) {
          final currentState = state as ConversationsLoaded;
          final updatedConversations = currentState.conversations
              .where((conv) => conv.id != event.conversationId)
              .toList();
          emit(ConversationsLoaded(updatedConversations));
        }
        emit(ConversationActionSuccess('Conversation archived'));

        // Refresh to get updated list from backend
        add(RefreshConversationsEvent());
      },
    );
  }

  Future<void> _onUnarchiveConversation(
    UnarchiveConversationEvent event,
    Emitter<ConversationState> emit,
  ) async {
    final result = await unarchiveConversation(conversationId: event.conversationId);

    await result.fold(
      (failure) async => emit(ConversationError(failure.message)),
      (_) async {
        emit(ConversationActionSuccess('Conversation unarchived'));

        // Refresh to get updated list from backend
        add(RefreshConversationsEvent());
      },
    );
  }

  Future<void> _onDeleteConversation(
    DeleteConversationEvent event,
    Emitter<ConversationState> emit,
  ) async {
    final result = await deleteConversation(conversationId: event.conversationId);

    await result.fold(
      (failure) async => emit(ConversationError(failure.message)),
      (_) async {
        // Remove from current list immediately
        if (state is ConversationsLoaded) {
          final currentState = state as ConversationsLoaded;
          final updatedConversations = currentState.conversations
              .where((conv) => conv.id != event.conversationId)
              .toList();
          emit(ConversationsLoaded(updatedConversations));
        }
        emit(ConversationActionSuccess('Conversation deleted'));

        // Refresh to get updated list from backend
        add(RefreshConversationsEvent());
      },
    );
  }

  Future<void> _onFavoriteConversation(
    FavoriteConversationEvent event,
    Emitter<ConversationState> emit,
  ) async {
    final result = await favoriteConversation(conversationId: event.conversationId);

    await result.fold(
      (failure) async => emit(ConversationError(failure.message)),
      (_) async {
        // Update conversation in current list
        if (state is ConversationsLoaded) {
          final currentState = state as ConversationsLoaded;
          final updatedConversations = currentState.conversations.map((conv) {
            if (conv.id == event.conversationId) {
              return conv.copyWith(isFavorite: true);
            }
            return conv;
          }).toList();
          emit(ConversationsLoaded(updatedConversations));
        }
        emit(ConversationActionSuccess('Added to favorites'));

        // Refresh to get updated list from backend
        add(RefreshConversationsEvent());
      },
    );
  }

  Future<void> _onUnfavoriteConversation(
    UnfavoriteConversationEvent event,
    Emitter<ConversationState> emit,
  ) async {
    final result = await unfavoriteConversation(conversationId: event.conversationId);

    await result.fold(
      (failure) async => emit(ConversationError(failure.message)),
      (_) async {
        // Update conversation in current list
        if (state is ConversationsLoaded) {
          final currentState = state as ConversationsLoaded;
          final updatedConversations = currentState.conversations.map((conv) {
            if (conv.id == event.conversationId) {
              return conv.copyWith(isFavorite: false);
            }
            return conv;
          }).toList();
          emit(ConversationsLoaded(updatedConversations));
        }
        emit(ConversationActionSuccess('Removed from favorites'));

        // Refresh to get updated list from backend
        add(RefreshConversationsEvent());
      },
    );
  }

  @override
  Future<void> close() {
    _wsEventSubscription?.cancel();
    return super.close();
  }
}
