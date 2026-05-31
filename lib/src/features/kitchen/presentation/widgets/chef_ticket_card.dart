import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';

class ChefTicketCard extends ConsumerWidget {
  final String tableNumber;
  final Order order;

  const ChefTicketCard({
    super.key,
    required this.tableNumber,
    required this.order,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    
    // Only items that are fired or ready (chef doesn't care about served items)
    final visibleItems = order.items.where((i) => 
      i.status == OrderItemStatus.fired || i.status == OrderItemStatus.ready
    ).toList();

    final isAllReady = visibleItems.every((i) => i.status == OrderItemStatus.ready);

    return Card(
      elevation: 8,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryBlue, Color(0xFF1E40AF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${l10n.table.toUpperCase()} $tableNumber', 
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 24)),
                      Text(l10n.minutesShort(DateTime.now().difference(order.openedAt).inMinutes.toString()),
                        style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                  if (isAllReady)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(l10n.waitingForService.toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)),
                    )
                  else
                    const Icon(Icons.restaurant_rounded, color: Colors.white, size: 32),
                ],
              ),
            ),
            
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: order.items.length,
                itemBuilder: (context, index) {
                  final item = order.items[index];
                  
                  // Filter out pending and served items
                  if (item.status == OrderItemStatus.pending || item.status == OrderItemStatus.served) {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: item.status == OrderItemStatus.ready 
                                ? AppTheme.successGreen.withValues(alpha: 0.1) 
                                : AppTheme.primaryBlue.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text('${item.quantity}x', 
                              style: TextStyle(
                                fontWeight: FontWeight.w900, 
                                color: item.status == OrderItemStatus.ready ? AppTheme.successGreen : AppTheme.primaryBlue,
                                fontSize: 16
                              )),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.item.name, 
                                style: TextStyle(
                                  fontWeight: FontWeight.bold, 
                                  fontSize: 18,
                                  decoration: item.status == OrderItemStatus.ready ? TextDecoration.lineThrough : null,
                                  color: item.status == OrderItemStatus.ready ? Colors.grey : Colors.black87,
                                )
                              ),
                              if (item.modifierChoices.isNotEmpty)
                                Text(
                                  item.modifierChoices.expand((c) => c.selectedOptions).map((o) => o.name).join(', '),
                                  style: TextStyle(color: Colors.grey[600], fontSize: 13, fontStyle: FontStyle.italic),
                                ),
                              if (item.notes != null && item.notes!.isNotEmpty)
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.amber[50],
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.amber[200]!),
                                  ),
                                  child: Text('NOTE: ${item.notes}', 
                                    style: TextStyle(color: Colors.amber[900], fontWeight: FontWeight.bold, fontSize: 11)),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        if (item.status == OrderItemStatus.ready)
                          const Icon(Icons.check_circle_rounded, color: AppTheme.successGreen, size: 28)
                        else
                          SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () {
                                HapticFeedback.mediumImpact();
                                SyncService.markItemReady(ref, order.tableId, index, item.item.name);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryBlue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 4,
                              ),
                              child: Text(l10n.markItemReady.toUpperCase(), 
                                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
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
      ),
    );
  }
}
