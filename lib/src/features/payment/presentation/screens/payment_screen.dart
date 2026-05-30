import 'package:flutter/material.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:boitex_pos/src/core/auth/auth_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/payment/providers/payment_provider.dart';
import 'package:boitex_pos/src/features/payment/models/check.dart';
import 'package:boitex_pos/src/features/reporting/models/transaction.dart';
import 'package:boitex_pos/src/features/reporting/providers/transaction_provider.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class PaymentScreen extends ConsumerWidget {
  final int tableId;
  const PaymentScreen({super.key, required this.tableId});

  void _handlePayment(BuildContext context, WidgetRef ref, Check check, TableModel table) {
    final currentUser = ref.read(authProvider);
    final l10n = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.confirmPayment(CurrencyFormatter.format(check.total))),
        content: Text('${l10n.check} #${check.id.substring(check.id.length - 4)}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel.toUpperCase())),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.successGreen),
            onPressed: () {
              final transaction = Transaction(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                tableId: tableId,
                tableNumber: table.number,
                items: check.items.map((item) => TransactionItem(
                  itemName: item.item.name,
                  quantity: item.quantity,
                  unitPrice: item.unitPrice,
                  modifierDescriptions: item.modifierChoices.expand((c) => c.selectedOptions).map((o) => o.name).toList(),
                )).toList(),
                paidAt: DateTime.now(),
                subtotal: check.subtotal,
                tipAmount: check.tipAmount,
                total: check.total,
                paidBy: currentUser?.fullName ?? 'Unknown',
              );

              ref.read(transactionProvider.notifier).addTransaction(transaction);
              ref.read(orderProvider.notifier).removeItemsAtIndices(tableId, check.itemIndices);
              ref.read(paymentProvider.notifier).removeCheck(tableId, check.id);
              
              Navigator.pop(context);
              
              final updatedOrder = ref.read(orderProvider)[tableId];
              if (updatedOrder == null || updatedOrder.items.isEmpty) {
                ref.read(tableProvider.notifier).updateStatus(tableId, TableStatus.dirty);
                context.go('/main');
              }
            },
            child: Text(l10n.pay.toUpperCase()),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tables = ref.watch(tableProvider);
    final table = tables.firstWhere((t) => t.id == tableId);
    final checks = ref.watch(paymentProvider)[tableId] ?? [];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isPhone = constraints.maxWidth < 600;

        return Scaffold(
          backgroundColor: AppTheme.backgroundLight,
          appBar: AppBar(
            title: Text('${l10n.payments} - ${l10n.table} ${table.number}'),
            backgroundColor: Colors.white,
          ),
          body: checks.isEmpty
              ? Center(child: Text(l10n.paymentSuccessful))
              : ListView.builder(
                  padding: EdgeInsets.all(isPhone ? 16 : 24),
                  itemCount: checks.length,
                  itemBuilder: (context, index) {
                    final check = checks[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: isPhone ? 16.0 : 24.0),
                      child: _CheckCard(
                        check: check,
                        isPhone: isPhone,
                        onPay: () => _handlePayment(context, ref, check, table),
                        onTipSelected: (tip) => ref.read(paymentProvider.notifier).updateTip(tableId, check.id, tip),
                      ),
                    );
                  },
                ),
        );
      }
    );
  }
}

class _CheckCard extends StatelessWidget {
  final Check check;
  final bool isPhone;
  final VoidCallback onPay;
  final Function(double) onTipSelected;

  const _CheckCard({
    required this.check, 
    required this.isPhone,
    required this.onPay, 
    required this.onTipSelected
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.all(isPhone ? 20 : 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isPhone ? 24 : 32),
        border: const Border(left: BorderSide(color: AppTheme.secondaryRed, width: 8)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${l10n.check.toUpperCase()} #${check.id.substring(check.id.length - 4)}', 
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    letterSpacing: 1, 
                    color: AppTheme.primaryBlue,
                    fontSize: isPhone ? 14 : 16
                  )),
              const Icon(Icons.receipt_long_rounded, color: AppTheme.textSecondary),
            ],
          ),
          Divider(height: isPhone ? 32 : 48),
          ...check.items.map((i) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              children: [
                Text('${i.quantity}x', style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold)),
                const SizedBox(width: 12),
                Expanded(child: Text(i.item.name, style: const TextStyle(fontWeight: FontWeight.w500))),
                Text(CurrencyFormatter.format(i.totalPrice)),
              ],
            ),
          )),
          Divider(height: isPhone ? 32 : 48),
          
          if (isPhone)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${l10n.tip}:', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [0.15, 0.18, 0.20].map((p) {
                      final tipVal = check.subtotal * p;
                      final isSel = (check.tipAmount - tipVal).abs() < 0.01;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text('${(p * 100).toInt()}%'),
                          selected: isSel,
                          onSelected: (s) => onTipSelected(s ? tipVal : 0.0),
                          visualDensity: VisualDensity.compact,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${l10n.tip}:', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                Row(
                  children: [0.15, 0.18, 0.20].map((p) {
                    final tipVal = check.subtotal * p;
                    final isSel = (check.tipAmount - tipVal).abs() < 0.01;
                    return Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: ChoiceChip(
                        label: Text('${(p * 100).toInt()}%'),
                        selected: isSel,
                        onSelected: (s) => onTipSelected(s ? tipVal : 0.0),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          const SizedBox(height: 24),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.total.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(CurrencyFormatter.format(check.total),
                  style: TextStyle(
                    fontSize: isPhone ? 28 : 32, 
                    fontWeight: FontWeight.bold, 
                    color: AppTheme.tertiaryGold
                  )),
            ],
          ),
          const SizedBox(height: 32),
          
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton.icon(
              onPressed: onPay,
              icon: const Icon(Icons.credit_card_rounded),
              label: Text(l10n.pay.toUpperCase()),
              style: FilledButton.styleFrom(backgroundColor: AppTheme.secondaryRed),
            ),
          ),
        ],
      ),
    );
  }
}
