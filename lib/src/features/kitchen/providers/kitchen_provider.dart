import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';

class KitchenNotifier extends StateNotifier<List<Order>> {
  final Ref ref;
  KitchenNotifier(this.ref) : super([]) {
    ref.listen<Map<int, Order>>(orderProvider, (previous, next) {
      _updateKitchenState(next);
    });
    _updateKitchenState(ref.read(orderProvider));
  }

  void _updateKitchenState(Map<int, Order> orders) {
    state = orders.values.where((order) {
      return order.items.any((item) =>
        item.status == OrderItemStatus.fired ||
        item.status == OrderItemStatus.ready
      );
    }).toList();
  }
}

final kitchenProvider = StateNotifierProvider<KitchenNotifier, List<Order>>((ref) {
  return KitchenNotifier(ref);
});
