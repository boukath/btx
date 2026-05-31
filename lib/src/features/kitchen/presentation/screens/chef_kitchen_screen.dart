import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/kitchen/providers/kitchen_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/core/auth/auth_provider.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';
import 'package:boitex_pos/src/features/kitchen/presentation/widgets/chef_ticket_card.dart';

class ChefKitchenScreen extends ConsumerWidget {
  const ChefKitchenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final kitchenOrders = ref.watch(kitchenProvider);
    final tables = ref.watch(tableProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text(l10n.chefAppBarTitle.toUpperCase(), 
          style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        backgroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppTheme.secondaryRed),
            onPressed: () => ref.read(authProvider.notifier).logout(),
            tooltip: l10n.logout,
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: kitchenOrders.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.soup_kitchen_rounded, size: 80, color: Colors.black12),
                  const SizedBox(height: 16),
                  Text(l10n.noActiveTickets, 
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              )
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                return GridView.builder(
                  padding: const EdgeInsets.all(24),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 450,
                    mainAxisExtent: 500,
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 24,
                  ),
                  itemCount: kitchenOrders.length,
                  itemBuilder: (context, index) {
                    final order = kitchenOrders[index];
                    final table = tables.firstWhere((t) => t.id == order.tableId);
                    return ChefTicketCard(tableNumber: table.number, order: order);
                  },
                );
              }
            ),
    );
  }
}
