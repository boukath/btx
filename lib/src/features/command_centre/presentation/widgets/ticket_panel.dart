import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';
import 'package:boitex_pos/src/features/command_centre/providers/command_centre_providers.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/table_selection_overlay.dart';

// ─── Design tokens ───────────────────────────────────────────────────────────
const _kBlue    = Color(0xFF1565C0);
const _kRed     = Color(0xFFD32F2F);
const _kBorder  = Color(0xFFE0E0E0);
const _kTextP   = Color(0xFF212121);
const _kTextS   = Color(0xFF757575);
const _kPanelBg = Color(0xFFF9F9F9);

// ─── TicketPanel ─────────────────────────────────────────────────────────────
class TicketPanel extends ConsumerWidget {
  const TicketPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tableId = ref.watch(currentTableIdProvider);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: _kPanelBg,
        border: Border(left: BorderSide(color: _kBorder)),
      ),
      child: tableId == null
          ? const _NoTableState()
          : Column(children: [
              _TicketHeader(tableId: tableId),
              Expanded(child: _ItemList(tableId: tableId)),
              _TotalRow(tableId: tableId),
              _TicketActions(tableId: tableId),
            ]),
    );
  }
}

// ─── No table ────────────────────────────────────────────────────────────────
class _NoTableState extends ConsumerWidget {
  const _NoTableState();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.dinner_dining_rounded, size: 88, color: _kTextS.withValues(alpha: 0.3)),
          const SizedBox(height: 20),
          const Text(
            "Aucune table sélectionnée",
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w500, fontSize: 18, color: _kTextS),
          ),
          const SizedBox(height: 8),
          const Text(
            "Sélectionnez une table via la barre de gauche pour commencer.",
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Outfit', fontSize: 13, color: _kTextS),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => TableSelectionOverlay.show(context, ref),
              icon: const Icon(Icons.table_bar_rounded),
              label: const Text("Ouvrir une table"),
              style: ElevatedButton.styleFrom(
                backgroundColor: _kBlue, foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                textStyle: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w600, fontSize: 15),
                elevation: 2,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─── Header ──────────────────────────────────────────────────────────────────
class _TicketHeader extends ConsumerWidget {
  final int tableId;
  const _TicketHeader({required this.tableId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tables = ref.watch(tableProvider);
    final table  = tables.firstWhere((t) => t.id == tableId, orElse: () => tables.first);

    Color dotColor;
    switch (table.status) {
      case TableStatus.available: dotColor = const Color(0xFF4CAF50); break;
      case TableStatus.occupied:  dotColor = _kRed;                   break;
      case TableStatus.dirty:     dotColor = const Color(0xFF8D6E63); break;
      case TableStatus.reserved:  dotColor = _kBlue;                  break;
      case TableStatus.paying:    dotColor = const Color(0xFFFFB300); break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _kBorder)),
      ),
      child: Row(children: [
        Container(
          width: 11, height: 11,
          decoration: BoxDecoration(
            shape: BoxShape.circle, color: dotColor,
            boxShadow: [BoxShadow(color: dotColor.withValues(alpha: 0.5), blurRadius: 5)],
          ),
        ),
        const SizedBox(width: 10),
        Text("Table ${table.number}",
            style: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, fontSize: 22, color: _kTextP)),
        const Spacer(),
        Row(children: [
          const Icon(Icons.person_rounded, size: 16, color: _kTextS),
          const SizedBox(width: 4),
          Text("${table.seats}",
              style: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w500, fontSize: 14, color: _kTextS)),
        ]),
        const SizedBox(width: 10),
        TextButton(
          onPressed: () => TableSelectionOverlay.show(context, ref),
          style: TextButton.styleFrom(
            foregroundColor: _kBlue,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            textStyle: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w600, fontSize: 13),
          ),
          child: const Text("Changer"),
        ),
      ]),
    );
  }
}

// ─── Item List ───────────────────────────────────────────────────────────────
class _ItemList extends ConsumerWidget {
  final int tableId;
  const _ItemList({required this.tableId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderProvider)[tableId];
    final items = order?.items ?? [];

    if (items.isEmpty) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.receipt_long_rounded, size: 56, color: _kTextS.withValues(alpha: 0.22)),
          const SizedBox(height: 10),
          const Text("Commande vide",
              style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w500, fontSize: 16, color: _kTextS)),
        ]),
      );
    }

    // Group by category
    final groups = <String, List<MapEntry<int, OrderItem>>>{};
    for (int i = 0; i < items.length; i++) {
      groups.putIfAbsent(items[i].item.category, () => []).add(MapEntry(i, items[i]));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: groups.length,
      itemBuilder: (ctx, gi) {
        final cat      = groups.keys.elementAt(gi);
        final catItems = groups[cat]!;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Text(cat.toUpperCase(),
                style: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w500, fontSize: 12, color: _kTextS)),
          ),
          ...catItems.map((e) => _ItemRow(tableId: tableId, index: e.key, item: e.value)),
        ]);
      },
    );
  }
}

// ─── Single item row ─────────────────────────────────────────────────────────
class _ItemRow extends ConsumerWidget {
  final int tableId, index;
  final OrderItem item;
  const _ItemRow({required this.tableId, required this.index, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Color sc;
    switch (item.status) {
      case OrderItemStatus.pending: sc = const Color(0xFF9E9E9E); break;
      case OrderItemStatus.fired:   sc = const Color(0xFFFF9800); break;
      case OrderItemStatus.ready:   sc = const Color(0xFF4CAF50); break;
      case OrderItemStatus.served:  sc = _kBlue;                  break;
    }

    return Dismissible(
      key: ValueKey('row_${tableId}_$index'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: _kRed, alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) => ref.read(orderProvider.notifier).removeItemAt(tableId, index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Status dot
          GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              switch (item.status) {
                case OrderItemStatus.pending:
                  SyncService.fireOrder(ref, tableId); break;
                case OrderItemStatus.fired:
                  SyncService.markItemReady(ref, tableId, index, item.item.name); break;
                case OrderItemStatus.ready:
                  SyncService.markItemServed(ref, tableId, index); break;
                case OrderItemStatus.served: break;
              }
            },
            child: Container(
              margin: const EdgeInsets.only(top: 4, right: 10),
              width: 9, height: 9,
              decoration: BoxDecoration(
                shape: BoxShape.circle, color: sc,
                boxShadow: [BoxShadow(color: sc.withValues(alpha: 0.5), blurRadius: 4)],
              ),
            ),
          ),
          // Name + mods
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.item.name,
                  style: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w500, fontSize: 15, color: _kTextP)),
              if (item.modifierChoices.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  item.modifierChoices.expand((c) => c.selectedOptions).map((o) => o.name).join(", "),
                  style: const TextStyle(fontFamily: 'Outfit', fontSize: 12, color: _kTextS),
                ),
              ],
              if (item.notes != null && item.notes!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text("Note: ${item.notes}",
                    style: const TextStyle(fontFamily: 'Outfit', fontSize: 12, color: _kTextS, fontStyle: FontStyle.italic)),
              ],
            ]),
          ),
          // Quantity stepper
          _Stepper(tableId: tableId, index: index, quantity: item.quantity),
          const SizedBox(width: 10),
          // Price
          SizedBox(
            width: 70,
            child: Text(
              "${item.totalPrice.toStringAsFixed(0)} DA",
              textAlign: TextAlign.right,
              style: const TextStyle(fontFamily: 'Outfit', fontSize: 14, color: _kRed),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─── Quantity stepper ────────────────────────────────────────────────────────
class _Stepper extends ConsumerWidget {
  final int tableId, index, quantity;
  const _Stepper({required this.tableId, required this.index, required this.quantity});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(children: [
      _StepBtn(icon: Icons.remove, onTap: () {
        HapticFeedback.selectionClick();
        ref.read(orderProvider.notifier).decrementQuantity(tableId, index);
      }),
      _AnimatedQty(quantity: quantity),
      _StepBtn(icon: Icons.add, onTap: () {
        HapticFeedback.selectionClick();
        ref.read(orderProvider.notifier).incrementQuantity(tableId, index);
      }),
    ]);
  }
}

class _StepBtn extends StatelessWidget {
  final IconData icon; final VoidCallback onTap;
  const _StepBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26, height: 26,
        decoration: BoxDecoration(color: const Color(0xFFEEEEEE), borderRadius: BorderRadius.circular(6)),
        child: Icon(icon, size: 14, color: _kTextP),
      ),
    );
  }
}

class _AnimatedQty extends StatefulWidget {
  final int quantity;
  const _AnimatedQty({required this.quantity});

  @override
  State<_AnimatedQty> createState() => _AnimatedQtyState();
}

class _AnimatedQtyState extends State<_AnimatedQty> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double>   _a;
  int _shown = 0;

  @override
  void initState() {
    super.initState();
    _shown = widget.quantity;
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 280));
    _a = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4).chain(CurveTween(curve: Curves.easeOutBack)), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 1.0).chain(CurveTween(curve: Curves.easeInBack)),  weight: 50),
    ]).animate(_c);
  }

  @override
  void didUpdateWidget(covariant _AnimatedQty old) {
    super.didUpdateWidget(old);
    if (widget.quantity != old.quantity) { setState(() => _shown = widget.quantity); _c.forward(from: 0.0); }
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _a,
      child: SizedBox(
        width: 28,
        child: Text("$_shown", textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, fontSize: 15, color: _kTextP)),
      ),
    );
  }
}

// ─── Total ───────────────────────────────────────────────────────────────────
class _TotalRow extends ConsumerWidget {
  final int tableId;
  const _TotalRow({required this.tableId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(orderProvider)[tableId]?.total ?? 0.0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: _kBorder))),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text("Total", style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, fontSize: 20, color: _kTextP)),
        Text("${total.toStringAsFixed(0)} DA",
            style: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, fontSize: 20, color: _kTextP)),
      ]),
    );
  }
}

// ─── Ticket Action buttons (bottom of ticket panel) ──────────────────────────
class _TicketActions extends ConsumerWidget {
  final int tableId;
  const _TicketActions({required this.tableId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order      = ref.watch(orderProvider)[tableId];
    final hasPending = order?.hasPendingItems ?? false;
    final hasOrder   = order?.items.isNotEmpty ?? false;

    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: _kBorder))),
      child: Row(children: [
        // Envoyer
        Expanded(
          child: _TicketBtn(
            label: "Envoyer en cuisine",
            icon: Icons.send_rounded,
            color: _kBlue,
            enabled: hasPending,
            onTap: () {
              HapticFeedback.mediumImpact();
              SyncService.fireOrder(ref, tableId);
            },
          ),
        ),
        const SizedBox(width: 8),
        // Addition
        Expanded(
          child: _TicketBtn(
            label: "Addition",
            icon: Icons.receipt_long_rounded,
            color: _kBlue,
            enabled: hasOrder,
            onTap: () => SyncService.requestPayment(ref, tableId),
          ),
        ),
        const SizedBox(width: 8),
        // Annuler
        Expanded(
          child: _TicketBtn(
            label: "Annuler",
            icon: Icons.delete_outline_rounded,
            color: _kRed,
            enabled: hasOrder,
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text("Annuler la commande ?",
                      style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold)),
                  content: const Text("Cette action est irréversible.",
                      style: TextStyle(fontFamily: 'Outfit', color: _kTextS)),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Non")),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(backgroundColor: _kRed, foregroundColor: Colors.white),
                      child: const Text("Oui"),
                    ),
                  ],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              );
              if (ok == true) ref.read(orderProvider.notifier).clearOrder(tableId);
            },
          ),
        ),
      ]),
    );
  }
}

class _TicketBtn extends StatefulWidget {
  final String label; final IconData icon; final Color color;
  final bool enabled; final VoidCallback? onTap;
  const _TicketBtn({required this.label, required this.icon, required this.color,
      this.enabled = true, this.onTap});

  @override
  State<_TicketBtn> createState() => _TicketBtnState();
}

class _TicketBtnState extends State<_TicketBtn> {
  bool _p = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown:   widget.enabled ? (_) => setState(() => _p = true)  : null,
      onTapUp:     widget.enabled ? (_) { setState(() => _p = false); widget.onTap?.call(); } : null,
      onTapCancel: widget.enabled ? ()  => setState(() => _p = false) : null,
      child: AnimatedScale(
        scale: _p ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          decoration: BoxDecoration(
            color: widget.enabled ? widget.color : const Color(0xFFBBBBBB),
            borderRadius: BorderRadius.circular(12),
            boxShadow: widget.enabled
                ? [BoxShadow(color: widget.color.withValues(alpha: 0.25), blurRadius: 6, offset: const Offset(0, 2))]
                : [],
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(widget.icon, color: Colors.white, size: 20),
            const SizedBox(height: 3),
            Text(widget.label,
                style: const TextStyle(color: Colors.white, fontFamily: 'Outfit',
                    fontWeight: FontWeight.w600, fontSize: 11),
                maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
      ),
    );
  }
}
