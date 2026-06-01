import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/menu/providers/menu_provider.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/features/order/presentation/widgets/menu_item_card.dart';
import 'package:boitex_pos/src/features/order/presentation/widgets/modifier_sheet.dart';
import 'package:boitex_pos/src/features/order/presentation/screens/table_selection_screen.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';

class WaiterOrderScreen extends ConsumerStatefulWidget {
  final int? tableId;
  const WaiterOrderScreen({super.key, this.tableId});

  @override
  ConsumerState<WaiterOrderScreen> createState() => _WaiterOrderScreenState();
}

class _WaiterOrderScreenState extends ConsumerState<WaiterOrderScreen> {
  String? _selectedCategory;
  String _searchQuery = '';
  bool _isGridView = true;
  final ScrollController _ticketScrollController = ScrollController();

  @override
  void dispose() {
    _ticketScrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_ticketScrollController.hasClients) {
        _ticketScrollController.animateTo(
          _ticketScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tables = ref.watch(tableProvider);
    final table = widget.tableId != null ? tables.firstWhere((t) => t.id == widget.tableId, orElse: () => tables.first) : null;
    final order = widget.tableId != null ? ref.watch(orderProvider)[widget.tableId!] : null;

    _selectedCategory ??= l10n.all;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isPhone = constraints.maxWidth < 900;
        
        return Scaffold(
          backgroundColor: AppTheme.backgroundLight,
          body: Stack(
            children: [
              // Background Pattern
              Positioned.fill(
                child: Opacity(
                  opacity: 0.03,
                  child: CustomPaint(painter: _GeometricPatternPainter()),
                ),
              ),
              
              SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: isPhone 
                        ? _buildPhoneLayout(table, order, l10n)
                        : _buildTabletLayout(table, order, l10n),
                    ),
                    _buildBottomActionBar(table, order, l10n),
                  ],
                ),
              ),
              
              // Offline Banner
              Consumer(builder: (context, ref, child) {
                final isConnected = ref.watch(connectionProvider).isConnected;
                if (isConnected) return const SizedBox.shrink();
                return Positioned(
                  top: 0, left: 0, right: 0,
                  child: Container(
                    color: AppTheme.secondaryRed,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Center(
                      child: Text(
                        "HORS-LIGNE",
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabletLayout(TableModel? table, Order? order, AppLocalizations l10n) {
    return Row(
      children: [
        // Left: Menu Panel (60%)
        Expanded(
          flex: 6,
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 24, 12, 0),
            child: Column(
              children: [
                _buildMenuHeader(l10n),
                const SizedBox(height: 24),
                Expanded(child: _buildMenuGrid(l10n)),
              ],
            ),
          ),
        ),
        
        // Right: Order Ticket Panel (40%)
        Expanded(
          flex: 4,
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 24, 24, 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(-5, 0),
                ),
              ],
            ),
            child: _buildOrderTicket(table, order, l10n),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneLayout(TableModel? table, Order? order, AppLocalizations l10n) {
    return Column(
      children: [
        // Top Half: Menu
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              children: [
                _buildMenuHeader(l10n),
                const SizedBox(height: 16),
                Expanded(child: _buildMenuGrid(l10n)),
              ],
            ),
          ),
        ),
        
        // Bottom Half: Order Ticket (Expandable in future, currently fixed split)
        const Divider(height: 1),
        Expanded(
          flex: 5,
          child: Container(
            color: Colors.white,
            child: _buildOrderTicket(table, order, l10n),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuHeader(AppLocalizations l10n) {
    final menuItems = ref.watch(menuProvider);
    final categories = [l10n.all, ...menuItems.map((e) => e.category).toSet().toList()..sort()];

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: l10n.searchMenu,
                    prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textSecondary),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            IconButton(
              onPressed: () => setState(() => _isGridView = !_isGridView),
              icon: Icon(_isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                shadowColor: Colors.black12,
                elevation: 2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              final isSelected = _selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (val) => setState(() => _selectedCategory = cat),
                  backgroundColor: Colors.white,
                  selectedColor: AppTheme.primaryBlue,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.textSecondary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  shape: StadiumBorder(side: BorderSide(color: isSelected ? AppTheme.primaryBlue : AppTheme.neutral200)),
                  showCheckmark: false,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMenuGrid(AppLocalizations l10n) {
    final menuItems = ref.watch(menuProvider);
    final filteredMenu = menuItems.where((item) {
      final matchesCat = _selectedCategory == l10n.all || item.category == _selectedCategory;
      final matchesSearch = item.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCat && matchesSearch;
    }).toList();

    if (_isGridView) {
      return GridView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          mainAxisExtent: 200,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: filteredMenu.length,
        itemBuilder: (context, index) {
          final item = filteredMenu[index];
          return MenuItemCard(
            item: item,
            onTap: (item) => _handleItemTap(item, l10n),
          );
        },
      );
    } else {
      return ListView.separated(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: filteredMenu.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = filteredMenu[index];
          return _buildListItem(item, l10n);
        },
      );
    }
  }

  Widget _buildListItem(MenuItem item, AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10)],
      ),
      child: ListTile(
        onTap: () => _handleItemTap(item, l10n),
        contentPadding: const EdgeInsets.all(8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: item.imageUrl != null 
            ? _buildSmallImage(item.imageUrl!)
            : Container(width: 56, height: 56, color: AppTheme.neutral100, child: const Icon(Icons.restaurant, color: AppTheme.primaryBlue)),
        ),
        title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(CurrencyFormatter.format(item.price), style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w600)),
        trailing: item.isAvailable 
          ? const Icon(Icons.add_circle_outline_rounded, color: AppTheme.primaryBlue)
          : Text(l10n.itemUnavailable, style: const TextStyle(color: AppTheme.secondaryRed, fontSize: 12, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildSmallImage(String path) {
    final connection = ref.read(connectionProvider);
    final baseUrl = connection.mode == PosMode.main ? 'http://127.0.0.1:8081' : 'http://${connection.serverIp}:8081';
    return CachedNetworkImage(
      imageUrl: '$baseUrl/$path',
      width: 56, height: 56,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(color: AppTheme.neutral100),
    );
  }

  void _handleItemTap(MenuItem item, AppLocalizations l10n) {
    if (!item.isAvailable) return;

    if (widget.tableId == null) {
      _showError(context, l10n.noTableSelected);
      _selectTable(context);
      return;
    }

    if (item.modifierGroups.isEmpty) {
      SyncService.addItemToOrder(ref, widget.tableId!, item);
      _scrollToBottom();
    } else {
      ModifierSheet.show(context, item, (choices, notes) {
        SyncService.addItemToOrder(ref, widget.tableId!, item, choices: choices, notes: notes);
        _scrollToBottom();
      });
    }
  }

  Widget _buildOrderTicket(TableModel? table, Order? order, AppLocalizations l10n) {
    final items = order?.items ?? [];
    
    return Column(
      children: [
        // Ticket Header
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: table != null ? AppTheme.primaryBlue : Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      table != null ? "${l10n.table} ${table.number}" : l10n.noTableSelected,
                      style: TextStyle(color: table != null ? Colors.white : Colors.grey[600], fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (table != null)
                    Text(
                      table.status.name.toUpperCase(),
                      style: TextStyle(color: table.status == TableStatus.available ? AppTheme.successGreen : AppTheme.primaryBlue, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (table != null)
                Text(
                  "${table.seats} ${l10n.seats}",
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        
        // Item List
        Expanded(
          child: items.isEmpty 
            ? _buildEmptyTicket(l10n)
            : ListView.separated(
                controller: _ticketScrollController,
                padding: const EdgeInsets.all(20),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) => _buildTicketItem(items[index], index, l10n),
              ),
        ),
        
        // Totals Section
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.neutral100.withValues(alpha: 0.5),
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
          ),
          child: Column(
            children: [
              _buildTotalRow(l10n.subtotal, CurrencyFormatter.format(order?.total ?? 0)),
              _buildTotalRow(l10n.discount, CurrencyFormatter.format(0)),
              const Divider(height: 24),
              _buildTotalRow(
                l10n.total, 
                CurrencyFormatter.format(order?.total ?? 0),
                isMain: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyTicket(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restaurant_rounded, size: 64, color: AppTheme.neutral200),
          const SizedBox(height: 16),
          Text(l10n.noOrderYet, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildTicketItem(OrderItem item, int index, AppLocalizations l10n) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Thumbnail
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: item.item.imageUrl != null 
            ? _buildSmallImage(item.item.imageUrl!)
            : Container(width: 40, height: 40, color: AppTheme.neutral100, child: const Icon(Icons.restaurant, size: 20)),
        ),
        const SizedBox(width: 12),
        
        // Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              if (item.modifierChoices.isNotEmpty)
                Text(
                  item.modifierChoices.expand((c) => c.selectedOptions).map((o) => o.name).join(", "),
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                ),
              if (item.status == OrderItemStatus.ready)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: AppTheme.tertiaryGold.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                    child: Text(l10n.markReady.toUpperCase(), style: const TextStyle(color: AppTheme.tertiaryGold, fontSize: 9, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
        ),
        
        // Quantity & Price
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                _buildQtyBtn(Icons.remove, () {
                  // Decrement quantity logic or remove
                }),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text("${item.quantity}", style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                _buildQtyBtn(Icons.add, () {
                   SyncService.addItemToOrder(ref, widget.tableId!, item.item, choices: item.modifierChoices, notes: item.notes);
                }),
              ],
            ),
            const SizedBox(height: 4),
            Text(CurrencyFormatter.format(item.totalPrice), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
        
        // Serve Button if Ready
        if (item.status == OrderItemStatus.ready)
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: IconButton(
              icon: const Icon(Icons.check_circle_rounded, color: AppTheme.successGreen),
              onPressed: () => SyncService.markItemServed(ref, widget.tableId!, index),
            ),
          ),
      ],
    );
  }

  Widget _buildQtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: AppTheme.neutral100, borderRadius: BorderRadius.circular(6)),
        child: Icon(icon, size: 14, color: AppTheme.textPrimary),
      ),
    );
  }

  Widget _buildTotalRow(String label, String value, {bool isMain = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: isMain ? AppTheme.textPrimary : AppTheme.textSecondary, fontWeight: isMain ? FontWeight.bold : FontWeight.normal, fontSize: isMain ? 18 : 14)),
        Text(value, style: TextStyle(color: isMain ? AppTheme.primaryBlue : AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: isMain ? 22 : 14)),
      ],
    );
  }

  Widget _buildBottomActionBar(TableModel? table, Order? order, AppLocalizations l10n) {
    final hasPending = order?.hasPendingItems ?? false;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.neutral200)),
      ),
      child: Row(
        children: [
          // Select Table
          _ActionButton(
            onPressed: () => _selectTable(context),
            icon: Icons.table_bar_rounded,
            label: table != null ? "${l10n.table} ${table.number}" : l10n.chooseTable,
            color: table != null ? AppTheme.primaryBlue : AppTheme.textSecondary,
            isPill: true,
            isPulsing: table == null,
          ),
          const SizedBox(width: 12),
          
          // Clear Order
          if (order != null && order.items.isNotEmpty)
            _ActionButton(
              onPressed: () => _confirmClearOrder(l10n),
              icon: Icons.delete_outline_rounded,
              label: "",
              color: AppTheme.textSecondary,
              isOutline: true,
            ),
          
          const Spacer(),
          
          // Split Bill
          if (order != null && order.items.isNotEmpty)
            _ActionButton(
              onPressed: () {}, // Navigate to split
              icon: Icons.call_split_rounded,
              label: l10n.splitCheck,
              color: AppTheme.primaryBlue,
              isOutline: true,
            ),
          const SizedBox(width: 12),
          
          // Send to Kitchen
          _ActionButton(
            onPressed: hasPending ? () => SyncService.fireOrder(ref, widget.tableId!) : null,
            icon: Icons.send_rounded,
            label: l10n.sendToKitchen,
            color: AppTheme.primaryBlue,
            isGradient: true,
            flex: 2,
          ),
          const SizedBox(width: 12),
          
          // Pay
          _ActionButton(
            onPressed: (order != null && order.items.isNotEmpty) ? () => context.push('/payment/${widget.tableId}') : null,
            icon: Icons.payments_rounded,
            label: l10n.pay,
            color: AppTheme.secondaryRed,
          ),
        ],
      ),
    );
  }

  void _selectTable(BuildContext context) async {
    final result = await Navigator.push<int>(
      context,
      MaterialPageRoute(builder: (context) => TableSelectionScreen(selectedTableId: widget.tableId)),
    );
    if (result != null) {
      context.pushReplacement('/waiter-order/$result');
    }
  }

  void _confirmClearOrder(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.clearOrder),
        content: Text(l10n.clearOrderConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () {
              ref.read(orderProvider.notifier).clearOrder(widget.tableId!);
              Navigator.pop(context);
            },
            child: Text(l10n.confirm, style: const TextStyle(color: AppTheme.secondaryRed)),
          ),
        ],
      ),
    );
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppTheme.secondaryRed),
    );
  }
}

class _ActionButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final String label;
  final Color color;
  final bool isPill;
  final bool isOutline;
  final bool isGradient;
  final int flex;
  final bool isPulsing;

  const _ActionButton({
    this.onPressed,
    required this.icon,
    required this.label,
    required this.color,
    this.isPill = false,
    this.isOutline = false,
    this.isGradient = false,
    this.flex = 1,
    this.isPulsing = false,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 1));
    if (widget.isPulsing) _pulseController.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_ActionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPulsing && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isPulsing) {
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
    final isDisabled = widget.onPressed == null;
    
    Widget button = Container(
      height: 52,
      padding: EdgeInsets.symmetric(horizontal: widget.label.isEmpty ? 12 : 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.isPill ? 26 : 16),
        color: isDisabled ? Colors.grey[200] : (widget.isOutline ? Colors.transparent : (widget.isGradient ? null : widget.color)),
        gradient: !isDisabled && widget.isGradient ? LinearGradient(colors: [widget.color, widget.color.withValues(alpha: 0.7)]) : null,
        border: !isDisabled && widget.isOutline ? Border.all(color: widget.color, width: 2) : null,
        boxShadow: !isDisabled && !widget.isOutline ? [BoxShadow(color: widget.color.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 4))] : null,
      ),
      child: InkWell(
        onTap: widget.onPressed,
        borderRadius: BorderRadius.circular(widget.isPill ? 26 : 16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(widget.icon, color: isDisabled ? Colors.grey[400] : (widget.isOutline ? widget.color : Colors.white), size: 20),
            if (widget.label.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: TextStyle(
                  color: isDisabled ? Colors.grey[400] : (widget.isOutline ? widget.color : Colors.white),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (widget.isPulsing) {
      button = AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.2 * (1 - _pulseController.value)),
                  blurRadius: 10 * _pulseController.value,
                  spreadRadius: 5 * _pulseController.value,
                ),
              ],
            ),
            child: child,
          );
        },
        child: button,
      );
    }

    return Expanded(flex: widget.flex, child: button);
  }
}

class _GeometricPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.primaryBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const spacing = 100.0;
    for (double i = 0; i < size.width + spacing; i += spacing) {
      for (double j = 0; j < size.height + spacing; j += spacing) {
        canvas.drawCircle(Offset(i, j), 2, paint);
        if ((i / spacing).floor() % 2 == 0) {
          canvas.drawLine(Offset(i, j), Offset(i + spacing, j + spacing), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
