import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/command_centre/providers/command_centre_providers.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/action_bar_button.dart';

/// Cancels (clears) the current order after user confirmation.
/// Always red when enabled, grey when disabled.
class CancelActionButton extends ConsumerWidget {
  const CancelActionButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tableId  = ref.watch(currentTableIdProvider);
    final order    = tableId != null ? ref.watch(orderProvider)[tableId] : null;
    final hasOrder = order?.items.isNotEmpty ?? false;

    return ActionBarButton(
      icon: Icons.delete_outline_rounded,
      label: "Annuler",
      enabled: hasOrder,
      dangerColor: true,
      onTap: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text(
              "Annuler la commande ?",
              style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, fontSize: 18),
            ),
            content: const Text(
              "Cette action est irréversible.",
              style: TextStyle(fontFamily: 'Outfit', fontSize: 15, color: Color(0xFF757575)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Non", style: TextStyle(fontFamily: 'Outfit')),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD32F2F),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text("Oui, annuler",
                    style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold)),
              ),
            ],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        );
        if (confirm == true) {
          ref.read(orderProvider.notifier).clearOrder(tableId!);
        }
      },
    );
  }
}
