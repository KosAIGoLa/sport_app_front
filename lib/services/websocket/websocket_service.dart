import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;

/// Generic WebSocket client with auto-reconnect and typed message streams.
///
/// Usage:
/// ```dart
/// final ws = WebSocketService(url: 'wss://api.example.com/live/match/123');
/// ws.connect();
/// ws.messages.listen((json) => print(json));
/// ws.send({'action': 'subscribe', 'topic': 'score'});
/// ws.dispose();
/// ```
class WebSocketService {
  WebSocketService({
    required this.url,
    this.reconnectInterval = const Duration(seconds: 3),
    this.maxReconnectAttempts = 10,
  });

  final String url;
  final Duration reconnectInterval;
  final int maxReconnectAttempts;

  WebSocketChannel? _channel;
  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();
  final _pending = <String>[];

  int _reconnectAttempts = 0;
  bool _disposed = false;
  bool _wasConnected = false;

  /// Incoming decoded JSON messages.
  Stream<Map<String, dynamic>> get messages => _messageController.stream;

  /// Connection state changes: true = connected, false = disconnected.
  Stream<bool> get connectionChanges => _connectionController.stream;

  /// Whether the socket is currently connected.
  bool get isConnected => _channel != null && _wasConnected;

  void connect() {
    if (_disposed || _channel != null) return;
    _connectInternal();
  }

  void _connectInternal() {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(url));
      _channel!.stream.listen(_onMessage, onError: _onError, onDone: _onDone);
      _wasConnected = true;
      _reconnectAttempts = 0;
      _connectionController.add(true);
      _flushPending();
      if (kDebugMode) print('[WebSocket] connected: $url');
    } catch (e) {
      if (kDebugMode) print('[WebSocket] connect error: $e');
      _onError(e);
    }
  }

  void _onMessage(dynamic data) {
    try {
      final payload = jsonDecode(data as String) as Map<String, dynamic>;
      _messageController.add(payload);
    } catch (e) {
      if (kDebugMode) print('[WebSocket] decode error: $e');
    }
  }

  void _onError(Object error) {
    if (kDebugMode) print('[WebSocket] error: $error');
    _connectionController.add(false);
  }

  void _onDone() {
    _channel = null;
    _wasConnected = false;
    _connectionController.add(false);
    if (kDebugMode) print('[WebSocket] closed');
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_disposed || _reconnectAttempts >= maxReconnectAttempts) return;
    _reconnectAttempts++;
    if (kDebugMode) {
      print(
        '[WebSocket] reconnecting ($_reconnectAttempts/$maxReconnectAttempts) in ${reconnectInterval.inSeconds}s',
      );
    }
    Timer(reconnectInterval, _connectInternal);
  }

  void _flushPending() {
    while (_pending.isNotEmpty && _channel != null) {
      _channel!.sink.add(_pending.removeAt(0));
    }
  }

  /// Send a JSON payload. If not connected, queues it for the next reconnect.
  void send(Map<String, dynamic> payload) {
    final encoded = jsonEncode(payload);
    if (_channel != null && _wasConnected) {
      _channel!.sink.add(encoded);
    } else {
      _pending.add(encoded);
      if (_channel == null) connect();
    }
  }

  /// Manually close the connection and stop reconnecting.
  void disconnect() {
    _disposed = true;
    _channel?.sink.close(status.normalClosure);
    _channel = null;
    _wasConnected = false;
  }

  /// Dispose all resources. After this the service cannot be reused.
  void dispose() {
    disconnect();
    _messageController.close();
    _connectionController.close();
  }
}
