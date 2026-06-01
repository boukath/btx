import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/command_centre/providers/command_centre_providers.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/table_selection_overlay.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/action_bar_button.dart';

/// Shows the current table state (blue + green dot when active).
/// Tapping always opens the TableSelectionOverlay.
class TableActionButton extends ConsumerWidget {
  const TableActionButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tableId = ref.watch(currentTableIdProvider);
    return ActionBarButton(
      icon: Icons.table_bar_rounded,
      label: "Table",
      isActive: tableId != null,
      activeDot: tableId != null,
      onTap: () => TableSelectionOverlay.show(context, ref),
    );
  }
}
