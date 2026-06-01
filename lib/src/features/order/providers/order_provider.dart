import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';

class OrderNotifier extends StateNotifier<Map<int, Order>> {
  OrderNotifier() : super({});

  void openOrder(int tableId) {
    if (!state.containsKey(tableId)) {
      state = {
        ...state,
        tableId: Order(tableId: tableId, items: []),
      };
    }
  }

  void addItemWithModifiers(
      int tableId,
      MenuItem item,
      {List<ModifierChoice> choices = const [], String? notes, bool isCustomerOrder = false}
      ) {
    openOrder(tableId);

    final order = state[tableId]!;
    final items = List<OrderItem>.from(order.items);

    final index = items.indexWhere((i) =>
    i.item.id == item.id &&
        i.isIdenticalTo(choices, notes) &&
        i.isCustomerOrder == isCustomerOrder
    );

    if (index != -1) {
      items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
    } else {
      items.add(OrderItem(
          item: item,
          quantity: 1,
          modifierChoices: choices,
          notes: notes,
          isCustomerOrder: isCustomerOrder
      ));
    }

    state = {...state, tableId: order.copyWith(items: items)};
  }

  void incrementQuantity(int tableId, int index) {
    if (!state.containsKey(tableId)) return;
    final order = state[tableId]!;
    final items = List<OrderItem>.from(order.items);

    if (index >= 0 && index < items.length && !items[index].isFired) {
      items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
      state = {...state, tableId: order.copyWith(items: items)};
    }
  }

  void decrementQuantity(int tableId, int index) {
    if (!state.containsKey(tableId)) return;
    final order = state[tableId]!;
    final items = List<OrderItem>.from(order.items);

    if (index >= 0 && index < items.length && !items[index].isFired) {
      if (items[index].quantity > 1) {
        items[index] = items[index].copyWith(quantity: items[index].quantity - 1);
      } else {
        items.removeAt(index);
      }
      state = {...state, tableId: order.copyWith(items: items)};
    }
  }

  void removeItemAt(int tableId, int index) {
    if (!state.containsKey(tableId)) return;
    final order = state[tableId]!;
    final items = List<OrderItem>.from(order.items);

    if (index >= 0 && index < items.length && !items[index].isFired) {
      items.removeAt(index);
      state = {...state, tableId: order.copyWith(items: items)};
    }
  }

  void removeItemsAtIndices(int tableId, List<int> indices) {
    if (!state.containsKey(tableId)) return;
    final order = state[tableId]!;
    final items = List<OrderItem>.from(order.items);

    final sortedIndices = List<int>.from(indices)..sort((a, b) => b.compareTo(a));

    for (var index in sortedIndices) {
      if (index >= 0 && index < items.length) {
        items.removeAt(index);
      }
    }

    state = {...state, tableId: order.copyWith(items: items)};
  }

  void fireAllItems(int tableId) {
    if (!state.containsKey(tableId)) return;
    final order = state[tableId]!;
    state = {...state, tableId: order.fireAllPending()};
  }

  void markAllReady(int tableId) {
    if (!state.containsKey(tableId)) return;
    final order = state[tableId]!;
    state = {...state, tableId: order.markAllReady()};
  }

  void markAllServed(int tableId) {
    if (!state.containsKey(tableId)) return;
    final order = state[tableId]!;
    state = {...state, tableId: order.markAllServed()};
  }

  void markItemReady(int tableId, int index) {
    if (!state.containsKey(tableId)) return;
    final order = state[tableId]!;
    final items = List<OrderItem>.from(order.items);

    if (index >= 0 && index < items.length && items[index].status == OrderItemStatus.fired) {
      items[index] = items[index].copyWith(
        status: OrderItemStatus.ready,
        readyAt: DateTime.now(),
      );
      state = {...state, tableId: order.copyWith(items: items)};
    }
  }

  void markItemServed(int tableId, int index) {
    if (!state.containsKey(tableId)) return;
    final order = state[tableId]!;
    final items = List<OrderItem>.from(order.items);

    if (index >= 0 && index < items.length && items[index].status == OrderItemStatus.ready) {
      items[index] = items[index].copyWith(
        status: OrderItemStatus.served,
        servedAt: DateTime.now(),
      );
      state = {...state, tableId: order.copyWith(items: items)};
    }
  }

  // Helper for kitchen to mark specific items if needed, but prompt says kitchen marks whole ticket ready.
  // Keeping it generic for now.
  void markSpecificItemsReady(int tableId, List<int> itemIndices) {
    if (!state.containsKey(tableId)) return;
    final order = state[tableId]!;
    final items = List<OrderItem>.from(order.items);

    for (int index in itemIndices) {
      if (index >= 0 && index < items.length && items[index].status == OrderItemStatus.fired) {
        items[index] = items[index].copyWith(
          status: OrderItemStatus.ready,
          readyAt: DateTime.now(),
        );
      }
    }

    state = {...state, tableId: order.copyWith(items: items)};
  }

  void clearOrder(int tableId) {
    if (!state.containsKey(tableId)) return;
    final order = state[tableId]!;
    state = {...state, tableId: order.copyWith(items: [])};
  }

  void closeOrder(int tableId) {
    final newState = Map<int, Order>.from(state);
    newState.remove(tableId);
    state = newState;
  }

  void transferAllItems(int fromTableId, int toTableId) {
    if (!state.containsKey(fromTableId)) return;

    final sourceOrder = state[fromTableId]!;
    openOrder(toTableId);
    final targetOrder = state[toTableId]!;

    final updatedTargetItems = [...targetOrder.items, ...sourceOrder.items];

    state = {
      ...state,
      toTableId: targetOrder.copyWith(items: updatedTargetItems),
    };
    closeOrder(fromTableId);
  }

  void setOrder(int tableId, Order order) {
    state = {...state, tableId: order};
  }

  void confirmCustomerOrders(int tableId) {
    if (!state.containsKey(tableId)) return;

    final order = state[tableId]!;
    final updatedItems = order.items.map((item) {
      if (item.isCustomerOrder) {
        return item.copyWith(isCustomerOrder: false);
      }
      return item;
    }).toList();

    state = {...state, tableId: order.copyWith(items: updatedItems)};
  }
}

final orderProvider = StateNotifierProvider<OrderNotifier, Map<int, Order>>((ref) {
  return OrderNotifier();
});