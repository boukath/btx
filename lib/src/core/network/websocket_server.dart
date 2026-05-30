import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

class WebSocketServer {
  HttpServer? _server;
  final List<WebSocket> _clients = [];
  final Map<int, List<WebSocket>> _customerClients = {}; // tableId -> List<WebSocket>
  final Function(WebSocket, Map<String, dynamic>) onMessage;

  WebSocketServer({required this.onMessage});

  Future<String?> start(int port) async {
    try {
      // Bind to any IPv4 address (0.0.0.0) to accept connections from local network
      _server = await HttpServer.bind(InternetAddress.anyIPv4, port);
      debugPrint('Server started on port $port');

      _server!.listen((HttpRequest request) async {
        if (request.uri.path == '/ws') {
          WebSocket socket = await WebSocketTransformer.upgrade(request);
          _clients.add(socket);
          debugPrint('Client connected. Total clients: ${_clients.length}');

          socket.listen(
            (data) {
              try {
                final Map<String, dynamic> message = jsonDecode(data);
                onMessage(socket, message);
              } catch (e) {
                debugPrint('Error decoding message: $e');
              }
            },
            onDone: () {
              _clients.remove(socket);
              debugPrint('Client disconnected. Total clients: ${_clients.length}');
            },
            onError: (e) {
              _clients.remove(socket);
              debugPrint('Socket error: $e');
            },
          );
        } else {
          request.response.statusCode = HttpStatus.notFound;
          request.response.close();
        }
      });

      return await getLocalIp();
    } catch (e) {
      debugPrint('Error starting server: $e');
      return null;
    }
  }

  static Future<String> getLocalIp() async {
    try {
      final interfaces = await NetworkInterface.list();
      for (var interface in interfaces) {
        for (var addr in interface.addresses) {
          // Look for a non-loopback IPv4 address
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            return addr.address;
          }
        }
      }
    } catch (e) {
      debugPrint('Error detecting local IP: $e');
    }
    return '0.0.0.0';
  }

  void broadcast(Map<String, dynamic> message) {
    final encoded = jsonEncode(message);
    for (var client in _clients) {
      client.add(encoded);
    }
  }

  void registerCustomer(WebSocket socket, int tableId) {
    _customerClients.putIfAbsent(tableId, () => []).add(socket);
  }

  void broadcastToTable(int tableId, Map<String, dynamic> message) {
    final encoded = jsonEncode(message);
    final customers = _customerClients[tableId];
    if (customers != null) {
      for (var client in customers) {
        client.add(encoded);
      }
    }
  }

  void sendTo(WebSocket client, Map<String, dynamic> message) {
    client.add(jsonEncode(message));
  }

  Future<void> stop() async {
    for (var client in _clients) {
      await client.close();
    }
    _clients.clear();
    _customerClients.clear();
    await _server?.close();
    _server = null;
  }
}
