import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/command_centre/providers/command_centre_providers.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/action_bar_button.dart';

/// Fires all pending items in the current table's order.
/// Disabled when no table is selected or no pending items exist.
class SendActionButton extends ConsumerWidget {
  const SendActionButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tableId    = ref.watch(currentTableIdProvider);
    final order      = tableId != null ? ref.watch(orderProvider)[tableId] : null;
    final hasPending = order?.hasPendingItems ?? false;
    final enabled    = tableId != null && hasPending;

    return ActionBarButton(
      icon: Icons.send_rounded,
      label: "Envoyer",
      enabled: enabled,
      isActive: enabled,
      onTap: () {
        HapticFeedback.mediumImpact();
        SyncService.fireOrder(ref, tableId!);
      },
    );
  }
}
