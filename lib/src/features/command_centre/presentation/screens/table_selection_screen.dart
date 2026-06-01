import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';

const _kBlue = Color(0xFF1565C0);
const _kRed  = Color(0xFFD32F2F);

/// Standalone route screen wrapping the table-selection grid.
/// Pops with the selected `tableId` (int).
class TableSelectionScreen extends ConsumerWidget {
  const TableSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Sélectionner une table",
          style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: _kBlue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _TableGrid(onTap: (id) => Navigator.pop(context, id)),
    );
  }
}

class _TableGrid extends ConsumerWidget {
  final Function(int) onTap;
  const _TableGrid({required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tables = ref.watch(tableProvider);

    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 160,
        mainAxisExtent: 120,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: tables.length,
      itemBuilder: (context, i) {
        final table = tables[i];
        final Color statusColor;
        final String statusLabel;
        switch (table.status) {
          case TableStatus.available: statusColor = const Color(0xFF4CAF50); statusLabel = "Libre";    break;
          case TableStatus.occupied:  statusColor = _kRed;                   statusLabel = "Occupée";  break;
          case TableStatus.dirty:     statusColor = const Color(0xFF8D6E63); statusLabel = "Sale";     break;
          case TableStatus.reserved:  statusColor = _kBlue;                  statusLabel = "Réservée"; break;
          case TableStatus.paying:    statusColor = const Color(0xFFFFB300); statusLabel = "Paiement"; break;
        }
        return InkWell(
          onTap: () => onTap(table.id),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: statusColor, width: 2),
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.table_restaurant_rounded, color: statusColor, size: 32),
              const SizedBox(height: 8),
              Text("Table ${table.number}",
                  style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, fontSize: 14, color: statusColor)),
              Text(statusLabel,
                  style: TextStyle(fontFamily: 'Outfit', fontSize: 11, color: statusColor.withValues(alpha: 0.8))),
            ]),
          ),
        );
      },
    );
  }
}
