import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/reporting/models/transaction.dart';

class TransactionNotifier extends StateNotifier<List<Transaction>> {
  TransactionNotifier() : super([]);

  void addTransaction(Transaction transaction) {
    state = [...state, transaction];
  }

  List<Transaction> getTodayTransactions() {
    final now = DateTime.now();
    return state.where((t) => 
      t.paidAt.year == now.year && 
      t.paidAt.month == now.month && 
      t.paidAt.day == now.day
    ).toList();
  }

  double getTotalSalesToday() {
    return getTodayTransactions().fold(0.0, (sum, t) => sum + t.total);
  }

  Map<String, int> getTopSellingItems() {
    final itemCounts = <String, int>{};
    for (var transaction in state) {
      for (var item in transaction.items) {
        itemCounts[item.itemName] = (itemCounts[item.itemName] ?? 0) + item.quantity;
      }
    }
    return itemCounts;
  }
}

final transactionProvider = StateNotifierProvider<TransactionNotifier, List<Transaction>>((ref) {
  return TransactionNotifier();
});
