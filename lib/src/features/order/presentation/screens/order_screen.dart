import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/menu/providers/menu_provider.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/order/presentation/widgets/menu_item_card.dart';
import 'package:boitex_pos/src/features/order/presentation/widgets/modifier_sheet.dart';
import 'package:boitex_pos/src/features/payment/presentation/widgets/split_check_dialog.dart';
import 'package:boitex_pos/src/features/payment/providers/payment_provider.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';
import 'package:boitex_pos/src/features/menu/presentation/screens/menu_display_screen.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';

class OrderScreen extends ConsumerStatefulWidget {
  final int tableId;
  const OrderScreen({super.key, required this.tableId});

  @override
  ConsumerState<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends ConsumerState<OrderScreen> {
  String? _selectedCategory;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(orderProvider.notifier).openOrder(widget.tableId);
    });
  }

  void _listenForOrderReady() {
    ref.listen<Map<int, Order>>(orderProvider, (previous, next) {
      final oldOrder = previous?[widget.tableId];
      final newOrder = next[widget.tableId];
      if (oldOrder == null || newOrder == null) return;

      if (!oldOrder.isAllReady && newOrder.isAllReady) {
        _showReadyNotification(AppLocalizations.of(context).orderReady);
      }

      // Check for individual item readiness
      for (int i = 0; i < newOrder.items.length; i++) {
        final newItem = newOrder.items[i];
        final oldItem = i < oldOrder.items.length ? oldOrder.items[i] : null;

        if (newItem.status == OrderItemStatus.ready && (oldItem == null || oldItem.status != OrderItemStatus.ready)) {
          final l10n = AppLocalizations.of(context);
          _showReadyNotification(l10n.itemReadyNotification(newItem.item.name, widget.tableId.toString()));
        }
      }
    });
  }

  void _showReadyNotification(String message) {
    ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
    ScaffoldMessenger.of(context).showMaterialBanner(
      MaterialBanner(
        content: Text(message),
        leading: const Icon(Icons.restaurant_rounded, color: AppTheme.tertiaryGold),
        backgroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: () => ScaffoldMessenger.of(context).hideCurrentMaterialBanner(),
            child: Text(AppLocalizations.of(context).ok.toUpperCase()),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _listenForOrderReady();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tables = ref.watch(tableProvider);
    final table = tables.firstWhere((t) => t.id == widget.tableId);
    final isMain = ref.watch(connectionProvider).mode == PosMode.main;

    _selectedCategory ??= l10n.all;

    return LayoutBuilder(
        builder: (context, constraints) {
          final isPhone = constraints.maxWidth < 600;

          if (isPhone) {
            return _buildPhoneLayout(table, isMain, theme, l10n);
          }

          return _buildTabletLayout(table, isMain, theme, l10n);
        }
    );
  }

  Widget _buildPhoneLayout(TableModel table, bool isMain, ThemeData theme, AppLocalizations l10n) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundLight,
        appBar: AppBar(
          title: Text('${l10n.table} ${table.number}'),
          backgroundColor: Colors.white,
          bottom: TabBar(
            labelColor: AppTheme.primaryBlue,
            unselectedLabelColor: AppTheme.textSecondary,
            indicatorColor: AppTheme.primaryBlue,
            tabs: [
              Tab(text: l10n.menu.toUpperCase()),
              Tab(text: l10n.order.toUpperCase()),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.menu_book_rounded),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MenuDisplayScreen())),
            ),
          ],
        ),
        body: TabBarView(
          children: [
            Column(
              children: [
                _buildSearchBar(l10n),
                _buildCategoryFilter(l10n),
                Expanded(child: _buildMenuGrid(isPhone: true)),
              ],
            ),
            _buildOrderPanel(table, theme, l10n, isPhone: true),
          ],
        ),
      ),
    );
  }

  Widget _buildTabletLayout(TableModel table, bool isMain, ThemeData theme, AppLocalizations l10n) {
    final order = ref.watch(orderProvider)[widget.tableId];
    final hasPending = order?.items.any((i) => i.isCustomerOrder) ?? false;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text('${l10n.table} ${table.number}'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book_rounded),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MenuDisplayScreen())),
          ),
          if (hasPending && isMain)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: FilledButton.icon(
                icon: const Icon(Icons.check_circle_rounded),
                label: Text(l10n.confirmOrder.toUpperCase()),
                style: FilledButton.styleFrom(backgroundColor: AppTheme.tertiaryGold),
                onPressed: () => ref.read(orderProvider.notifier).confirmCustomerOrders(widget.tableId),
              ),
            ),
          if (isMain)
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: FilledButton.icon(
                icon: const Icon(Icons.payments_rounded),
                label: Text(l10n.payments.toUpperCase()),
                style: FilledButton.styleFrom(backgroundColor: AppTheme.secondaryRed),
                onPressed: () => _showPaymentDialog(table),
              ),
            ),
        ],
      ),
      body: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              children: [
                _buildSearchBar(l10n),
                _buildCategoryFilter(l10n),
                Expanded(child: _buildMenuGrid(isPhone: false)),
              ],
            ),
          ),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(
            flex: 2,
            child: _buildOrderPanel(table, theme, l10n, isPhone: false),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: l10n.searchMenu,
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        onChanged: (val) => setState(() => _searchQuery = val),
      ),
    );
  }

  Widget _buildCategoryFilter(AppLocalizations l10n) {
    final menuItems = ref.watch(menuProvider);
    final categories = [l10n.all, ...menuItems.map((e) => e.category).toSet().toList()..sort()];

    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(cat),
              selected: isSelected,
              onSelected: (s) => setState(() => _selectedCategory = cat),
              selectedColor: AppTheme.primaryBlue,
              labelStyle: TextStyle(color: isSelected ? Colors.white : AppTheme.textPrimary, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuGrid({required bool isPhone}) {
    final menuItems = ref.watch(menuProvider);
    final l10n = AppLocalizations.of(context);
    final filteredItems = menuItems.where((item) {
      final matchesCat = _selectedCategory == l10n.all || item.category == _selectedCategory;
      final matchesSearch = item.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCat && matchesSearch;
    }).toList();

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisExtent: 210,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: filteredItems.length,
      itemBuilder: (context, index) => MenuItemCard(
        tableId: widget.tableId,
        item: filteredItems[index],
        onTap: (item) {
          if (item.modifierGroups.isEmpty) {
            SyncService.addItemToOrder(ref, widget.tableId, item);
          } else {
             ModifierSheet.show(context, item, (choices, notes) {
               SyncService.addItemToOrder(ref, widget.tableId, item, choices: choices, notes: notes);
             });
          }
        },
      ),
    );
  }

  Widget _buildOrderPanel(TableModel table, ThemeData theme, AppLocalizations l10n, {required bool isPhone}) {
    final order = ref.watch(orderProvider)[widget.tableId];

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Expanded(
            child: order == null || order.items.isEmpty
                ? Center(child: Text(l10n.noOrderYet, style: const TextStyle(color: AppTheme.textSecondary)))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: order.items.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final item = order.items[index];
                      return _OrderItemTile(
                        item: item,
                        onIncrement: () => ref.read(orderProvider.notifier).incrementQuantity(widget.tableId, index),
                        onDecrement: () => ref.read(orderProvider.notifier).decrementQuantity(widget.tableId, index),
                        onRemove: () => ref.read(orderProvider.notifier).removeItemAt(widget.tableId, index),
                        onServe: () {
                          HapticFeedback.lightImpact();
                          SyncService.markItemServed(ref, widget.tableId, index);
                        },
                      );
                    },
                  ),
          ),
          _buildFooter(order, theme, l10n, isPhone),
        ],
      ),
    );
  }

  Widget _buildFooter(Order? order, ThemeData theme, AppLocalizations l10n, bool isPhone) {
    final hasPending = order?.hasPendingItems ?? false;
    final isAllReady = order?.isAllReady ?? false;
    final isAllServed = order?.isAllServed ?? false;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.total, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(CurrencyFormatter.format(order?.total ?? 0), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
            ],
          ),
          const SizedBox(height: 16),
          if (hasPending)
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => SyncService.fireOrder(ref, widget.tableId),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(l10n.sendToKitchen.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            )
          else if (isAllReady && !isAllServed)
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => SyncService.markOrderServed(ref, widget.tableId),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(l10n.markAsServed.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            )
          else if (order != null && order.isAllFired && !isAllReady)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.amber[50],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.amber[200]!),
              ),
              child: Center(
                child: Text(
                  l10n.waitingPreparation.toUpperCase(),
                  style: TextStyle(color: Colors.amber[900], fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showPaymentDialog(TableModel table) {
    final currentOrder = ref.read(orderProvider)[widget.tableId];
    if (currentOrder == null || currentOrder.items.isEmpty) return;
    showDialog(
      context: context,
      builder: (context) => SplitCheckDialog(
        order: currentOrder,
        onEqualSplit: (guestCount) {
          ref.read(paymentProvider.notifier).createEqualSplitChecks(widget.tableId, currentOrder.total, guestCount);
          context.push('/payment/${widget.tableId}');
        },
        onCustomSplit: (groups) {
          ref.read(paymentProvider.notifier).createChecksFromOrder(widget.tableId, currentOrder, groups);
          context.push('/payment/${widget.tableId}');
        },
      ),
    );
  }
}

class _OrderItemTile extends StatefulWidget {
  final OrderItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;
  final VoidCallback onServe;

  const _OrderItemTile({
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    required this.onServe,
  });

  @override
  State<_OrderItemTile> createState() => _OrderItemTileState();
}

class _OrderItemTileState extends State<_OrderItemTile> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    if (widget.item.status == OrderItemStatus.ready) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(_OrderItemTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item.status == OrderItemStatus.ready) {
      if (!_pulseController.isAnimating) _pulseController.repeat(reverse: true);
    } else {
      _pulseController.stop();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Color statusColor = Colors.grey;
    switch (widget.item.status) {
      case OrderItemStatus.fired: statusColor = AppTheme.primaryBlue; break;
      case OrderItemStatus.ready: statusColor = AppTheme.tertiaryGold; break;
      case OrderItemStatus.served: statusColor = AppTheme.successGreen; break;
      default: statusColor = Colors.grey;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Container(
                width: 8,
                height: 40,
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: widget.item.status == OrderItemStatus.ready
                      ? [
                          BoxShadow(
                            color: statusColor.withValues(alpha: 0.5 * _pulseController.value),
                            blurRadius: 8 * _pulseController.value,
                            spreadRadius: 2 * _pulseController.value,
                          )
                        ]
                      : null,
                ),
              );
            },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.item.item.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: widget.item.status == OrderItemStatus.served ? Colors.grey : AppTheme.textPrimary,
                      decoration: widget.item.status == OrderItemStatus.served ? TextDecoration.lineThrough : null,
                    )),
                if (widget.item.modifierChoices.isNotEmpty)
                  Text(
                    widget.item.modifierChoices.expand((c) => c.selectedOptions).map((o) => o.name).join(', '),
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                if (widget.item.notes != null)
                  Text(widget.item.notes!,
                      style: const TextStyle(color: Colors.orange, fontSize: 12, fontStyle: FontStyle.italic)),
              ],
            ),
          ),
          Row(
            children: [
              if (!widget.item.isFired) ...[
                IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: widget.onDecrement),
                Text('${widget.item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: widget.onIncrement),
                IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: widget.onRemove),
              ] else if (widget.item.status == OrderItemStatus.ready)
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ElevatedButton(
                    onPressed: widget.onServe,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      elevation: 0,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check, size: 16),
                        const SizedBox(width: 4),
                        Text(l10n.markItemServed.toUpperCase(),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                      ],
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: Text('x${widget.item.quantity}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: widget.item.status == OrderItemStatus.served ? Colors.grey : AppTheme.textPrimary,
                      )),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
