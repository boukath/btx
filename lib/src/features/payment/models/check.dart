import 'package:boitex_pos/src/features/order/models/order.dart';

class Check {
  final String id;
  final int tableId;
  final List<OrderItem> items;
  final List<int> itemIndices;
  final DateTime createdAt;
  final double tipAmount;
  final double? amountOverride;

  Check({
    required this.id,
    required this.tableId,
    required this.items,
    required this.itemIndices,
    DateTime? createdAt,
    this.tipAmount = 0.0,
    this.amountOverride,
  }) : createdAt = createdAt ?? DateTime.now();

  double get subtotal {
    if (amountOverride != null) return amountOverride!;
    return items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  double get total {
    return subtotal + tipAmount;
  }

  Check copyWith({
    String? id,
    int? tableId,
    List<OrderItem>? items,
    List<int>? itemIndices,
    DateTime? createdAt,
    double? tipAmount,
    double? amountOverride,
  }) {
    return Check(
      id: id ?? this.id,
      tableId: tableId ?? this.tableId,
      items: items ?? this.items,
      itemIndices: itemIndices ?? this.itemIndices,
      createdAt: createdAt ?? this.createdAt,
      tipAmount: tipAmount ?? this.tipAmount,
      amountOverride: amountOverride ?? this.amountOverride,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Check && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
