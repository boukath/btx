import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/command_centre/providers/command_centre_providers.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/action_bar_button.dart';

/// Opens a dialog to transfer the current table's order to another table.
/// Disabled when no order is active or there are no other occupied/available tables.
class TransferActionButton extends ConsumerWidget {
  const TransferActionButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tableId  = ref.watch(currentTableIdProvider);
    final order    = tableId != null ? ref.watch(orderProvider)[tableId] : null;
    final hasOrder = order?.items.isNotEmpty ?? false;
    final tables   = ref.watch(tableProvider);
    final others   = tables.where((t) => t.id != tableId).toList();

    return ActionBarButton(
      icon: Icons.swap_horiz_rounded,
      label: "Transfert",
      enabled: hasOrder && others.isNotEmpty,
      onTap: () => _showTransferDialog(context, ref, tableId!, others),
    );
  }

  void _showTransferDialog(
    BuildContext context,
    WidgetRef ref,
    int fromTableId,
    List<TableModel> targets,
  ) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          "Transférer la commande",
          style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: SizedBox(
          width: 320,
          height: 300,
          child: ListView.builder(
            itemCount: targets.length,
            itemBuilder: (ctx, i) {
              final t = targets[i];
              Color statusColor;
              switch (t.status) {
                case TableStatus.available: statusColor = const Color(0xFF4CAF50); break;
                case TableStatus.occupied:  statusColor = const Color(0xFFD32F2F); break;
                default:                    statusColor = const Color(0xFF757575);
              }
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: statusColor.withValues(alpha: 0.1),
                  child: Icon(Icons.table_restaurant_rounded, color: statusColor, size: 20),
                ),
                title: Text("Table ${t.number}",
                    style: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w600)),
                subtitle: Text("${t.seats} couverts",
                    style: const TextStyle(fontFamily: 'Outfit', fontSize: 12, color: Color(0xFF757575))),
                onTap: () {
                  Navigator.pop(context);
                  ref.read(orderProvider.notifier).transferAllItems(fromTableId, t.id);
                  ref.read(currentTableIdProvider.notifier).state = t.id;
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler", style: TextStyle(fontFamily: 'Outfit')),
          ),
        ],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
