import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/command_centre/providers/command_centre_providers.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/action_bar_button.dart';

/// Requests payment for the currently selected table.
/// Disabled when no table is selected or the order is empty.
class ReceiptActionButton extends ConsumerWidget {
  const ReceiptActionButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tableId  = ref.watch(currentTableIdProvider);
    final order    = tableId != null ? ref.watch(orderProvider)[tableId] : null;
    final hasOrder = order?.items.isNotEmpty ?? false;
    final enabled  = tableId != null && hasOrder;

    return ActionBarButton(
      icon: Icons.receipt_long_rounded,
      label: "Addition",
      enabled: enabled,
      onTap: () => SyncService.requestPayment(ref, tableId!),
    );
  }
}
