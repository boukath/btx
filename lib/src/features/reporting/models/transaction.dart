class TransactionItem {
  final String itemName;
  final int quantity;
  final double unitPrice;
  final List<String> modifierDescriptions;

  const TransactionItem({
    required this.itemName,
    required this.quantity,
    required this.unitPrice,
    required this.modifierDescriptions,
  });

  double get totalPrice => unitPrice * quantity;
}

class Transaction {
  final String id;
  final int tableId;
  final String tableNumber;
  final List<TransactionItem> items;
  final DateTime paidAt;
  final double subtotal;
  final double tipAmount;
  final double total;
  final String paidBy;

  const Transaction({
    required this.id,
    required this.tableId,
    required this.tableNumber,
    required this.items,
    required this.paidAt,
    required this.subtotal,
    required this.tipAmount,
    required this.total,
    required this.paidBy,
  });
}
