import 'package:flutter/material.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/menu/providers/menu_provider.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/features/order/presentation/widgets/menu_item_card.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';
import 'package:boitex_pos/src/features/menu/presentation/screens/menu_display_screen.dart';

class WaiterOrderScreen extends ConsumerStatefulWidget {
  final int tableId;
  const WaiterOrderScreen({super.key, required this.tableId});

  @override
  ConsumerState<WaiterOrderScreen> createState() => _WaiterOrderScreenState();
}

class _WaiterOrderScreenState extends ConsumerState<WaiterOrderScreen> {
  String? _selectedCategory;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
    final tables = ref.watch(tableProvider);
    final table = tables.firstWhere((t) => t.id == widget.tableId);
    final order = ref.watch(orderProvider)[widget.tableId];

    _selectedCategory ??= l10n.all;

    return LayoutBuilder(
        builder: (context, constraints) {
          final isPhone = constraints.maxWidth < 600;

          if (isPhone) {
            return _buildPhoneLayout(table, order, l10n);
          }

          return _buildTabletLayout(table, order, l10n);
        }
    );
  }

  Widget _buildPhoneLayout(TableModel table, Order? order, AppLocalizations l10n) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text('${l10n.table} ${table.number}'),
          backgroundColor: Colors.white,
          bottom: TabBar(
            labelColor: AppTheme.primaryBlue,
            unselectedLabelColor: AppTheme.textSecondary,
            indicatorColor: AppTheme.primaryBlue,
            tabs: [
              Tab(text: l10n.menu),
              Tab(text: l10n.order),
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
                _buildCategorySelector(l10n),
                Expanded(child: _buildMenuGrid(isPhone: true)),
              ],
            ),
            _buildOrderPreview(order, isPhone: true, l10n: l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildTabletLayout(TableModel table, Order? order, AppLocalizations l10n) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('${l10n.table} ${table.number}'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book_rounded),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MenuDisplayScreen())),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              children: [
                _buildSearchBar(l10n),
                _buildCategorySelector(l10n),
                Expanded(child: _buildMenuGrid(isPhone: false)),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(flex: 2, child: _buildOrderPreview(order, isPhone: false, l10n: l10n)),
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
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        onChanged: (val) => setState(() => _searchQuery = val),
      ),
    );
  }

  Widget _buildMenuGrid({required bool isPhone}) {
    final menuItems = ref.watch(menuProvider);
    final l10n = AppLocalizations.of(context);
    final filteredMenu = menuItems.where((item) {
      final matchesCat = _selectedCategory == l10n.all || item.category == _selectedCategory;
      final matchesSearch = item.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCat && matchesSearch;
    }).toList();

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        mainAxisExtent: 190,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: filteredMenu.length,
      itemBuilder: (context, index) {
        return MenuItemCard(
          tableId: widget.tableId,
          item: filteredMenu[index],
        );
      },
    );
  }

  Widget _buildCategorySelector(AppLocalizations l10n) {
    final menuItems = ref.watch(menuProvider);
    final categories = [l10n.all, ...menuItems.map((e) => e.category).toSet().toList()..sort()];

    return Container(
      height: 50,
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
            child: ActionChip(
              label: Text(cat),
              onPressed: () => setState(() => _selectedCategory = cat),
              backgroundColor: isSelected ? AppTheme.primaryBlue.withValues(alpha: 0.1) : Colors.white,
              side: BorderSide(color: isSelected ? AppTheme.primaryBlue : Colors.black12),
              labelStyle: TextStyle(color: isSelected ? AppTheme.primaryBlue : Colors.black87, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderPreview(Order? order, {required bool isPhone, required AppLocalizations l10n}) {
    final items = order?.items ?? [];
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.order.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                Text('${items.length} items', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = items[index];
                return Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(color: AppTheme.primaryBlue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                      child: Center(child: Text('${item.quantity}', style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold, fontSize: 12))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(item.item.name, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14))),
                    if (item.status == OrderItemStatus.ready)
                      Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: TextButton(
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            SyncService.markItemServed(ref, widget.tableId, index);
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: AppTheme.successGreen.withValues(alpha: 0.1),
                            foregroundColor: AppTheme.successGreen,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: Text(l10n.markItemServed.toUpperCase(), style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    _StatusDot(status: item.status),
                    const SizedBox(width: 12),
                    Text(CurrencyFormatter.format(item.totalPrice), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                );
              },
            ),
          ),
          _buildFooter(order, l10n, isPhone),
        ],
      ),
    );
  }

  Widget _buildFooter(Order? order, AppLocalizations l10n, bool isPhone) {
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
              Text(l10n.total, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(CurrencyFormatter.format(order?.total ?? 0),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
            ],
          ),
          const SizedBox(height: 12),
          if (hasPending)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  SyncService.fireOrder(ref, widget.tableId);
                },
                child: Text(l10n.sendToKitchen.toUpperCase()),
              ),
            )
          else if (isAllReady && !isAllServed)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => SyncService.markOrderServed(ref, widget.tableId),
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successGreen),
                child: Text(l10n.markAsServed.toUpperCase()),
              ),
            )
          else if (order != null && order.isAllFired && !isAllReady)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.amber[50],
                borderRadius: BorderRadius.circular(12),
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
}

class _StatusDot extends StatelessWidget {
  final OrderItemStatus status;
  const _StatusDot({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case OrderItemStatus.fired: color = AppTheme.primaryBlue; break;
      case OrderItemStatus.ready: color = AppTheme.tertiaryGold; break;
      case OrderItemStatus.served: color = AppTheme.successGreen; break;
      default: color = Colors.grey[300]!;
    }
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
