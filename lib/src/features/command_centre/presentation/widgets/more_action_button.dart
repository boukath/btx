import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/command_centre/providers/command_centre_providers.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/action_bar_button.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';

/// Shows a popup menu with secondary actions:
/// QR Code, Assign Server, Print, Mark Dirty/Clean.
/// Always enabled.
class MoreActionButton extends ConsumerWidget {
  const MoreActionButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ActionBarButton(
      icon: Icons.more_horiz_rounded,
      label: "Plus",
      onTap: () => _showMenu(context, ref),
    );
  }

  Future<void> _showMenu(BuildContext context, WidgetRef ref) async {
    final tableId = ref.read(currentTableIdProvider);

    final choice = await showMenu<String>(
      context: context,
      position: _buttonPosition(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      items: [
        _item('qr',    Icons.qr_code_2_rounded,          "Afficher QR Code"),
        _item('server',Icons.person_pin_rounded,          "Assigner un serveur"),
        _item('print', Icons.print_rounded,               "Imprimer le ticket"),
        if (tableId != null) ...[
          const PopupMenuDivider(),
          _item('dirty', Icons.cleaning_services_rounded, "Marquer comme sale"),
          _item('clean', Icons.check_circle_outline,      "Marquer comme libre"),
        ],
      ],
    );

    if (choice == null || tableId == null) return;

    switch (choice) {
      case 'dirty':
        SyncService.updateTableStatus(ref, tableId, TableStatus.dirty);
        break;
      case 'clean':
        SyncService.updateTableStatus(ref, tableId, TableStatus.available);
        break;
      case 'print':
      case 'qr':
      case 'server':
        // TODO: implement
        break;
    }
  }

  PopupMenuItem<String> _item(String value, IconData icon, String label) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(children: [
        Icon(icon, size: 20, color: const Color(0xFF616161)),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(fontFamily: 'Outfit', fontSize: 15)),
      ]),
    );
  }

  /// Places the popup just to the right of the left bar.
  RelativeRect _buttonPosition(BuildContext context) {
    return const RelativeRect.fromLTRB(82, 300, 0, 0);
  }
}
