import 'package:flutter/material.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';

class WaiterMyOrdersScreen extends ConsumerWidget {
  const WaiterMyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tables = ref.watch(tableProvider);
    final orders = ref.watch(orderProvider);
    
    // Filter tables that have active orders
    final activeTables = tables.where((t) => orders.containsKey(t.id) && orders[t.id]!.items.isNotEmpty).toList();

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('MY TABLES', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        backgroundColor: Colors.white,
        centerTitle: true,
      ),
      body: activeTables.isEmpty
        ? const Center(child: Text('No active tables', style: TextStyle(color: AppTheme.textSecondary)))
        : ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: activeTables.length,
            itemBuilder: (context, index) {
              final table = activeTables[index];
              final order = orders[table.id]!;
              
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 0,
                child: InkWell(
                  onTap: () => context.push('/waiter-order/${table.id}'),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(color: AppTheme.primaryBlue.withValues(alpha: 0.1), shape: BoxShape.circle),
                                  child: Center(child: Text(table.number, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue, fontSize: 18))),
                                ),
                                const SizedBox(width: 16),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Active Order', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    Text('${order.items.length} items • Seated at ${table.seatedAt != null ? "${table.seatedAt!.hour}:${table.seatedAt!.minute}" : "N/A"}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                                  ],
                                ),
                              ],
                            ),
                            Text(CurrencyFormatter.format(order.total), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppTheme.primaryBlue)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
    );
  }
}
