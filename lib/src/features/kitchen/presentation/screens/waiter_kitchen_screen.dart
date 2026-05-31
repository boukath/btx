import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class WaiterKitchenScreen extends ConsumerWidget {
  const WaiterKitchenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final orders = ref.watch(orderProvider);
    final tables = ref.watch(tableProvider);

    final firedItems = orders.entries.expand((entry) {
      final table = tables.firstWhere((t) => t.id == entry.key);
      return entry.value.items.where((i) => i.isFired).map((item) => {
        'table': table.number,
        'item': item,
      });
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text(l10n.kitchenDisplay.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        backgroundColor: Colors.white,
        centerTitle: true,
      ),
      body: firedItems.isEmpty
        ? Center(child: Text(l10n.noActiveTickets, style: const TextStyle(color: AppTheme.textSecondary)))
        : ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: firedItems.length,
            itemBuilder: (context, index) {
              final data = firedItems[index];
              final tableNum = data['table'] as String;
              final item = data['item'] as dynamic;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: AppTheme.primaryBlue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                      child: Text(tableNum, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          if (item.modifierChoices.isNotEmpty)
                             Text(
                              item.modifierChoices.expand((c) => c.selectedOptions).map((o) => o.name).join(', '),
                              style: TextStyle(color: Colors.grey[600], fontSize: 12),
                            ),
                        ],
                      ),
                    ),
                    const Icon(Icons.timer_outlined, size: 16, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text(l10n.minutesShort('12'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            },
          ),
    );
  }
}
