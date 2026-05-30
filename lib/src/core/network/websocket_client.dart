import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

enum ConnectionStatus { idle, connecting, connected, disconnected, error }

class WebSocketClient {
  WebSocket? _socket;
  final Function(Map<String, dynamic>) onMessage;
  final Function(ConnectionStatus, String?) onStatusChanged;

  WebSocketClient({required this.onMessage, required this.onStatusChanged});

  Future<bool> connect(String ip, int port) async {
    onStatusChanged(ConnectionStatus.connecting, null);
    try {
      final url = 'ws://$ip:$port/ws';
      _socket = await WebSocket.connect(url).timeout(const Duration(seconds: 10));
      debugPrint('Connected to server: $url');

      onStatusChanged(ConnectionStatus.connected, null);

      _socket!.listen(
        (data) {
          try {
            final Map<String, dynamic> message = jsonDecode(data);
            onMessage(message);
          } catch (e) {
            debugPrint('Error decoding message: $e');
          }
        },
        onDone: () {
          debugPrint('Disconnected from server');
          onStatusChanged(ConnectionStatus.disconnected, 'Connection closed by server');
        },
        onError: (e) {
          debugPrint('Socket error: $e');
          onStatusChanged(ConnectionStatus.error, 'Network error occurred: $e');
        },
        cancelOnError: true,
      );
      return true;
    } catch (e) {
      debugPrint('Connection failed: $e');
      String errorMsg = 'Failed to connect to $ip:$port.';
      if (e is SocketException) {
        errorMsg += ' Network unreachable or firewall blocking.';
      } else if (e is TimeoutException) {
        errorMsg += ' Connection timed out.';
      }
      onStatusChanged(ConnectionStatus.error, errorMsg);
      return false;
    }
  }

  void send(Map<String, dynamic> message) {
    if (_socket != null && _socket!.readyState == WebSocket.open) {
      _socket!.add(jsonEncode(message));
    }
  }

  Future<void> disconnect() async {
    await _socket?.close();
    _socket = null;
    onStatusChanged(ConnectionStatus.disconnected, null);
  }
}
