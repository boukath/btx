import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class KitchenDisplay extends ConsumerWidget {
  const KitchenDisplay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final orders = ref.watch(orderProvider);
    final tables = ref.watch(tableProvider);

    final activeOrders = orders.entries.where((entry) => entry.value.items.any((item) => item.isFired)).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isPhone = constraints.maxWidth < 600;

        return Scaffold(
          backgroundColor: AppTheme.backgroundLight,
          body: activeOrders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.soup_kitchen_rounded, size: 80, color: Colors.black12),
                      const SizedBox(height: 16),
                      Text(l10n.noFiredItems, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 18)),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: EdgeInsets.all(isPhone ? 16 : 24),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: isPhone ? double.infinity : 400,
                    mainAxisExtent: isPhone ? 300 : null,
                    childAspectRatio: isPhone ? 1.5 : 0.8,
                    crossAxisSpacing: isPhone ? 16 : 24,
                    mainAxisSpacing: isPhone ? 16 : 24,
                  ),
                  itemCount: activeOrders.length,
                  itemBuilder: (context, index) {
                    final entry = activeOrders[index];
                    final table = tables.firstWhere((t) => t.id == entry.key);
                    return _KitchenTicket(tableNumber: table.number, order: entry.value, isPhone: isPhone);
                  },
                ),
        );
      }
    );
  }
}

class _KitchenTicket extends StatelessWidget {
  final String tableNumber;
  final Order order;
  final bool isPhone;

  const _KitchenTicket({required this.tableNumber, required this.order, required this.isPhone});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final firedItems = order.items.where((i) => i.isFired).toList();
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isPhone ? 20 : 24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15)],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(isPhone ? 16 : 20),
            decoration: BoxDecoration(
              color: AppTheme.secondaryRed,
              borderRadius: BorderRadius.vertical(top: Radius.circular(isPhone ? 20 : 24)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${l10n.table.toUpperCase()} $tableNumber', 
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: isPhone ? 18 : 20)),
                Text(l10n.minutesShort(DateTime.now().difference(order.openedAt).inMinutes.toString()),
                    style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: isPhone ? 11 : 12)),
              ],
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(isPhone ? 16 : 20),
              itemCount: firedItems.length,
              itemBuilder: (context, index) {
                final item = firedItems[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${item.quantity}x ', style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.primaryBlue)),
                          Expanded(child: Text(item.item.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: isPhone ? 14 : 15))),
                        ],
                      ),
                      if (item.modifierChoices.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(left: 24.0),
                          child: Text(
                            item.modifierChoices.expand((c) => c.selectedOptions).map((o) => o.name).join(', '),
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontStyle: FontStyle.italic),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
