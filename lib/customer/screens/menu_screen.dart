import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/customer/network/customer_websocket.dart';
import 'package:boitex_pos/customer/screens/cart_screen.dart';
import 'package:boitex_pos/customer/widgets/modifier_sheet.dart';

class MenuScreen extends ConsumerStatefulWidget {
  final int tableId;
  const MenuScreen({super.key, required this.tableId});

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> {
  String _selectedCategory = 'Appetizers';
  final List<OrderItem> _cart = [];

  void _addToCart(MenuItem item, List<ModifierChoice> choices, Course course, String? notes) {
    setState(() {
      _cart.add(OrderItem(
        item: item,
        quantity: 1,
        course: course,
        modifierChoices: choices,
        notes: notes,
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    final wsState = ref.watch(customerWsProvider(widget.tableId));
    final categories = wsState.menu.map((i) => i.category).toSet().toList();
    if (categories.isNotEmpty && !categories.contains(_selectedCategory)) {
      _selectedCategory = categories.first;
    }

    final filteredItems = wsState.menu.where((i) => i.category == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Table ${widget.tableId} Menu', style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          _ConnectionIndicator(isConnected: wsState.isConnected),
        ],
      ),
      body: Column(
        children: [
          _buildCategoryBar(categories),
          Expanded(
            child: filteredItems.isEmpty 
              ? const Center(child: CircularProgressIndicator()) 
              : _buildMenuGrid(filteredItems),
          ),
        ],
      ),
      floatingActionButton: _cart.isEmpty ? null : FloatingActionButton.extended(
        onPressed: () => _showCart(),
        backgroundColor: AppTheme.primaryBlue,
        label: Text('VIEW CART (${_cart.length})', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.shopping_basket_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildCategoryBar(List<String> categories) {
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
              labelStyle: TextStyle(color: isSelected ? Colors.white : AppTheme.textPrimary),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuGrid(List<MenuItem> items) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 250,
        childAspectRatio: 0.8,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _MenuItemCard(
          item: item,
          onTap: () {
            if (item.modifierGroups.isEmpty) {
              _addToCart(item, [], Course.main, null);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${item.name} added to cart'), duration: const Duration(seconds: 1)),
              );
            } else {
              ModifierSheet.show(context, item, (choices, course, notes) {
                _addToCart(item, choices, course, notes);
              });
            }
          },
        );
      },
    );
  }

  void _showCart() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CartScreen(
        tableId: widget.tableId,
        items: _cart,
        onRemove: (idx) => setState(() => _cart.removeAt(idx)),
        onClear: () => setState(() => _cart.clear()),
      ),
    );
  }
}

class _ConnectionIndicator extends StatelessWidget {
  final bool isConnected;
  const _ConnectionIndicator({required this.isConnected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16.0),
      child: Container(
        width: 12, height: 12,
        decoration: BoxDecoration(
          color: isConnected ? Colors.green : Colors.red,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _MenuItemCard extends StatelessWidget {
  final MenuItem item;
  final VoidCallback onTap;

  const _MenuItemCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.black.withValues(alpha: 0.05)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: Icon(Icons.restaurant_rounded, size: 48, color: AppTheme.primaryBlue.withValues(alpha: 0.2)),
                ),
              ),
              const SizedBox(height: 12),
              Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text('\\$${item.price.toStringAsFixed(2)}', style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
