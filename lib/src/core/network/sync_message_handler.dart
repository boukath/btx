import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/core/auth/models/user.dart';
import 'package:boitex_pos/src/core/auth/providers/user_provider.dart';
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
        final usersData = payload['users'] as List?;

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

        if (usersData != null) {
          container.read(userProvider.notifier).setUsers(
            usersData.map((u) => User.fromMap(u)).toList()
          );
        }

        ordersData.forEach((tableIdStr, orderMap) {
          final tableId = int.parse(tableIdStr);
          container.read(orderProvider.notifier).setOrder(tableId, Order.fromMap(orderMap));
        });
        break;

      case 'menu_updated':
        final menuData = payload as List;
        container.read(menuProvider.notifier).setMenu(
          menuData.map((m) => MenuItem.fromMap(m)).toList()
        );
        break;

      case 'table_updated':
        final tableId = payload['id'];
        final statusStr = payload['status'];
        final guestName = payload['guestName'];
        final status = TableStatus.values.firstWhere((e) => e.name == statusStr);
        container.read(tableProvider.notifier).updateStatus(tableId, status, guestName: guestName);
        break;

      case 'order_updated':
      case 'item_ready':
      case 'item_served':
        final tableId = payload['tableId'];
        final orderData = payload['order'];
        if (orderData != null) {
          container.read(orderProvider.notifier).setOrder(tableId, Order.fromMap(orderData));
        }
        break;

      case 'customer_order_confirmed':
        final tableId = payload['tableId'];
        container.read(orderProvider.notifier).confirmCustomerOrders(tableId);
        container.read(tableProvider.notifier).setPendingCustomerOrder(tableId, false);
        break;

      case 'users_updated':
        final usersData = payload as List;
        container.read(userProvider.notifier).setUsers(
          usersData.map((u) => User.fromMap(u)).toList()
        );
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
        final users = container.read(userProvider);

        final syncMsg = {
          'type': 'full_sync',
          'payload': {
            'tables': tables.map((t) => t.toMap()).toList(),
            'orders': orders.map((k, v) => MapEntry(k.toString(), v.toMap())),
            'menu': menu.map((m) => m.toMap()).toList(),
            'users': users.map((u) => u.toMap()).toList(),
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
          choices: (payload['choices'] as List?)?.map((c) => ModifierChoice.fromMap(c)).toList() ?? [],
          notes: payload['notes'],
        );
        
        final updatedOrder = container.read(orderProvider)[tableId];
        broadcast({
          'type': 'order_updated',
          'payload': {'tableId': tableId, 'order': updatedOrder?.toMap()}
        });
        break;

      case 'order_fire':
        final tableId = payload['tableId'];
        container.read(orderProvider.notifier).fireAllItems(tableId);
        final updatedOrder = container.read(orderProvider)[tableId];
        broadcast({
          'type': 'order_updated',
          'payload': {'tableId': tableId, 'order': updatedOrder?.toMap()}
        });
        break;

      case 'order_ready':
        final tableId = payload['tableId'];
        container.read(orderProvider.notifier).markAllReady(tableId);
        final updatedOrder = container.read(orderProvider)[tableId];
        broadcast({
          'type': 'order_updated',
          'payload': {'tableId': tableId, 'order': updatedOrder?.toMap()}
        });
        break;

      case 'order_served':
        final tableId = payload['tableId'];
        container.read(orderProvider.notifier).markAllServed(tableId);
        final updatedOrder = container.read(orderProvider)[tableId];
        broadcast({
          'type': 'order_updated',
          'payload': {'tableId': tableId, 'order': updatedOrder?.toMap()}
        });
        break;

      case 'item_ready':
        final tableId = payload['tableId'];
        final itemIndex = payload['itemIndex'];
        container.read(orderProvider.notifier).markItemReady(tableId, itemIndex);
        final updatedOrder = container.read(orderProvider)[tableId];
        broadcast({
          'type': 'item_ready',
          'payload': {
            'tableId': tableId,
            'itemIndex': itemIndex,
            'itemName': payload['itemName'],
            'order': updatedOrder?.toMap()
          }
        });
        break;

      case 'item_served':
        final tableId = payload['tableId'];
        final itemIndex = payload['itemIndex'];
        container.read(orderProvider.notifier).markItemServed(tableId, itemIndex);
        final updatedOrder = container.read(orderProvider)[tableId];
        broadcast({
          'type': 'item_served',
          'payload': {
            'tableId': tableId,
            'itemIndex': itemIndex,
            'order': updatedOrder?.toMap()
          }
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
