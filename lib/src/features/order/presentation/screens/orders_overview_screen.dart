import 'package:flutter/material.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class OrdersOverviewScreen extends ConsumerWidget {
  const OrdersOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final activeOrders = ref.watch(orderProvider);
    final tables = ref.watch(tableProvider);

    // Join tables with their orders
    final tableOrders = tables
        .where((t) => activeOrders.containsKey(t.id) && activeOrders[t.id]!.items.isNotEmpty)
        .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.activeOrders,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: tableOrders.isEmpty
                  ? _buildEmptyState(l10n)
                  : _buildOrdersList(context, tableOrders, activeOrders, l10n),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            l10n.noOrders,
            style: TextStyle(fontSize: 18, color: Colors.grey[500], fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersList(BuildContext context, List<TableModel> tables, Map<int, dynamic> orders, AppLocalizations l10n) {
    return ListView.separated(
      itemCount: tables.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final table = tables[index];
        final order = orders[table.id]!;
        
        return InkWell(
          onTap: () => context.push('/order/${table.id}'),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5E7EB)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Row(
              children: [
                _buildTableBadge(table, l10n),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        table.guestName ?? '${l10n.table} ${table.number}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${order.items.length} items  ·  ${l10n.assignServer}: ${table.serverName ?? "N/A"}',
                        style: const TextStyle(color: Color(0xFF6B7280)),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      CurrencyFormatter.format(order.total),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${l10n.openTable} ${DateFormat('HH:mm').format(order.openedAt)}',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                const Icon(Icons.chevron_right_rounded, color: Color(0xFF9CA3AF)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTableBadge(TableModel table, AppLocalizations l10n) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: const Color(0xFF1E3A8A).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        table.number,
        style: const TextStyle(
          color: Color(0xFF1E3A8A),
          fontWeight: FontWeight.w900,
          fontSize: 20,
        ),
      ),
    );
  }
}
