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
      Course course,
      {List<ModifierChoice> choices = const [], String? notes, bool isCustomerOrder = false}
      ) {
    openOrder(tableId);

    final order = state[tableId]!;
    final items = List<OrderItem>.from(order.items);

    final index = items.indexWhere((i) => 
      i.item.id == item.id && 
      i.isIdenticalTo(choices, course, notes) && 
      i.isCustomerOrder == isCustomerOrder
    );

    if (index != -1) {
      items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
    } else {
      items.add(OrderItem(
          item: item,
          quantity: 1,
          course: course,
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

  void fireCourse(int tableId, Course course) {
    if (!state.containsKey(tableId)) return;
    final order = state[tableId]!;
    state = {...state, tableId: order.fireCourse(course)};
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
