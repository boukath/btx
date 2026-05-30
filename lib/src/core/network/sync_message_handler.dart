import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/menu/providers/menu_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';

class SyncMessageHandler {
  static void handleMessageFromServer(ProviderContainer container, Map<String, dynamic> msg) {
    final type = msg['type'];
    final payload = msg['payload'];

    switch (type) {
      case 'full_sync':
        final tablesData = payload['tables'] as List;
        final ordersData = payload['orders'] as Map<String, dynamic>;
        final menuData = payload['menu'] as List;

        container.read(tableProvider.notifier).setTables(
          tablesData.map((t) => TableModel(
            id: t['id'],
            number: t['number'],
            seats: t['seats'],
            status: TableStatus.values.firstWhere((e) => e.name == t['status']),
            x: (t['x'] as num).toDouble(),
            y: (t['y'] as num).toDouble(),
            seatedAt: t['seatedAt'] != null ? DateTime.parse(t['seatedAt']) : null,
            serverName: t['serverName'],
            guestName: t['guestName'],
          )).toList()
        );

        container.read(menuProvider.notifier).setMenu(
          menuData.map((m) => MenuItem.fromMap(m)).toList()
        );

        ordersData.forEach((tableIdStr, orderMap) {
          final tableId = int.parse(tableIdStr);
          container.read(orderProvider.notifier).setOrder(tableId, Order.fromMap(orderMap));
        });
        break;

      case 'table_updated':
        final tableId = payload['id'];
        final statusStr = payload['status'];
        final guestName = payload['guestName'];
        final status = TableStatus.values.firstWhere((e) => e.name == statusStr);
        container.read(tableProvider.notifier).updateStatus(tableId, status, guestName: guestName);
        break;

      case 'order_updated':
        final tableId = payload['tableId'];
        final orderData = payload['order'];
        if (orderData != null) {
          container.read(orderProvider.notifier).setOrder(tableId, Order.fromMap(orderData));
        }
        break;

      case 'order_fired':
        final tableId = payload['tableId'];
        final courseName = payload['course'];
        final course = Course.values.firstWhere((e) => e.name == courseName);
        container.read(orderProvider.notifier).fireCourse(tableId, course);
        break;

      case 'customer_order_confirmed':
        final tableId = payload['tableId'];
        container.read(orderProvider.notifier).confirmCustomerOrders(tableId);
        container.read(tableProvider.notifier).setPendingCustomerOrder(tableId, false);
        break;
    }
  }

  static void handleMessageFromClient(ProviderContainer container, WebSocket sender, Map<String, dynamic> msg, Function(Map<String, dynamic>) broadcast, Function(WebSocket, Map<String, dynamic>) sendTo) {
    final type = msg['type'];
    final payload = msg['payload'];

    switch (type) {
      case 'request_full_sync':
        final tables = container.read(tableProvider);
        final orders = container.read(orderProvider);
        final menu = container.read(menuProvider);

        final syncMsg = {
          'type': 'full_sync',
          'payload': {
            'tables': tables.map((t) => t.toMap()).toList(),
            'orders': orders.map((k, v) => MapEntry(k.toString(), v.toMap())),
            'menu': menu.map((m) => m.toMap()).toList(),
          }
        };
        sendTo(sender, syncMsg);
        break;

      case 'table_status_update':
        final statusStr = payload['status'];
        final guestName = payload['guestName'];
        final status = TableStatus.values.firstWhere((e) => e.name == statusStr);
        container.read(tableProvider.notifier).updateStatus(payload['id'], status, guestName: guestName);
        broadcast({
          'type': 'table_updated',
          'payload': payload
        });
        break;

      case 'order_add_item':
        final tableId = payload['tableId'];
        final itemId = payload['itemId'];
        final menuItems = container.read(menuProvider);
        final menuItem = menuItems.firstWhere((i) => i.id == itemId);
        
        container.read(orderProvider.notifier).addItemWithModifiers(
          tableId, 
          menuItem, 
          Course.values.firstWhere((c) => c.name == payload['course']),
          choices: (payload['choices'] as List?)?.map((c) => ModifierChoice.fromMap(c)).toList() ?? [],
          notes: payload['notes'],
        );
        
        final updatedOrder = container.read(orderProvider)[tableId];
        broadcast({
          'type': 'order_updated',
          'payload': {'tableId': tableId, 'order': updatedOrder?.toMap()}
        });
        break;

      case 'order_fire_course':
        final tableId = payload['tableId'];
        final courseName = payload['course'];
        final course = Course.values.firstWhere((e) => e.name == courseName);
        container.read(orderProvider.notifier).fireCourse(tableId, course);
        broadcast({
          'type': 'order_fired',
          'payload': payload
        });
        break;

      case 'payment_request':
        // Handle payment request (e.g. notify cashier)
        break;

      case 'customer_connect':
        final tableId = payload['tableId'];
        // In a real app, we'd register this socket in WebSocketServer
        // Here we just send back the initial sync data for that customer
        final menu = container.read(menuProvider);
        final order = container.read(orderProvider)[tableId];
        
        sendTo(sender, {
          'type': 'customer_sync',
          'payload': {
            'menu': menu.map((m) => m.toMap()).toList(),
            'order': order?.toMap(),
          }
        });
        break;

      case 'customer_order':
        final tableId = payload['tableId'];
        final items = payload['items'] as List;
        final menuItems = container.read(menuProvider);

        for (var itemData in items) {
          final menuItem = menuItems.firstWhere((i) => i.id == itemData['menuItemId']);
          final choices = (itemData['modifierChoices'] as List?)
              ?.map((c) => ModifierChoice.fromMap(c))
              .toList() ?? [];
          
          container.read(orderProvider.notifier).addItemWithModifiers(
            tableId,
            menuItem,
            Course.values.firstWhere((c) => c.name == (itemData['course'] ?? 'main')),
            choices: choices,
            notes: itemData['notes'],
            isCustomerOrder: true,
          );
        }

        container.read(tableProvider.notifier).setPendingCustomerOrder(tableId, true);

        final updatedOrder = container.read(orderProvider)[tableId];
        broadcast({
          'type': 'order_updated',
          'payload': {'tableId': tableId, 'order': updatedOrder?.toMap()}
        });
        broadcast({
          'type': 'table_updated',
          'payload': {'id': tableId, 'hasPendingCustomerOrder': true}
        });
        break;
    }
  }
}
