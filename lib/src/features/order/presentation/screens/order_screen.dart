import 'package:flutter/material.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/menu/providers/menu_provider.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/order/presentation/widgets/menu_item_card.dart';
import 'package:boitex_pos/src/features/payment/presentation/widgets/split_check_dialog.dart';
import 'package:boitex_pos/src/features/payment/providers/payment_provider.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class OrderScreen extends ConsumerStatefulWidget {
  final int tableId;
  const OrderScreen({super.key, required this.tableId});

  @override
  ConsumerState<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends ConsumerState<OrderScreen> {
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(orderProvider.notifier).openOrder(widget.tableId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tables = ref.watch(tableProvider);
    final table = tables.firstWhere((t) => t.id == widget.tableId);
    final isMain = ref.watch(connectionProvider).mode == PosMode.main;

    _selectedCategory ??= l10n.appetizer;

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
              Tab(text: l10n.menu.toUpperCase(), icon: const Icon(Icons.restaurant_menu_rounded)),
              Tab(text: l10n.order.toUpperCase(), icon: const Icon(Icons.receipt_long_rounded)),
            ],
          ),
          actions: [
            if (isMain)
              IconButton(
                onPressed: () => _showPaymentDialog(table),
                icon: const Icon(Icons.payments_rounded, color: AppTheme.secondaryRed),
              ),
          ],
        ),
        body: TabBarView(
          children: [
            Column(
              children: [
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
          if (hasPending && isMain)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: FilledButton.icon(
                icon: const Icon(Icons.check_circle_rounded),
                label: Text(l10n.confirmOrder.toUpperCase()),
                style: FilledButton.styleFrom(backgroundColor: AppTheme.tertiaryGold),
                onPressed: () {
                  ref.read(orderProvider.notifier).confirmCustomerOrders(widget.tableId);
                  ref.read(tableProvider.notifier).setPendingCustomerOrder(widget.tableId, false);
                  ref.read(connectionProvider.notifier).broadcast({
                    'type': 'customer_order_confirmed',
                    'payload': {'tableId': widget.tableId}
                  });
                },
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
                _buildCategoryFilter(l10n),
                Expanded(child: _buildMenuGrid(isPhone: false)),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: _buildOrderPanel(table, theme, l10n, isPhone: false),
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

  Widget _buildCategoryFilter(AppLocalizations l10n) {
    final categories = [l10n.appetizer, l10n.main, l10n.dessert, l10n.drinks];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: categories.map((cat) => Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(cat),
              selected: _selectedCategory == cat,
              onSelected: (s) => setState(() => _selectedCategory = cat),
            ),
          )).toList(),
        ),
      ),
    );
  }

  Widget _buildMenuGrid({required bool isPhone}) {
    final menuItems = ref.watch(menuProvider);
    final filteredItems = menuItems.where((item) => item.category == _selectedCategory).toList();

    return GridView.builder(
      padding: EdgeInsets.all(isPhone ? 16 : 24),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isPhone ? 2 : 3,
        childAspectRatio: isPhone ? 1.0 : 0.9,
        crossAxisSpacing: isPhone ? 12 : 20,
        mainAxisSpacing: isPhone ? 12 : 20,
      ),
      itemCount: filteredItems.length,
      itemBuilder: (context, index) => MenuItemCard(
        tableId: widget.tableId,
        item: filteredItems[index],
      ),
    );
  }

  Widget _buildOrderPanel(TableModel table, ThemeData theme, AppLocalizations l10n, {required bool isPhone}) {
    final orders = ref.watch(orderProvider);
    final order = orders[widget.tableId];

    return Container(
      margin: EdgeInsets.all(isPhone ? 16 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isPhone ? 24 : 32),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 30)],
      ),
      child: Column(
        children: [
          if (!isPhone)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppTheme.primaryBlue,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l10n.order.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  _buildFireButtons(order, isPhone),
                ],
              ),
            ),
          
          Expanded(
            child: order == null || order.items.isEmpty
                ? Center(child: Text(l10n.noOrderYet, style: const TextStyle(color: AppTheme.textSecondary)))
                : _buildOrderList(order, isPhone),
          ),
          
          _buildFooter(order, theme, l10n, isPhone),
        ],
      ),
    );
  }

  Widget _buildFooter(Order? order, ThemeData theme, AppLocalizations l10n, bool isPhone) {
    return Container(
      padding: EdgeInsets.all(isPhone ? 20 : 24),
      decoration: BoxDecoration(
        color: AppTheme.backgroundLight,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(isPhone ? 24 : 32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.total.toUpperCase(), style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold)),
              Text(CurrencyFormatter.format(order?.total ?? 0), 
                  style: (isPhone ? theme.textTheme.headlineSmall : theme.textTheme.headlineMedium)?.copyWith(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold)),
            ],
          ),
          SizedBox(height: isPhone ? 16 : 20),
          Row(
            children: [
              if (isPhone)
                Expanded(child: _buildFireButtons(order, true)),
              if (isPhone) const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: isPhone ? 12 : 16),
                  ),
                  child: Text(l10n.sendToKitchen.toUpperCase()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFireButtons(Order? order, bool isPhone) {
    if (order == null) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: Course.values.map((c) => Padding(
        padding: const EdgeInsets.only(left: 4.0),
        child: IconButton.filled(
          onPressed: () => ref.read(orderProvider.notifier).fireCourse(widget.tableId, c),
          icon: Icon(Icons.local_fire_department_rounded, size: isPhone ? 16 : 18),
          visualDensity: isPhone ? VisualDensity.compact : null,
          style: IconButton.styleFrom(
            backgroundColor: isPhone ? AppTheme.secondaryRed.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.2), 
            foregroundColor: isPhone ? AppTheme.secondaryRed : Colors.white
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildOrderList(Order order, bool isPhone) {
    final items = order.items.asMap().entries.toList();

    return ListView.separated(
      padding: EdgeInsets.all(isPhone ? 16 : 20),
      itemCount: items.length,
      separatorBuilder: (_, __) => Divider(height: isPhone ? 24 : 32),
      itemBuilder: (context, index) {
        final entry = items[index];
        final item = entry.value;
        return Container(
          decoration: item.isCustomerOrder 
            ? const BoxDecoration(border: Border(left: BorderSide(color: AppTheme.tertiaryGold, width: 4))) 
            : null,
          padding: item.isCustomerOrder ? const EdgeInsets.only(left: 8) : null,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.item.name, style: TextStyle(fontWeight: FontWeight.w600, fontSize: isPhone ? 14 : 16)),
                    if (item.modifierChoices.isNotEmpty)
                      Text(item.modifierChoices.expand((c) => c.selectedOptions).map((o) => o.name).join(', '),
                          style: TextStyle(fontSize: isPhone ? 10 : 11, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
              Text('x${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 12),
              Text(CurrencyFormatter.format(item.totalPrice), style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        );
      },
    );
  }
}
