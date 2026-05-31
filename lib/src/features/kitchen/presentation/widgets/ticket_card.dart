import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/features/kitchen/providers/kitchen_provider.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';

class TicketCard extends ConsumerWidget {
  final String tableNumber;
  final Order order;
  final bool isPhone;

  const TicketCard({
    super.key,
    required this.tableNumber,
    required this.order,
    required this.isPhone,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    // Filter items that are fired or ready
    final firedItems = order.items.where((i) => i.status == OrderItemStatus.fired || i.status == OrderItemStatus.ready).toList();
    final isAllReady = firedItems.isNotEmpty && firedItems.every((i) => i.status == OrderItemStatus.ready);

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
                  colors: [AppTheme.secondaryRed, Color(0xFFB91C1C)],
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
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 22)),
                      Text(l10n.minutesShort(DateTime.now().difference(order.openedAt).inMinutes.toString()),
                          style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                  const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 32),
                ],
              ),
            ),

            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: order.items.length,
                itemBuilder: (context, index) {
                  final item = order.items[index];
                  if (item.status == OrderItemStatus.pending || item.status == OrderItemStatus.served) {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${item.quantity}x ',
                            style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.primaryBlue, fontSize: 16)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.item.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    decoration: item.status == OrderItemStatus.ready ? TextDecoration.lineThrough : null,
                                    color: item.status == OrderItemStatus.ready ? Colors.grey : Colors.black87,
                                  )),
                              if (item.modifierChoices.isNotEmpty)
                                Text(
                                  item.modifierChoices.expand((c) => c.selectedOptions).map((o) => o.name).join(', '),
                                  style: TextStyle(color: Colors.grey[600], fontSize: 12, fontStyle: FontStyle.italic),
                                ),
                              if (item.notes != null)
                                Text(item.notes!,
                                    style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 12)),
                            ],
                          ),
                        ),
                        if (item.status == OrderItemStatus.ready)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.successGreen.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text('READY',
                                style: TextStyle(color: AppTheme.successGreen, fontWeight: FontWeight.bold, fontSize: 10)),
                          )
                        else
                          SizedBox(
                            height: 36,
                            child: ElevatedButton(
                              onPressed: () {
                                HapticFeedback.mediumImpact();
                                SyncService.markItemReady(ref, order.tableId, index, item.item.name);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryBlue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                elevation: 0,
                              ),
                              child: Text(l10n.markItemReady.toUpperCase(),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),

            if (!isAllReady && firedItems.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => SyncService.markOrderReady(ref, order.tableId),
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(l10n.markReady.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.tertiaryGold,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
