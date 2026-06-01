import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';
import 'package:boitex_pos/src/features/command_centre/providers/command_centre_providers.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class IntegratedOrderPanel extends ConsumerStatefulWidget {
  final int tableId;

  const IntegratedOrderPanel({super.key, required this.tableId});

  @override
  ConsumerState<IntegratedOrderPanel> createState() => _IntegratedOrderPanelState();
}

class _IntegratedOrderPanelState extends ConsumerState<IntegratedOrderPanel> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tables = ref.watch(tableProvider);
    final table = tables.firstWhere((t) => t.id == widget.tableId, orElse: () => tables.first);
    final order = ref.watch(orderProvider)[widget.tableId];
    final items = order?.items ?? [];

    return Container(
      color: const Color(0xFF121212),
      child: Column(
        children: [
          _buildHeader(table, l10n),
          Expanded(
            child: items.isEmpty
                ? _buildEmptyTicket(l10n)
                : _buildItemList(items, l10n),
          ),
          _buildTotalSection(order, l10n),
          _buildActionBar(table, order, l10n),
        ],
      ),
    );
  }

  Widget _buildHeader(TableModel table, AppLocalizations l10n) {
    Color dotColor = Colors.grey;
    switch (table.status) {
      case TableStatus.available: dotColor = const Color(0xFF4CAF50); break;
      case TableStatus.occupied: dotColor = const Color(0xFFE53935); break;
      case TableStatus.dirty: dotColor = const Color(0xFF8D6E63); break;
      case TableStatus.reserved: dotColor = const Color(0xFF1E88E5); break;
      case TableStatus.paying: dotColor = const Color(0xFFFFB300); break;
    }

    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        border: Border(bottom: BorderSide(color: Color(0xFF3A3A3A))),
      ),
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor, boxShadow: [BoxShadow(color: dotColor.withValues(alpha: 0.5), blurRadius: 6)]),
          ),
          const SizedBox(width: 16),
          Text(
            "${l10n.table} ${table.number}",
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, fontFamily: 'Outfit', color: Colors.white),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
               // Show dialog to change guests
            },
            child: Row(
              children: [
                const Icon(Icons.person_rounded, size: 20, color: Color(0xFFB0B0B0)),
                const SizedBox(width: 8),
                Text("${table.seats} couverts", style: const TextStyle(fontWeight: FontWeight.w500, fontFamily: 'Outfit', color: Color(0xFFB0B0B0), fontSize: 16)),
              ],
            ),
          ),
          const SizedBox(width: 24),
          IconButton(
            icon: const Icon(Icons.swap_horiz_rounded, color: Colors.white),
            onPressed: () async {
              final newId = await context.push<int>('/table-selection');
              if (newId != null && mounted) {
                 ref.read(currentTableIdProvider.notifier).state = newId;
              }
            },
            tooltip: "Changer de table",
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyTicket(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_rounded, size: 80, color: const Color(0xFFB0B0B0).withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          const Text("Commande vide", style: TextStyle(color: Color(0xFFB0B0B0), fontWeight: FontWeight.w600, fontFamily: 'Outfit', fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildItemList(List<OrderItem> items, AppLocalizations l10n) {
    // Group by category since courseIndex is missing
    final groups = <String, List<MapEntry<int, OrderItem>>>{};
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      groups.putIfAbsent(item.item.category, () => []).add(MapEntry(i, item));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: groups.keys.length,
      itemBuilder: (context, index) {
        final category = groups.keys.elementAt(index);
        final categoryItems = groups[category]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                category.toUpperCase(),
                style: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w500, fontSize: 14, color: Color(0xFFB0B0B0)),
              ),
            ),
            ...categoryItems.map((entry) => _buildOrderItemRow(entry.value, entry.key, l10n)),
          ],
        );
      },
    );
  }

  Widget _buildOrderItemRow(OrderItem item, int index, AppLocalizations l10n) {
    Color statusColor = const Color(0xFFB0B0B0); // pending
    if (item.status == OrderItemStatus.fired) statusColor = const Color(0xFFFF9800);
    if (item.status == OrderItemStatus.ready) statusColor = const Color(0xFF4CAF50);
    if (item.status == OrderItemStatus.served) statusColor = const Color(0xFF2196F3);

    return Dismissible(
      key: ValueKey("item_${widget.tableId}_$index"),
      direction: DismissDirection.endToStart,
      background: Container(
        color: const Color(0xFFE53935),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) {
        ref.read(orderProvider.notifier).removeItemAt(widget.tableId, index);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () {
                // Cycle status for testing (in prod this depends on KDS / permissions)
                OrderItemStatus next;
                if (item.status == OrderItemStatus.pending) next = OrderItemStatus.fired;
                else if (item.status == OrderItemStatus.fired) next = OrderItemStatus.ready;
                else if (item.status == OrderItemStatus.ready) next = OrderItemStatus.served;
                else next = OrderItemStatus.pending;
                
                if (next == OrderItemStatus.ready) SyncService.markItemReady(ref, widget.tableId, index, item.item.name);
                else if (next == OrderItemStatus.served) SyncService.markItemServed(ref, widget.tableId, index);
              },
              child: Container(
                margin: const EdgeInsets.only(top: 4, right: 12),
                width: 10,
                height: 10,
                decoration: BoxDecoration(shape: BoxShape.circle, color: statusColor, boxShadow: [BoxShadow(color: statusColor.withValues(alpha: 0.5), blurRadius: 4)]),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.item.name, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16, fontFamily: 'Outfit', color: Colors.white)),
                  if (item.modifierChoices.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        item.modifierChoices.expand((c) => c.selectedOptions).map((o) => o.name).join(", "),
                        style: const TextStyle(color: Color(0xFFB0B0B0), fontSize: 13, fontFamily: 'Outfit'),
                      ),
                    ),
                  if (item.notes != null && item.notes!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        "Note: ${item.notes}",
                        style: const TextStyle(color: Color(0xFFB0B0B0), fontSize: 13, fontFamily: 'Outfit', fontStyle: FontStyle.italic),
                      ),
                    ),
                ],
              ),
            ),
            _buildQuantityStepper(item, index),
            const SizedBox(width: 16),
            SizedBox(
              width: 80,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "${item.totalPrice.toStringAsFixed(0)} DA",
                    style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 14, color: Color(0xFFFFB300), fontFamily: 'Outfit'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityStepper(OrderItem item, int index) {
    return Row(
      children: [
        _buildQtyBtn(Icons.remove, () {
          HapticFeedback.selectionClick();
          ref.read(orderProvider.notifier).decrementQuantity(widget.tableId, index);
        }),
        _AnimatedQuantityText(quantity: item.quantity),
        _buildQtyBtn(Icons.add, () {
          HapticFeedback.selectionClick();
          ref.read(orderProvider.notifier).incrementQuantity(widget.tableId, index);
        }),
      ],
    );
  }

  Widget _buildQtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(color: const Color(0xFF333333), borderRadius: BorderRadius.circular(6)),
        child: Icon(icon, size: 16, color: Colors.white),
      ),
    );
  }

  Widget _buildTotalSection(Order? order, AppLocalizations l10n) {
    final total = order?.total ?? 0.0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: Color(0xFF121212),
        border: Border(top: BorderSide(color: Color(0xFF2A2A2A))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("Total", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Outfit', color: Colors.white)),
          Text("${total.toStringAsFixed(0)} DA", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFFFFB300), fontFamily: 'Outfit')),
        ],
      ),
    );
  }

  Widget _buildActionBar(TableModel table, Order? order, AppLocalizations l10n) {
    final hasPending = order?.hasPendingItems ?? false;

    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        border: Border(top: BorderSide(color: Color(0xFF3A3A3A))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ActionButton(
            icon: Icons.table_bar_rounded,
            label: "Ouvrir",
            onTap: () async {
              final newId = await context.push<int>('/table-selection');
              if (newId != null && mounted) {
                 ref.read(currentTableIdProvider.notifier).state = newId;
              }
            },
          ),
          _ActionButton(
            icon: Icons.send_rounded,
            label: "Cuisine",
            isActive: hasPending,
            color: hasPending ? const Color(0xFFFF9800) : null,
            onTap: hasPending ? () {
              HapticFeedback.mediumImpact();
              SyncService.fireOrder(ref, widget.tableId);
            } : null,
          ),
          _ActionButton(
            icon: Icons.receipt_long_rounded,
            label: "Addition",
            onTap: () {
               // Request Bill
            },
          ),
          _ActionButton(
            icon: Icons.delete_outline_rounded,
            label: "Annuler",
            color: const Color(0xFFE53935),
            onTap: () {
               ref.read(orderProvider.notifier).clearOrder(widget.tableId);
            },
          ),
          _ActionButton(
            icon: Icons.swap_horiz_rounded,
            label: "Transfert",
            onTap: () {
               // Transfer
            },
          ),
          _ActionButton(
            icon: Icons.more_horiz_rounded,
            label: "Plus",
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _AnimatedQuantityText extends StatefulWidget {
  final int quantity;
  const _AnimatedQuantityText({required this.quantity});

  @override
  State<_AnimatedQuantityText> createState() => _AnimatedQuantityTextState();
}

class _AnimatedQuantityTextState extends State<_AnimatedQuantityText> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _displayValue = 0;

  @override
  void initState() {
    super.initState();
    _displayValue = widget.quantity;
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _animation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4).chain(CurveTween(curve: Curves.easeOutBack)), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 1.0).chain(CurveTween(curve: Curves.easeInBack)), weight: 50),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(covariant _AnimatedQuantityText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.quantity != oldWidget.quantity) {
      _controller.forward(from: 0.0);
      setState(() {
        _displayValue = widget.quantity;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _animation,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          "$_displayValue",
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white, fontFamily: 'Outfit'),
        ),
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isActive;
  final Color? color;

  const _ActionButton({required this.icon, required this.label, this.onTap, this.isActive = true, this.color});

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final baseColor = widget.color ?? (enabled ? Colors.white : const Color(0xFF666666));
    
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: enabled ? (_) {
        setState(() => _isPressed = false);
        widget.onTap?.call();
      } : null,
      onTapCancel: enabled ? () => setState(() => _isPressed = false) : null,
      child: MouseRegion(
        onEnter: enabled ? (_) => setState(() => _isHovered = true) : null,
        onExit: enabled ? (_) => setState(() => _isHovered = false) : null,
        child: AnimatedScale(
          scale: _isPressed ? 0.95 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 80, // Using fixed width for consistency across 6 buttons
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: _isHovered ? const Color(0xFF444444) : const Color(0xFF333333),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: widget.isActive ? (widget.color ?? Colors.transparent) : Colors.transparent),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, color: baseColor, size: 24),
                const SizedBox(height: 6),
                Text(
                  widget.label,
                  style: TextStyle(color: baseColor, fontSize: 12, fontFamily: 'Outfit', fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
