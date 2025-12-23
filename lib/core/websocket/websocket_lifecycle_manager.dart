import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

import 'websocket_client.dart';

/// Manages WebSocket lifecycle based on app state
/// Disconnects when app goes to background, reconnects when app comes to foreground
@injectable
class WebSocketLifecycleManager with WidgetsBindingObserver {
  final WebSocketClient webSocketClient;

  String? _accessToken;
  bool _wasConnected = false;
  Timer? _reconnectTimer;

  WebSocketLifecycleManager({required this.webSocketClient});

  /// Initialize lifecycle management and connect WebSocket
  void initialize(String accessToken) {
    _accessToken = accessToken;
    WidgetsBinding.instance.addObserver(this);
    print('🔄 WebSocketLifecycleManager: Initialized');

    // Connect immediately if app is in foreground
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed ||
        WidgetsBinding.instance.lifecycleState == null) {
      print(
        '🔌 WebSocketLifecycleManager: App is in foreground, connecting...',
      );
      webSocketClient.connect(accessToken);
      _wasConnected = true;
    }
  }

  /// Dispose and clean up
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _reconnectTimer?.cancel();
    print('🔄 WebSocketLifecycleManager: Disposed');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    print(
      '🔄 WebSocketLifecycleManager: App lifecycle state changed to $state',
    );

    switch (state) {
      case AppLifecycleState.resumed:
        // App came to foreground
        _handleResumed();
        break;

      case AppLifecycleState.inactive:
        // App is transitioning (e.g., phone call, app switcher)
        // Don't disconnect yet, wait for paused
        print('🔄 WebSocketLifecycleManager: App inactive (transitioning)');
        break;

      case AppLifecycleState.paused:
        // App went to background
        _handlePaused();
        break;

      case AppLifecycleState.detached:
        // App is about to be terminated
        _handleDetached();
        break;

      case AppLifecycleState.hidden:
        // App is hidden (Android only)
        print('🔄 WebSocketLifecycleManager: App hidden');
        break;
    }
  }

  /// Handle app resumed (came to foreground)
  void _handleResumed() {
    print('✅ WebSocketLifecycleManager: App resumed, reconnecting WebSocket');

    _reconnectTimer?.cancel();

    // Reconnect if we have a token and was previously connected
    if (_accessToken != null &&
        (_wasConnected || !webSocketClient.isConnected)) {
      // Delay reconnection slightly to let the app settle
      _reconnectTimer = Timer(const Duration(milliseconds: 500), () {
        if (_accessToken != null) {
          webSocketClient.connect(_accessToken!);
          _wasConnected = true;
        }
      });
    }
  }

  /// Handle app paused (went to background)
  void _handlePaused() {
    print('🔴 WebSocketLifecycleManager: App paused, disconnecting WebSocket');

    _reconnectTimer?.cancel();

    // Remember if we were connected
    _wasConnected = webSocketClient.isConnected;

    // Disconnect to save battery and resources
    if (webSocketClient.isConnected) {
      webSocketClient.disconnect();
    }
  }

  /// Handle app detached (being terminated)
  void _handleDetached() {
    print('🔴 WebSocketLifecycleManager: App detached, cleaning up WebSocket');

    _reconnectTimer?.cancel();
    _wasConnected = false;

    // Ensure WebSocket is disconnected
    if (webSocketClient.isConnected) {
      webSocketClient.disconnect();
    }
  }

  /// Update access token (e.g., after token refresh)
  void updateAccessToken(String accessToken) {
    _accessToken = accessToken;

    // Reconnect if currently connected
    if (webSocketClient.isConnected) {
      print('🔄 WebSocketLifecycleManager: Reconnecting with new token');
      webSocketClient.disconnect().then((_) {
        webSocketClient.connect(accessToken);
      });
    }
  }

  /// Force reconnect
  Future<void> forceReconnect() async {
    if (_accessToken == null) {
      print('⚠️ WebSocketLifecycleManager: Cannot reconnect, no access token');
      return;
    }

    print('🔄 WebSocketLifecycleManager: Force reconnecting');
    await webSocketClient.disconnect();
    await webSocketClient.connect(_accessToken!);
    _wasConnected = true;
  }
}
