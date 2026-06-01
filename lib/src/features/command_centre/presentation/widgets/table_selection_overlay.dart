import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/command_centre/providers/command_centre_providers.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';

// ─── Design tokens ───────────────────────────────────────────────────────────
const _kBlue   = Color(0xFF1565C0);
const _kRed    = Color(0xFFD32F2F);
const _kBorder = Color(0xFFE0E0E0);
const _kTextP  = Color(0xFF212121);
const _kTextS  = Color(0xFF757575);

// ─── Public entry‑point ──────────────────────────────────────────────────────
class TableSelectionOverlay {
  /// Shows the full‑screen table selection dialog.
  /// If [onSelected] is provided, the callback is called instead of
  /// writing to the provider directly – useful for "add item then select".
  static Future<int?> show(
    BuildContext context,
    WidgetRef ref, {
    Function(int)? onSelected,
  }) async {
    final currentId = ref.read(currentTableIdProvider);
    final result = await showDialog<int>(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => _TableSelectionDialog(currentTableId: currentId),
    );

    if (result != null) {
      if (onSelected != null) {
        onSelected(result);
      } else {
        ref.read(currentTableIdProvider.notifier).state = result;
      }
    }
    return result;
  }
}

// ─── Main dialog ──────────────────────────────────────────────────────────────
class _TableSelectionDialog extends ConsumerStatefulWidget {
  final int? currentTableId;
  const _TableSelectionDialog({this.currentTableId});

  @override
  ConsumerState<_TableSelectionDialog> createState() => _TableSelectionDialogState();
}

class _TableSelectionDialogState extends ConsumerState<_TableSelectionDialog>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _select(int tableId) async {
    final currentId = widget.currentTableId;
    // If switching while an order exists, ask the user
    if (currentId != null && currentId != tableId) {
      final orders = ref.read(orderProvider);
      final hasItems = orders[currentId]?.items.isNotEmpty ?? false;
      if (hasItems) {
        if (!mounted) return;
        final choice = await showDialog<String>(
          context: context,
          builder: (_) => _SaveOrderDialog(tableNumber: _tableNumber(currentId)),
        );
        if (choice == 'cancel') return;
        if (choice == 'abandon') {
          ref.read(orderProvider.notifier).clearOrder(currentId);
        }
        // 'save' does nothing – order stays in provider
      }
    }
    if (mounted) Navigator.pop(context, tableId);
  }

  String _tableNumber(int id) {
    final tables = ref.read(tableProvider);
    return tables.firstWhere((t) => t.id == id, orElse: () => tables.first).number;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: Container(
        width: double.infinity,
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 28, offset: Offset(0, 10))],
        ),
        child: Column(children: [
          // ─── Header ───────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 16, 0),
            child: Row(children: [
              const Text(
                "Sélectionner une table",
                style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, fontSize: 22, color: _kTextP),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close_rounded, color: _kTextS),
                onPressed: () => Navigator.pop(context),
              ),
            ]),
          ),
          // ─── Tab bar ──────────────────────────────────────────────────────
          TabBar(
            controller: _tabs,
            labelColor: _kBlue,
            unselectedLabelColor: _kTextS,
            indicatorColor: _kBlue,
            labelStyle: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w600, fontSize: 15),
            unselectedLabelStyle: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w400, fontSize: 15),
            tabs: const [
              Tab(text: "Plan de salle"),
              Tab(text: "Entrer numéro"),
            ],
          ),
          const Divider(height: 1, color: _kBorder),
          // ─── Tab content ──────────────────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _FloorPlanTab(onSelect: _select),
                _NumberPadTab(onSelect: _select),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

// ─── Floor Plan Tab ──────────────────────────────────────────────────────────
class _FloorPlanTab extends ConsumerWidget {
  final Function(int) onSelect;
  const _FloorPlanTab({required this.onSelect});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tables      = ref.watch(tableProvider);
    final currentId   = ref.watch(currentTableIdProvider);

    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        mainAxisExtent: 130,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: tables.length,
      itemBuilder: (ctx, i) {
        final table = tables[i];
        final isSelected = table.id == currentId;
        final Color sc;
        final String sl;
        switch (table.status) {
          case TableStatus.available: sc = const Color(0xFF4CAF50); sl = "Libre";    break;
          case TableStatus.occupied:  sc = _kRed;                   sl = "Occupée";  break;
          case TableStatus.dirty:     sc = const Color(0xFF8D6E63); sl = "Sale";     break;
          case TableStatus.reserved:  sc = _kBlue;                  sl = "Réservée"; break;
          case TableStatus.paying:    sc = const Color(0xFFFFB300); sl = "Paiement"; break;
        }

        return InkWell(
          onTap: () => onSelect(table.id),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected ? sc.withValues(alpha: 0.18) : sc.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: sc, width: isSelected ? 3 : 2),
              boxShadow: isSelected
                  ? [BoxShadow(color: sc.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))]
                  : [],
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.table_restaurant_rounded, color: sc, size: 34),
              const SizedBox(height: 8),
              Text("Table ${table.number}",
                  style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, fontSize: 14, color: sc)),
              const SizedBox(height: 2),
              Text(sl, style: TextStyle(fontFamily: 'Outfit', fontSize: 11, color: sc.withValues(alpha: 0.8))),
              Text("${table.seats} couverts",
                  style: const TextStyle(fontFamily: 'Outfit', fontSize: 11, color: _kTextS)),
            ]),
          ),
        );
      },
    );
  }
}

// ─── Number Pad Tab ──────────────────────────────────────────────────────────
class _NumberPadTab extends ConsumerStatefulWidget {
  final Function(int) onSelect;
  const _NumberPadTab({required this.onSelect});

  @override
  ConsumerState<_NumberPadTab> createState() => _NumberPadTabState();
}

class _NumberPadTabState extends ConsumerState<_NumberPadTab> {
  String _input = '';

  void _press(String digit) {
    if (_input.length >= 3) return;
    setState(() => _input += digit);
  }

  void _backspace() {
    if (_input.isEmpty) return;
    setState(() => _input = _input.substring(0, _input.length - 1));
  }

  void _confirm() {
    if (_input.isEmpty) return;
    final tables = ref.read(tableProvider);
    final match = tables.where((t) => t.number == _input).toList();
    if (match.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Table introuvable. Vérifiez le numéro.", style: TextStyle(fontFamily: 'Outfit'))),
      );
      return;
    }
    widget.onSelect(match.first.id);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 24),
        // Display
        Container(
          width: 200,
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _kBorder),
          ),
          child: Text(
            _input.isEmpty ? "—" : "Table $_input",
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Outfit', fontWeight: FontWeight.bold,
              fontSize: 28, color: _kTextP,
            ),
          ),
        ),
        const SizedBox(height: 28),
        // Numpad grid
        SizedBox(
          width: 240,
          child: GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              ...'123456789'.split('').map((d) => _NumKey(label: d, onTap: () => _press(d))),
              _NumKey(label: '⌫', onTap: _backspace, textColor: _kRed),
              _NumKey(label: '0', onTap: () => _press('0')),
              _NumKey(label: '✓', onTap: _confirm, bgColor: _kBlue, textColor: Colors.white),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: 240,
          height: 52,
          child: ElevatedButton(
            onPressed: _input.isNotEmpty ? _confirm : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _kBlue,
              disabledBackgroundColor: const Color(0xFFBBBBBB),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              textStyle: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, fontSize: 16),
            ),
            child: const Text("Confirmer"),
          ),
        ),
      ],
    );
  }
}

class _NumKey extends StatelessWidget {
  final String      label;
  final VoidCallback onTap;
  final Color?      bgColor;
  final Color?      textColor;
  const _NumKey({required this.label, required this.onTap, this.bgColor, this.textColor});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor ?? const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12),
          border: bgColor == null ? Border.all(color: _kBorder) : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Outfit', fontWeight: FontWeight.w600, fontSize: 20,
              color: textColor ?? _kTextP,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Save/Abandon dialog ─────────────────────────────────────────────────────
class _SaveOrderDialog extends StatelessWidget {
  final String tableNumber;
  const _SaveOrderDialog({required this.tableNumber});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        "Commande en cours – Table $tableNumber",
        style: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, fontSize: 17),
      ),
      content: Text(
        "Vous avez une commande en cours pour la Table $tableNumber. Que souhaitez-vous faire ?",
        style: const TextStyle(fontFamily: 'Outfit', fontSize: 15, color: _kTextS),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, 'cancel'),
          child: const Text("Annuler", style: TextStyle(fontFamily: 'Outfit', color: _kTextS)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, 'abandon'),
          child: const Text("Abandonner", style: TextStyle(fontFamily: 'Outfit', color: _kRed, fontWeight: FontWeight.bold)),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, 'save'),
          style: ElevatedButton.styleFrom(
            backgroundColor: _kBlue, foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text("Enregistrer et changer", style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold)),
        ),
      ],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}
