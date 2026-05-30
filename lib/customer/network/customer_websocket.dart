import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';

class CustomerWebSocketState {
  final bool isConnected;
  final List<MenuItem> menu;
  final Order? order;

  CustomerWebSocketState({
    this.isConnected = false,
    this.menu = const [],
    this.order,
  });

  CustomerWebSocketState copyWith({
    bool? isConnected,
    List<MenuItem>? menu,
    Order? order,
  }) {
    return CustomerWebSocketState(
      isConnected: isConnected ?? this.isConnected,
      menu: menu ?? this.menu,
      order: order ?? this.order,
    );
  }
}

class CustomerWebSocketNotifier extends StateNotifier<CustomerWebSocketState> {
  html.WebSocket? _socket;
  final int tableId;

  CustomerWebSocketNotifier(this.tableId) : super(CustomerWebSocketState()) {
    _connect();
  }

  void _connect() {
    final host = html.window.location.hostname;
    final url = 'ws://DZDhost:8080/ws';
    
    _socket = html.WebSocket(url);
    
    _socket!.onOpen.listen((_) {
      state = state.copyWith(isConnected: true);
      send({'type': 'customer_connect', 'payload': {'tableId': tableId}});
    });

    _socket!.onMessage.listen((e) {
      final msg = jsonDecode(e.data);
      _handleMessage(msg);
    });

    _socket!.onClose.listen((_) {
      state = state.copyWith(isConnected: false);
      Future.delayed(const Duration(seconds: 3), () => _connect());
    });
  }

  void _handleMessage(Map<String, dynamic> msg) {
    final type = msg['type'];
    final payload = msg['payload'];

    switch (type) {
      case 'customer_sync':
        state = state.copyWith(
          menu: (payload['menu'] as List).map((m) => MenuItem.fromMap(m)).toList(),
          order: payload['order'] != null ? Order.fromMap(payload['order']) : null,
        );
        break;
      case 'order_updated':
        if (payload['tableId'] == tableId) {
          state = state.copyWith(
            order: payload['order'] != null ? Order.fromMap(payload['order']) : null,
          );
        }
        break;
      case 'customer_order_confirmed':
        // Handle confirmation
        break;
    }
  }

  void send(Map<String, dynamic> message) {
    if (state.isConnected) {
      _socket!.send(jsonEncode(message));
    }
  }

  void placeOrder(List<OrderItem> items) {
    send({
      'type': 'customer_order',
      'payload': {
        'tableId': tableId,
        'items': items.map((i) => {
          'menuItemId': i.item.id,
          'quantity': i.quantity,
          'modifierChoices': i.modifierChoices.map((c) => c.toMap()).toList(),
          'course': i.course.name,
          'notes': i.notes,
        }).toList(),
      }
    });
  }
}

final customerWsProvider = StateNotifierProvider.family<CustomerWebSocketNotifier, CustomerWebSocketState, int>((ref, tableId) {
  return CustomerWebSocketNotifier(tableId);
});
