import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';

class SyncService {
  static void updateTableStatus(WidgetRef ref, int tableId, TableStatus status, {String? guestName}) {
    final PosConnectionState connectionState = ref.read(connectionProvider);
    final PosConnectionNotifier connectionNotifier = ref.read(connectionProvider.notifier);
    
    if (connectionState.mode == PosMode.main) {
      ref.read(tableProvider.notifier).updateStatus(tableId, status, guestName: guestName);
      connectionNotifier.broadcast({
        'type': 'table_updated',
        'payload': {'id': tableId, 'status': status.name, 'guestName': guestName}
      });
    } else {
      connectionNotifier.sendToServer({
        'type': 'table_status_update',
        'payload': {'id': tableId, 'status': status.name, 'guestName': guestName}
      });
    }
  }

  static void addItemToOrder(
    WidgetRef ref,
    int tableId,
    MenuItem item, {
    List<ModifierChoice> choices = const [],
    String? notes,
  }) {
    final PosConnectionState connectionState = ref.read(connectionProvider);
    final PosConnectionNotifier connectionNotifier = ref.read(connectionProvider.notifier);

    if (connectionState.mode == PosMode.main) {
      ref.read(orderProvider.notifier).addItemWithModifiers(
        tableId, item, choices: choices, notes: notes
      );
      final order = ref.read(orderProvider)[tableId];
      if (order != null) {
        connectionNotifier.broadcast({
          'type': 'order_updated',
          'payload': {'tableId': tableId, 'order': order.toMap()}
        });
      }
    } else {
      connectionNotifier.sendToServer({
        'type': 'order_add_item',
        'payload': {
          'tableId': tableId,
          'itemId': item.id,
          'choices': choices.map((c) => c.toMap()).toList(),
          'notes': notes,
        }
      });
    }
  }

  static void fireOrder(WidgetRef ref, int tableId) {
    final PosConnectionState connectionState = ref.read(connectionProvider);
    final PosConnectionNotifier connectionNotifier = ref.read(connectionProvider.notifier);

    if (connectionState.mode == PosMode.main) {
      ref.read(orderProvider.notifier).fireAllItems(tableId);
      final order = ref.read(orderProvider)[tableId];
      connectionNotifier.broadcast({
        'type': 'order_updated',
        'payload': {'tableId': tableId, 'order': order?.toMap()}
      });
    } else {
      connectionNotifier.sendToServer({
        'type': 'order_fire',
        'payload': {'tableId': tableId}
      });
    }
  }

  static void markOrderReady(WidgetRef ref, int tableId) {
    final PosConnectionState connectionState = ref.read(connectionProvider);
    final PosConnectionNotifier connectionNotifier = ref.read(connectionProvider.notifier);

    if (connectionState.mode == PosMode.main) {
      ref.read(orderProvider.notifier).markAllReady(tableId);
      final order = ref.read(orderProvider)[tableId];
      connectionNotifier.broadcast({
        'type': 'order_updated',
        'payload': {'tableId': tableId, 'order': order?.toMap()}
      });
    } else {
      connectionNotifier.sendToServer({
        'type': 'order_ready',
        'payload': {'tableId': tableId}
      });
    }
  }

  static void markItemReady(WidgetRef ref, int tableId, int index, String itemName) {
    final PosConnectionState connectionState = ref.read(connectionProvider);
    final PosConnectionNotifier connectionNotifier = ref.read(connectionProvider.notifier);

    if (connectionState.mode == PosMode.main) {
      ref.read(orderProvider.notifier).markItemReady(tableId, index);
      final order = ref.read(orderProvider)[tableId];
      connectionNotifier.broadcast({
        'type': 'item_ready',
        'payload': {'tableId': tableId, 'itemIndex': index, 'itemName': itemName, 'order': order?.toMap()}
      });
    } else {
      connectionNotifier.sendToServer({
        'type': 'item_ready',
        'payload': {'tableId': tableId, 'itemIndex': index, 'itemName': itemName}
      });
    }
  }

  static void markItemServed(WidgetRef ref, int tableId, int index) {
    final PosConnectionState connectionState = ref.read(connectionProvider);
    final PosConnectionNotifier connectionNotifier = ref.read(connectionProvider.notifier);

    if (connectionState.mode == PosMode.main) {
      ref.read(orderProvider.notifier).markItemServed(tableId, index);
      final order = ref.read(orderProvider)[tableId];
      connectionNotifier.broadcast({
        'type': 'item_served',
        'payload': {'tableId': tableId, 'itemIndex': index, 'order': order?.toMap()}
      });
    } else {
      connectionNotifier.sendToServer({
        'type': 'item_served',
        'payload': {'tableId': tableId, 'itemIndex': index}
      });
    }
  }

  static void markOrderServed(WidgetRef ref, int tableId) {
    final PosConnectionState connectionState = ref.read(connectionProvider);
    final PosConnectionNotifier connectionNotifier = ref.read(connectionProvider.notifier);

    if (connectionState.mode == PosMode.main) {
      ref.read(orderProvider.notifier).markAllServed(tableId);
      final order = ref.read(orderProvider)[tableId];
      connectionNotifier.broadcast({
        'type': 'order_updated',
        'payload': {'tableId': tableId, 'order': order?.toMap()}
      });
    } else {
      connectionNotifier.sendToServer({
        'type': 'order_served',
        'payload': {'tableId': tableId}
      });
    }
  }

  static void requestPayment(WidgetRef ref, int tableId) {
    final PosConnectionState connectionState = ref.read(connectionProvider);
    final PosConnectionNotifier connectionNotifier = ref.read(connectionProvider.notifier);

    if (connectionState.mode == PosMode.client) {
      connectionNotifier.sendToServer({
        'type': 'payment_request',
        'payload': {'tableId': tableId}
      });
    }
  }
}
