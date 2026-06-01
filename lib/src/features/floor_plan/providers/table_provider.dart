import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';

class TableNotifier extends StateNotifier<List<TableModel>> {
  final Ref _ref;
  TableNotifier(this._ref) : super(_generateMockTables());

  static List<TableModel> _generateMockTables() {
    return List.generate(20, (index) {
      final id = index + 1;
      final status = TableStatus.values[index % TableStatus.values.length];
      
      final double initialX = 100.0 + (index % 4) * 200.0;
      final double initialY = 100.0 + (index ~/ 4) * 150.0;

      return TableModel(
        id: id,
        number: 'T$id',
        seats: (index % 4) * 2 + 2,
        status: status,
        x: initialX,
        y: initialY,
        seatedAt: (status == TableStatus.occupied || status == TableStatus.paying)
            ? DateTime.now().subtract(Duration(minutes: 5 + (index * 7)))
            : null,
        serverName: (status == TableStatus.occupied || status == TableStatus.paying)
            ? 'Server ${(index % 3) + 1}'
            : null,
        guestName: (status == TableStatus.reserved) ? 'Guest $id' : null,
      );
    });
  }

  void addTable(String number, int seats, {double x = 500, double y = 400}) {
    int maxId = 0;
    for (var t in state) {
      if (t.id > maxId) maxId = t.id;
    }
    
    final newTable = TableModel(
      id: maxId + 1,
      number: number,
      seats: seats,
      status: TableStatus.available,
      x: x,
      y: y,
    );
    
    state = [...state, newTable];
  }

  void updateTableInfo(int id, String number, int seats) {
    state = state.map((t) => t.id == id ? t.copyWith(number: number, seats: seats) : t).toList();
  }

  void updateSeats(int id, int newSeats) {
    state = state.map((t) => t.id == id ? t.copyWith(seats: newSeats) : t).toList();
  }

  void deleteTable(int id) {
    state = state.where((t) => t.id != id).toList();
  }

  void updateTablePosition(int id, double x, double y) {
    state = state.map((t) => t.id == id ? t.copyWith(x: x, y: y) : t).toList();
  }

  void updateTableSize(int id, double width, double height) {
    state = state.map((t) => t.id == id ? t.copyWith(width: width, height: height) : t).toList();
  }

  void updateStatus(int id, TableStatus newStatus, {String? guestName}) {
    state = state.map((table) {
      if (table.id != id) return table;
      
      return table.copyWith(
        status: newStatus,
        guestName: guestName,
        seatedAt: newStatus == TableStatus.occupied ? DateTime.now() : 
                  (newStatus == TableStatus.available || newStatus == TableStatus.dirty) ? null : table.seatedAt,
        serverName: (newStatus == TableStatus.available || newStatus == TableStatus.dirty) ? null : table.serverName,
      );
    }).toList();
  }

  void assignServer(int id, String serverName) {
    state = state.map((t) => t.id == id ? t.copyWith(serverName: serverName) : t).toList();
  }

  void setPendingCustomerOrder(int tableId, bool value) {
    state = state.map((t) => t.id == tableId ? t.copyWith(hasPendingCustomerOrder: value) : t).toList();
  }

  void transferOrder(int fromTableId, int toTableId) {
    // 1. Move the items in the order provider
    _ref.read(orderProvider.notifier).transferAllItems(fromTableId, toTableId);

    // 2. Update statuses
    final sourceTable = state.firstWhere((t) => t.id == fromTableId);
    final targetTable = state.firstWhere((t) => t.id == toTableId);

    state = state.map((t) {
      if (t.id == fromTableId) {
        return t.copyWith(status: TableStatus.available, seatedAt: null, serverName: null);
      }
      if (t.id == toTableId) {
        return t.copyWith(
          status: sourceTable.status,
          seatedAt: sourceTable.seatedAt,
          serverName: sourceTable.serverName,
        );
      }
      return t;
    }).toList();
  }

  void mergeTables(int targetTableId, int sourceTableId) {
    // Similar to transfer but target status likely stays same
    _ref.read(orderProvider.notifier).transferAllItems(sourceTableId, targetTableId);
    updateStatus(sourceTableId, TableStatus.available);
  }

  void splitTable(int tableId, int numberOfNewTables) {
    final original = state.firstWhere((t) => t.id == tableId);
    
    for (int i = 0; i < numberOfNewTables; i++) {
      addTable(
        '${original.number}-${i + 1}', 
        original.seats, 
        x: original.x + (50 * (i + 1)), 
        y: original.y + (50 * (i + 1))
      );
    }
  }

  void setTables(List<TableModel> tables) {
    state = tables;
  }
}

final tableProvider = StateNotifierProvider<TableNotifier, List<TableModel>>((ref) {
  return TableNotifier(ref);
});
