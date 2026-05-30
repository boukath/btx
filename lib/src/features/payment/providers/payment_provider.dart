import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/features/payment/models/check.dart';

class PaymentNotifier extends StateNotifier<Map<int, List<Check>>> {
  PaymentNotifier() : super({});

  void createChecksFromOrder(int tableId, Order order, List<List<int>> itemIndicesGroups) {
    final existingChecks = state[tableId] ?? [];
    List<Check> newChecks = [];

    for (var indices in itemIndicesGroups) {
      // Map indices to actual OrderItems to store in the Check for display
      final itemsForCheck = indices.map((index) => order.items[index]).toList();
      
      final newCheck = Check(
        id: DateTime.now().microsecondsSinceEpoch.toString() + indices.hashCode.toString(),
        tableId: tableId,
        items: itemsForCheck,
        itemIndices: indices,
      );
      newChecks.add(newCheck);
    }

    state = {
      ...state,
      tableId: [...existingChecks, ...newChecks],
    };
  }

  void createEqualSplitChecks(int tableId, double total, int guestCount) {
    final existingChecks = state[tableId] ?? [];
    List<Check> newChecks = [];
    final splitAmount = total / guestCount;

    for (int i = 0; i < guestCount; i++) {
      final newCheck = Check(
        id: 'equal_${DateTime.now().microsecondsSinceEpoch}_$i',
        tableId: tableId,
        items: [],
        itemIndices: [],
        amountOverride: splitAmount,
      );
      newChecks.add(newCheck);
    }

    state = {
      ...state,
      tableId: [...existingChecks, ...newChecks],
    };
  }

  void updateTip(int tableId, String checkId, double tipAmount) {
    if (!state.containsKey(tableId)) return;
    
    final checks = state[tableId]!;
    final index = checks.indexWhere((c) => c.id == checkId);
    
    if (index != -1) {
      final updatedChecks = List<Check>.from(checks);
      updatedChecks[index] = updatedChecks[index].copyWith(tipAmount: tipAmount);
      state = {...state, tableId: updatedChecks};
    }
  }

  void removeCheck(int tableId, String checkId) {
    if (!state.containsKey(tableId)) return;

    final checks = List<Check>.from(state[tableId]!);
    checks.removeWhere((c) => c.id == checkId);

    if (checks.isEmpty) {
      final newState = Map<int, List<Check>>.from(state);
      newState.remove(tableId);
      state = newState;
    } else {
      state = {...state, tableId: checks};
    }
  }

  List<Check> getChecksForTable(int tableId) {
    return state[tableId] ?? [];
  }
}

final paymentProvider = StateNotifierProvider<PaymentNotifier, Map<int, List<Check>>>((ref) {
  return PaymentNotifier();
});
