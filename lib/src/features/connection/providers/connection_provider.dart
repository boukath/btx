import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/core/network/websocket_server.dart';
import 'package:boitex_pos/src/core/network/websocket_client.dart';
import 'package:boitex_pos/src/core/network/sync_message_handler.dart';
import 'package:boitex_pos/src/core/network/http_server.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:path/path.dart' as p;

enum PosMode { main, client }

class PosConnectionState {
  final PosMode? mode;
  final String? serverIp;
  final int port;
  final bool isConnected;
  final String? deviceIp;
  final String? connectionError;
  final int customerWebPort;

  PosConnectionState({
    this.mode,
    this.serverIp,
    this.port = 8080,
    this.isConnected = false,
    this.deviceIp,
    this.connectionError,
    this.customerWebPort = 8081,
  });

  PosConnectionState copyWith({
    PosMode? mode,
    String? serverIp,
    int? port,
    bool? isConnected,
    String? deviceIp,
    String? connectionError,
    int? customerWebPort,
  }) {
    return PosConnectionState(
      mode: mode ?? this.mode,
      serverIp: serverIp ?? this.serverIp,
      port: port ?? this.port,
      isConnected: isConnected ?? this.isConnected,
      deviceIp: deviceIp ?? this.deviceIp,
      connectionError: connectionError, // Allow nulling out error
      customerWebPort: customerWebPort ?? this.customerWebPort,
    );
  }
}

class PosConnectionNotifier extends StateNotifier<PosConnectionState> {
  final Ref _ref;
  PosConnectionNotifier(this._ref) : super(PosConnectionState());

  WebSocketServer? _server;
  WebSocketClient? _client;
  CustomerWebServer? _webServer;

  void setClientMode() {
    state = state.copyWith(mode: PosMode.client, connectionError: null);
  }

  void startServer(int port) async {
    _server = WebSocketServer(
      onMessage: (socket, msg) {
        SyncMessageHandler.handleMessageFromClient(
          _ref.container, 
          socket, 
          msg, 
          (broadcastMsg) => broadcast(broadcastMsg),
          (client, responseMsg) => _server?.sendTo(client, responseMsg),
        );
      },
    );
    final ip = await _server!.start(port);

    // Start Customer Web Server
    // Use the directory where the app is running
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    final webBuildPath = Directory(p.join(exeDir, 'customer_web')).path;
    _webServer = CustomerWebServer(webBuildPath: webBuildPath);
    await _webServer!.start(state.customerWebPort);

    state = state.copyWith(
      mode: PosMode.main,
      port: port,
      isConnected: true,
      deviceIp: ip,
      connectionError: null,
    );
  }

  Future<bool> connectToServer(String ip, int port) async {
    _client = WebSocketClient(
      onMessage: (msg) {
        SyncMessageHandler.handleMessageFromServer(_ref.container, msg);
      },
      onStatusChanged: (status, error) {
        if (status == ConnectionStatus.connected) {
          state = state.copyWith(isConnected: true, connectionError: null);
        } else if (status == ConnectionStatus.disconnected || status == ConnectionStatus.error) {
          state = state.copyWith(isConnected: false, connectionError: error);
        }
      },
    );
    final success = await _client!.connect(ip, port);
    if (success) {
      state = state.copyWith(
        mode: PosMode.client,
        serverIp: ip,
        port: port,
        isConnected: true,
        connectionError: null,
      );
      // Automatically request full sync on connect
      sendToServer({'type': 'request_full_sync', 'payload': {}});
    }
    return success;
  }

  void broadcast(Map<String, dynamic> message) {
    _server?.broadcast(message);
  }

  void sendToServer(Map<String, dynamic> message) {
    _client?.send(message);
  }

  void disconnect() {
    _server?.stop();
    _client?.disconnect();
    _webServer?.stop();
    state = PosConnectionState();
  }
}

final connectionProvider = StateNotifierProvider<PosConnectionNotifier, PosConnectionState>((ref) {
  return PosConnectionNotifier(ref);
});
