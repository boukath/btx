import 'package:flutter/foundation.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_group.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_option.dart';

enum OrderItemStatus { pending, fired, ready, served }

class ModifierChoice {
  final ModifierGroup group;
  final List<ModifierOption> selectedOptions;

  const ModifierChoice({
    required this.group,
    required this.selectedOptions,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ModifierChoice &&
        other.group.id == group.id &&
        listEquals(other.selectedOptions, selectedOptions);
  }

  @override
  int get hashCode => group.hashCode ^ selectedOptions.hashCode;

  Map<String, dynamic> toMap() {
    return {
      'group': group.toMap(),
      'selectedOptions': selectedOptions.map((x) => x.toMap()).toList(),
    };
  }

  factory ModifierChoice.fromMap(Map<String, dynamic> map) {
    return ModifierChoice(
      group: ModifierGroup.fromMap(map['group']),
      selectedOptions: List<ModifierOption>.from(
        map['selectedOptions']?.map((x) => ModifierOption.fromMap(x)) ?? [],
      ),
    );
  }
}

class OrderItem {
  final MenuItem item;
  final int quantity;
  final OrderItemStatus status;
  final List<ModifierChoice> modifierChoices;
  final String? notes;
  final bool isCustomerOrder;
  final DateTime? firedAt;
  final DateTime? readyAt;
  final DateTime? servedAt;

  const OrderItem({
    required this.item,
    required this.quantity,
    this.status = OrderItemStatus.pending,
    this.modifierChoices = const [],
    this.notes,
    this.isCustomerOrder = false,
    this.firedAt,
    this.readyAt,
    this.servedAt,
  });

  bool get isFired => status != OrderItemStatus.pending;

  double get unitPrice {
    double modifierTotal = modifierChoices.expand((c) => c.selectedOptions).fold(0.0, (sum, opt) => sum + opt.priceAdjustment);
    return item.price + modifierTotal;
  }

  double get totalPrice => unitPrice * quantity;

  bool isIdenticalTo(List<ModifierChoice> otherChoices, String? otherNotes) {
    if (isFired) return false;
    if (notes != otherNotes) return false;
    if (modifierChoices.length != otherChoices.length) return false;

    for (int i = 0; i < modifierChoices.length; i++) {
      if (modifierChoices[i] != otherChoices[i]) return false;
    }
    return true;
  }

  OrderItem copyWith({
    MenuItem? item,
    int? quantity,
    OrderItemStatus? status,
    List<ModifierChoice>? modifierChoices,
    String? notes,
    bool? isCustomerOrder,
    DateTime? firedAt,
    DateTime? readyAt,
    DateTime? servedAt,
  }) {
    return OrderItem(
      item: item ?? this.item,
      quantity: quantity ?? this.quantity,
      status: status ?? this.status,
      modifierChoices: modifierChoices ?? this.modifierChoices,
      notes: notes ?? this.notes,
      isCustomerOrder: isCustomerOrder ?? this.isCustomerOrder,
      firedAt: firedAt ?? this.firedAt,
      readyAt: readyAt ?? this.readyAt,
      servedAt: servedAt ?? this.servedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'item': item.toMap(),
      'quantity': quantity,
      'status': status.name,
      'modifierChoices': modifierChoices.map((x) => x.toMap()).toList(),
      'notes': notes,
      'isCustomerOrder': isCustomerOrder,
      'firedAt': firedAt?.toIso8601String(),
      'readyAt': readyAt?.toIso8601String(),
      'servedAt': servedAt?.toIso8601String(),
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      item: MenuItem.fromMap(map['item']),
      quantity: map['quantity'],
      status: OrderItemStatus.values.firstWhere((e) => e.name == (map['status'] ?? 'pending')),
      modifierChoices: List<ModifierChoice>.from(
        map['modifierChoices']?.map((x) => ModifierChoice.fromMap(x)) ?? [],
      ),
      notes: map['notes'],
      isCustomerOrder: map['isCustomerOrder'] ?? false,
      firedAt: map['firedAt'] != null ? DateTime.parse(map['firedAt']) : null,
      readyAt: map['readyAt'] != null ? DateTime.parse(map['readyAt']) : null,
      servedAt: map['servedAt'] != null ? DateTime.parse(map['servedAt']) : null,
    );
  }
}

class Order {
  final int tableId;
  final List<OrderItem> items;
  final DateTime openedAt;

  Order({
    required this.tableId,
    required this.items,
    DateTime? openedAt,
  }) : openedAt = openedAt ?? DateTime.now();

  double get total {
    return items.fold(0.0, (sum, orderItem) => sum + orderItem.totalPrice);
  }

  bool get isAllFired => items.isNotEmpty && items.every((i) => i.status != OrderItemStatus.pending);
  bool get isAllReady => items.isNotEmpty && items.where((i) => i.status != OrderItemStatus.pending).every((i) => i.status == OrderItemStatus.ready || i.status == OrderItemStatus.served);
  bool get isAllServed => items.isNotEmpty && items.every((i) => i.status == OrderItemStatus.served);
  bool get hasPendingItems => items.any((i) => i.status == OrderItemStatus.pending);
  bool get hasReadyItems => items.any((i) => i.status == OrderItemStatus.ready);

  Order fireAllPending() {
    final updatedItems = items.map((item) {
      if (item.status == OrderItemStatus.pending) {
        return item.copyWith(status: OrderItemStatus.fired, firedAt: DateTime.now());
      }
      return item;
    }).toList();

    return copyWith(items: updatedItems);
  }

  Order markAllReady() {
    final updatedItems = items.map((item) {
      if (item.status == OrderItemStatus.fired) {
        return item.copyWith(status: OrderItemStatus.ready, readyAt: DateTime.now());
      }
      return item;
    }).toList();

    return copyWith(items: updatedItems);
  }

  Order markAllServed() {
    final updatedItems = items.map((item) {
      if (item.status == OrderItemStatus.ready || item.status == OrderItemStatus.fired) {
        return item.copyWith(status: OrderItemStatus.served, servedAt: DateTime.now());
      }
      return item;
    }).toList();

    return copyWith(items: updatedItems);
  }

  Order copyWith({
    int? tableId,
    List<OrderItem>? items,
    DateTime? openedAt,
  }) {
    return Order(
      tableId: tableId ?? this.tableId,
      items: items ?? this.items,
      openedAt: openedAt ?? this.openedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tableId': tableId,
      'items': items.map((x) => x.toMap()).toList(),
      'openedAt': openedAt.toIso8601String(),
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      tableId: map['tableId'],
      items: List<OrderItem>.from(
        map['items']?.map((x) => OrderItem.fromMap(x)) ?? [],
      ),
      openedAt: DateTime.parse(map['openedAt']),
    );
  }
}
