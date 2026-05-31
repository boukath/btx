import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/features/kitchen/providers/kitchen_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

import 'package:boitex_pos/src/features/kitchen/presentation/widgets/ticket_card.dart';

class KitchenDisplay extends ConsumerWidget {
  const KitchenDisplay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final kitchenOrders = ref.watch(kitchenProvider);
    final tables = ref.watch(tableProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isPhone = constraints.maxWidth < 600;

        return Scaffold(
          backgroundColor: AppTheme.backgroundLight,
          body: kitchenOrders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.soup_kitchen_rounded, size: 80, color: Colors.black12),
                      const SizedBox(height: 16),
                      Text(l10n.noActiveTickets, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 18)),
                    ],
                  )
                )
              : GridView.builder(
                  padding: EdgeInsets.all(isPhone ? 16 : 24),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 400,
                    mainAxisExtent: 450,
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 24,
                  ),
                  itemCount: kitchenOrders.length,
                  itemBuilder: (context, index) {
                    final order = kitchenOrders[index];
                    final table = tables.firstWhere((t) => t.id == order.tableId);
                    return TicketCard(tableNumber: table.number, order: order, isPhone: isPhone);
                  },
                ),
        );
      }
    );
  }
}
