import 'package:flutter/material.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/menu/providers/menu_provider.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/features/order/presentation/widgets/menu_item_card.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class WaiterOrderScreen extends ConsumerStatefulWidget {
  final int tableId;
  const WaiterOrderScreen({super.key, required this.tableId});

  @override
  ConsumerState<WaiterOrderScreen> createState() => _WaiterOrderScreenState();
}

class _WaiterOrderScreenState extends ConsumerState<WaiterOrderScreen> {
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tables = ref.watch(tableProvider);
    final table = tables.firstWhere((t) => t.id == widget.tableId);
    final menuItems = ref.watch(menuProvider);
    final categories = [l10n.appetizer, l10n.main, l10n.dessert, l10n.drinks];
    
    _selectedCategory ??= l10n.appetizer;
    
    final filteredMenu = menuItems.where((i) => i.category == _selectedCategory).toList();
    final order = ref.watch(orderProvider)[widget.tableId];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isPhone = constraints.maxWidth < 600;

        if (isPhone) {
          return _buildPhoneLayout(table, categories, filteredMenu, order, l10n);
        }

        return _buildTabletLayout(table, categories, filteredMenu, order, l10n);
      }
    );
  }

  Widget _buildPhoneLayout(table, categories, filteredMenu, order, AppLocalizations l10n) {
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
              Tab(text: l10n.menu, icon: const Icon(Icons.restaurant_menu_rounded)),
              Tab(text: l10n.order, icon: const Icon(Icons.receipt_long_rounded)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => _handleFireAll(order),
              child: Text(l10n.all.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
            ),
          ],
        ),
        body: TabBarView(
          children: [
            Column(
              children: [
                _buildCategorySelector(categories),
                Expanded(child: _buildMenuGrid(filteredMenu, isPhone: true, table: table)),
              ],
            ),
            _buildOrderPreview(order, isPhone: true, l10n: l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildTabletLayout(table, categories, filteredMenu, order, AppLocalizations l10n) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('${l10n.table} ${table.number}'),
        backgroundColor: Colors.white,
        actions: [
          TextButton.icon(
            onPressed: () => _handleFireAll(order),
            icon: const Icon(Icons.send_rounded, color: AppTheme.primaryBlue),
            label: Text(l10n.all.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildCategorySelector(categories),
          Expanded(
            child: Row(
              children: [
                Expanded(flex: 3, child: _buildMenuGrid(filteredMenu, isPhone: false, table: table)),
                Expanded(flex: 2, child: _buildOrderPreview(order, isPhone: false, l10n: l10n)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuGrid(List filteredMenu, {required bool isPhone, required TableModel table}) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isPhone ? 2 : 3,
        childAspectRatio: 1.2,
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

  Widget _buildCategorySelector(List<String> categories) {
    return Container(
      height: 50,
      padding: const EdgeInsets.only(bottom: 8),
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
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderPreview(Order? order, {required bool isPhone, required AppLocalizations l10n}) {
    final items = order?.items ?? [];
    return Container(
      margin: isPhone ? EdgeInsets.zero : const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: isPhone 
          ? null 
          : [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
        borderRadius: BorderRadius.circular(isPhone ? 0 : 32),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.order.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                Text('${items.length} items', style: const TextStyle(color: AppTheme.textSecondary)),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = items[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Expanded(child: Text(item.item.name, style: const TextStyle(fontWeight: FontWeight.w500))),
                      Text('x${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 12),
                      Text(CurrencyFormatter.format(item.totalPrice), style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.all(isPhone ? 24 : 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.total, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                Text(CurrencyFormatter.format(order?.total ?? 0),
                    style: TextStyle(fontSize: isPhone ? 28 : 24, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleFireAll(Order? order) {
    if (order == null || order.items.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    
    HapticFeedback.mediumImpact();
    for (final c in Course.values) {
      SyncService.fireCourse(ref, widget.tableId, c);
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.success)));
    if (Navigator.of(context).canPop()) {
      context.pop();
    }
  }
}
