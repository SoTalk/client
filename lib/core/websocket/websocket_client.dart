import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;

import '../constants/api_constants.dart';
import '../constants/storage_keys.dart';
import 'websocket_event.dart';

/// WebSocket client for real-time communication
/// Provides a stream-based API for BLoCs to listen to events
class WebSocketClient {
  final FlutterSecureStorage _secureStorage;
  final Dio _dio;

  WebSocketChannel? _channel;
  StreamSubscription? _channelSubscription;
  Timer? _pingTimer;
  Timer? _reconnectTimer;

  String? _accessToken;
  bool _isConnected = false;
  bool _isConnecting = false;
  bool _shouldReconnect = true;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 5;
  static const Duration _reconnectDelay = Duration(seconds: 3);
  static const Duration _pingInterval = Duration(seconds: 30);

  WebSocketClient({
    required FlutterSecureStorage secureStorage,
    required Dio dio,
  })  : _secureStorage = secureStorage,
        _dio = dio;

  // Queue for messages when offline
  final List<ClientMessage> _offlineQueue = [];

  // Stream controllers for different event types
  final _eventStreamController = StreamController<WebSocketEvent>.broadcast();
  final _connectionStateController = StreamController<bool>.broadcast();

  /// Stream of all WebSocket events
  Stream<WebSocketEvent> get eventStream => _eventStreamController.stream;

  /// Stream of connection state changes
  Stream<bool> get connectionState => _connectionStateController.stream;

  /// Check if WebSocket is connected
  bool get isConnected => _isConnected;

  /// Connect to WebSocket server with JWT token
  Future<void> connect(String accessToken) async {
    if (_isConnecting || _isConnected) {
      print('🔌 WebSocket: Already connected or connecting');
      return;
    }

    _isConnecting = true;
    _accessToken = accessToken;
    _shouldReconnect = true;

    try {
      print('🔌 WebSocket: Connecting to ${ApiConstants.wsUrl}');

      // Build WebSocket URL
      // Backend expects JWT token in Authorization header
      final wsUrl = Uri.parse(ApiConstants.wsUrl);

      // Create WebSocket connection with Authorization header
      _channel = IOWebSocketChannel.connect(
        wsUrl,
        headers: {
          'Authorization': 'Bearer $accessToken',
        },
      );

      // Wait for connection to establish
      await _channel!.ready;

      print('✅ WebSocket: Connected successfully');
      _isConnected = true;
      _isConnecting = false;
      _reconnectAttempts = 0;
      _connectionStateController.add(true);

      // Start listening to messages
      _listenToMessages();

      // Start ping timer to keep connection alive
      _startPingTimer();

      // Process offline queue
      _processOfflineQueue();
    } catch (e) {
      print('❌ WebSocket: Connection failed: $e');
      _isConnecting = false;
      _isConnected = false;
      _connectionStateController.add(false);

      // Attempt to reconnect
      if (_shouldReconnect && _reconnectAttempts < _maxReconnectAttempts) {
        _scheduleReconnect();
      }
    }
  }

  /// Listen to incoming WebSocket messages
  void _listenToMessages() {
    _channelSubscription?.cancel();
    _channelSubscription = _channel!.stream.listen(
      (message) {
        try {
          print('📥 WebSocket: Received message: $message');

          // Parse JSON message
          final json = jsonDecode(message as String) as Map<String, dynamic>;

          // Create WebSocket event
          final event = WebSocketEvent.fromJson(json);

          // Handle pong response
          if (event.type == WebSocketEventType.pong) {
            print('🏓 WebSocket: Received pong');
            return;
          }

          // Emit all events to stream (BLoCs will handle them)
          _eventStreamController.add(event);
          print('✅ WebSocket: Event ${event.type} emitted to stream');
        } catch (e, stackTrace) {
          print('❌ WebSocket: Error parsing message: $e');
          print('Stack trace: $stackTrace');
        }
      },
      onError: (error) {
        print('❌ WebSocket: Stream error: $error');
        _handleDisconnection();
      },
      onDone: () {
        print('🔌 WebSocket: Connection closed');
        _handleDisconnection();
      },
      cancelOnError: false,
    );
  }

  /// Handle disconnection and attempt reconnect
  Future<void> _handleDisconnection() async {
    _isConnected = false;
    _connectionStateController.add(false);
    _pingTimer?.cancel();

    if (_shouldReconnect && _reconnectAttempts < _maxReconnectAttempts) {
      // Try to refresh token before reconnecting
      print('🔄 WebSocket: Attempting to refresh token before reconnect...');
      final freshToken = await _refreshAndGetToken();

      if (freshToken != null) {
        print('✅ WebSocket: Token refreshed successfully');
        _accessToken = freshToken;
        _scheduleReconnect();
      } else {
        print('⚠️ WebSocket: Token refresh failed, trying with existing token');
        _scheduleReconnect();
      }
    } else {
      print('⚠️ WebSocket: Max reconnect attempts reached');
    }
  }

  /// Refresh token and return new access token
  Future<String?> _refreshAndGetToken() async {
    try {
      final refreshToken = await _secureStorage.read(
        key: StorageKeys.refreshToken,
      );

      if (refreshToken == null || refreshToken.isEmpty) {
        print('❌ WebSocket: No refresh token available');
        return null;
      }

      print('🔄 WebSocket: Refreshing access token...');
      final response = await _dio.post(
        ApiConstants.authRefresh,
        data: {'refresh_token': refreshToken},
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final newToken = response.data['access_token'] as String;
        await _secureStorage.write(
          key: StorageKeys.accessToken,
          value: newToken,
        );
        print('✅ WebSocket: Access token refreshed');
        return newToken;
      }
    } catch (e) {
      print('❌ WebSocket: Token refresh failed: $e');
    }
    return null;
  }

  /// Schedule reconnection attempt
  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    _reconnectAttempts++;

    print(
      '🔄 WebSocket: Scheduling reconnect attempt $_reconnectAttempts/$_maxReconnectAttempts in ${_reconnectDelay.inSeconds}s',
    );

    _reconnectTimer = Timer(_reconnectDelay, () {
      if (_accessToken != null && _shouldReconnect) {
        print('🔄 WebSocket: Attempting to reconnect...');
        connect(_accessToken!);
      }
    });
  }

  /// Start ping timer to keep connection alive
  void _startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(_pingInterval, (timer) {
      if (_isConnected) {
        _sendPing();
      }
    });
  }

  /// Send ping to keep connection alive
  void _sendPing() {
    try {
      final clientMessage = ClientMessage(
        type: ClientMessageType.ping,
        payload: {},
      );
      _channel?.sink.add(clientMessage.toJson());
      print('🏓 WebSocket: Sent ping');
    } catch (e) {
      print('❌ WebSocket: Error sending ping: $e');
    }
  }

  /// Send typing indicator
  void sendTypingStart(String conversationId) {
    _send(
      ClientMessage(
        type: ClientMessageType.typing,
        payload: {'conversation_id': conversationId},
      ),
    );
  }

  /// Send typing stop
  void sendTypingStop(String conversationId) {
    _send(
      ClientMessage(
        type: ClientMessageType.stopTyping,
        payload: {'conversation_id': conversationId},
      ),
    );
  }

  /// Send message delivered acknowledgment
  void sendMessageDelivered(String messageId, String conversationId) {
    _send(
      ClientMessage(
        type: ClientMessageType.messageDelivered,
        payload: {
          'message_id': messageId,
          'conversation_id': conversationId,
        },
      ),
    );
  }

  /// Send message read acknowledgment
  void sendMessageRead(List<String> messageIds, String conversationId) {
    _send(
      ClientMessage(
        type: ClientMessageType.messageRead,
        payload: {
          'message_id': messageIds.first,
          'conversation_id': conversationId,
        },
      ),
    );
  }

  /// Send a WebSocket message (fire-and-forget)
  void _send(ClientMessage clientMessage) {
    // If not connected, queue for later
    if (!_isConnected) {
      print('📦 WebSocket: Offline, queuing message: ${clientMessage.type}');
      _offlineQueue.add(clientMessage);
      return;
    }

    try {
      // Send message directly (no ACK tracking)
      _channel?.sink.add(clientMessage.toJson());
      print('📤 WebSocket: Sent ${clientMessage.type}');
    } catch (e) {
      print('❌ WebSocket: Error sending message: $e');
    }
  }

  /// Process offline queue when reconnected
  void _processOfflineQueue() {
    if (_offlineQueue.isEmpty) return;

    print('📦 WebSocket: Processing ${_offlineQueue.length} queued messages');

    final queue = List<ClientMessage>.from(_offlineQueue);
    _offlineQueue.clear();

    for (final message in queue) {
      _send(message);
    }
  }

  /// Disconnect from WebSocket server
  Future<void> disconnect() async {
    print('🔌 WebSocket: Disconnecting...');

    _shouldReconnect = false;
    _reconnectTimer?.cancel();
    _pingTimer?.cancel();

    try {
      await _channelSubscription?.cancel();
      // Use 1000 (normal closure) instead of 1001 (goingAway) for compatibility
      await _channel?.sink.close(1000);
      _isConnected = false;
      _connectionStateController.add(false);
      print('✅ WebSocket: Disconnected successfully');
    } catch (e) {
      print('❌ WebSocket: Error during disconnect: $e');
    }

    _channel = null;
    _channelSubscription = null;
    _accessToken = null;
  }

  /// Dispose and clean up resources
  Future<void> dispose() async {
    await disconnect();
    _offlineQueue.clear();
    await _eventStreamController.close();
    await _connectionStateController.close();
  }
}
