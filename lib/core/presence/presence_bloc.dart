import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../websocket/websocket_client.dart';
import '../websocket/websocket_event.dart';
import 'presence_event.dart';
import 'presence_state.dart';

/// Presence BLoC for tracking user online/offline status
@injectable
class PresenceBloc extends Bloc<PresenceEvent, PresenceState> {
  final WebSocketClient webSocketClient;

  // WebSocket event subscription
  StreamSubscription<WebSocketEvent>? _wsEventSubscription;

  PresenceBloc({
    required this.webSocketClient,
  }) : super(const PresenceInitial()) {
    on<UserOnlineEvent>(_onUserOnline);
    on<UserOfflineEvent>(_onUserOffline);
    on<UserAwayEvent>(_onUserAway);
    on<GetUserPresenceEvent>(_onGetUserPresence);

    // Listen to WebSocket events
    _listenToWebSocketEvents();
  }

  /// Listen to WebSocket presence events
  void _listenToWebSocketEvents() {
    _wsEventSubscription = webSocketClient.eventStream.listen((event) {
      try {
        print('👁️ PresenceBloc: Received WS event: ${event.type}');

        switch (event.type) {
          case WebSocketEventType.userOnline:
            _handleUserOnline(event.payload);
            break;

          case WebSocketEventType.userOffline:
            _handleUserOffline(event.payload);
            break;

          default:
          // Ignore other events
            break;
        }
      } catch (e, stackTrace) {
        print('❌ PresenceBloc: Error handling WebSocket event: $e');
        print('Stack trace: $stackTrace');
      }
    });
  }

  /// Handle user online from WebSocket
  void _handleUserOnline(Map<String, dynamic> payload) {
    try {
      final presencePayload = PresencePayload.fromJson(payload);
      add(UserOnlineEvent(
        userId: presencePayload.userId,
        timestamp: presencePayload.timestamp,
      ));
    } catch (e) {
      print('❌ Error parsing user online payload: $e');
    }
  }

  /// Handle user offline from WebSocket
  void _handleUserOffline(Map<String, dynamic> payload) {
    try {
      final presencePayload = PresencePayload.fromJson(payload);
      add(UserOfflineEvent(
        userId: presencePayload.userId,
        timestamp: presencePayload.timestamp,
      ));
    } catch (e) {
      print('❌ Error parsing user offline payload: $e');
    }
  }

  /// Handle user went online
  Future<void> _onUserOnline(
    UserOnlineEvent event,
    Emitter<PresenceState> emit,
  ) async {
    print('✅ PresenceBloc: User ${event.userId} is now online');

    if (state is! PresenceLoaded) {
      emit(PresenceLoaded(
        userPresences: {
          event.userId: UserPresence(
            userId: event.userId,
            status: UserPresenceStatus.online,
            lastSeen: event.timestamp,
          ),
        },
      ));
      return;
    }

    final currentState = state as PresenceLoaded;
    final updatedPresences = Map<String, UserPresence>.from(
      currentState.userPresences,
    );

    updatedPresences[event.userId] = UserPresence(
      userId: event.userId,
      status: UserPresenceStatus.online,
      lastSeen: event.timestamp,
    );

    emit(PresenceLoaded(userPresences: updatedPresences));
  }

  /// Handle user went offline
  Future<void> _onUserOffline(
    UserOfflineEvent event,
    Emitter<PresenceState> emit,
  ) async {
    print('🔴 PresenceBloc: User ${event.userId} is now offline');

    if (state is! PresenceLoaded) {
      emit(PresenceLoaded(
        userPresences: {
          event.userId: UserPresence(
            userId: event.userId,
            status: UserPresenceStatus.offline,
            lastSeen: event.timestamp,
          ),
        },
      ));
      return;
    }

    final currentState = state as PresenceLoaded;
    final updatedPresences = Map<String, UserPresence>.from(
      currentState.userPresences,
    );

    updatedPresences[event.userId] = UserPresence(
      userId: event.userId,
      status: UserPresenceStatus.offline,
      lastSeen: event.timestamp,
    );

    emit(PresenceLoaded(userPresences: updatedPresences));
  }

  /// Handle user went away
  Future<void> _onUserAway(
    UserAwayEvent event,
    Emitter<PresenceState> emit,
  ) async {
    print('🟡 PresenceBloc: User ${event.userId} is now away');

    if (state is! PresenceLoaded) {
      emit(PresenceLoaded(
        userPresences: {
          event.userId: UserPresence(
            userId: event.userId,
            status: UserPresenceStatus.away,
            lastSeen: event.timestamp,
          ),
        },
      ));
      return;
    }

    final currentState = state as PresenceLoaded;
    final updatedPresences = Map<String, UserPresence>.from(
      currentState.userPresences,
    );

    updatedPresences[event.userId] = UserPresence(
      userId: event.userId,
      status: UserPresenceStatus.away,
      lastSeen: event.timestamp,
    );

    emit(PresenceLoaded(userPresences: updatedPresences));
  }

  /// Get user presence
  Future<void> _onGetUserPresence(
    GetUserPresenceEvent event,
    Emitter<PresenceState> emit,
  ) async {
    // This would typically fetch from API if not in cache
    // For now, we only track presence from WebSocket events
  }

  @override
  Future<void> close() {
    _wsEventSubscription?.cancel();
    return super.close();
  }
}
