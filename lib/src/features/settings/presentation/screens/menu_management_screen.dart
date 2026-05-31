import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/menu/providers/menu_provider.dart';
import 'package:boitex_pos/src/features/menu/presentation/screens/menu_item_editor_screen.dart';
import 'package:boitex_pos/src/features/menu/presentation/widgets/quick_add_dialog.dart';
import 'package:boitex_pos/src/features/menu/presentation/widgets/menu_qr_dialog.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/src/core/utils/image_utils.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class MenuManagementScreen extends ConsumerStatefulWidget {
  const MenuManagementScreen({super.key});

  @override
  ConsumerState<MenuManagementScreen> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends ConsumerState<MenuManagementScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final menuItems = ref.watch(menuProvider);
    
    final filteredItems = menuItems.where((item) {
      final matchesSearch = item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.category.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesSearch;
    }).toList();

    final categories = filteredItems.map((e) => e.category).toSet().toList()..sort();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(l10n.menuManagement),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_rounded),
            onPressed: () => showDialog(context: context, builder: (context) => const MenuQrDialog()),
          ),
          TextButton.icon(
            onPressed: () => _quickAdd(context, categories),
            icon: const Icon(Icons.bolt_rounded, size: 20),
            label: Text(l10n.quickAdd),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.searchMenu,
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
          Expanded(
            child: filteredItems.isEmpty
                ? _buildEmptyState(l10n)
                : ReorderableListView.builder(
                    padding: const EdgeInsets.only(bottom: 100),
                    itemCount: categories.length,
                    onReorder: (oldIndex, newIndex) {
                      // Note: Simple implementation, reordering categories is not directly supported by state reorderItems
                      // We could implement reorderCategories in provider if needed.
                    },
                    buildDefaultDragHandles: false,
                    itemBuilder: (context, catIdx) {
                      final category = categories[catIdx];
                      final itemsInCategory = filteredItems.where((e) => e.category == category).toList()
                        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

                      return Column(
                        key: ValueKey(category),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                            child: Text(category.toUpperCase(), 
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[600], letterSpacing: 1.2)),
                          ),
                          ...itemsInCategory.map((item) => _buildItemCard(context, item, l10n)).toList(),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MenuItemEditorScreen())),
        label: Text(l10n.addItem),
        icon: const Icon(Icons.add),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, MenuItem item, AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: item.imageUrl != null 
            ? _buildThumbnail(item.imageUrl!) 
            : Icon(Icons.restaurant_rounded, color: AppTheme.primaryBlue.withValues(alpha: 0.3)),
        ),
        title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(CurrencyFormatter.format(item.price), style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              children: item.dietaryTags.map((tag) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                child: Text(tag, style: const TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold)),
              )).toList(),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: item.isAvailable,
              activeColor: AppTheme.primaryBlue,
              onChanged: (val) => ref.read(menuProvider.notifier).updateItem(item.id, item.copyWith(isAvailable: val)),
            ),
            PopupMenuButton(
              icon: const Icon(Icons.more_vert),
              itemBuilder: (context) => [
                PopupMenuItem(child: Text(l10n.editItem), value: 'edit'),
                PopupMenuItem(child: Text(l10n.duplicateItem), value: 'duplicate'),
                PopupMenuItem(child: Text(l10n.deleteItem, style: const TextStyle(color: Colors.red)), value: 'delete'),
              ],
              onSelected: (val) {
                if (val == 'edit') _editItem(context, item);
                if (val == 'duplicate') _duplicateItem(item);
                if (val == 'delete') _deleteItem(context, item, l10n);
              },
            ),
            const Icon(Icons.drag_handle, color: Colors.grey),
          ],
        ),
        onTap: () => _editItem(context, item),
      ),
    );
  }

  Widget _buildThumbnail(String url) {
    return FutureBuilder<String>(
      future: ImageUtils.getLocalImagesPath(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final fileName = url.split('/').last;
          final file = File('${snapshot.data}/$fileName');
          if (file.existsSync()) {
            return Image.file(file, fit: BoxFit.cover);
          }
        }
        return const Icon(Icons.image_outlined, color: Colors.grey);
      },
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restaurant_menu_rounded, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(l10n.noMenuItems, style: TextStyle(color: Colors.grey[500], fontSize: 16)),
        ],
      ),
    );
  }

  void _editItem(BuildContext context, MenuItem item) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => MenuItemEditorScreen(item: item)));
  }

  void _duplicateItem(MenuItem item) {
    final newItem = item.copyWith(
      id: DateTime.now().millisecondsSinceEpoch,
      name: '${item.name} (Copy)',
    );
    ref.read(menuProvider.notifier).addItem(newItem);
  }

  void _deleteItem(BuildContext context, MenuItem item, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteItem),
        content: Text('Are you sure you want to delete ${item.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              ref.read(menuProvider.notifier).deleteItem(item.id);
              Navigator.pop(context);
            },
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  void _quickAdd(BuildContext context, List<String> categories) async {
    final newItem = await showDialog<MenuItem>(
      context: context,
      builder: (context) => QuickAddDialog(categories: categories),
    );
    if (newItem != null) {
      ref.read(menuProvider.notifier).addItem(newItem);
    }
  }
}
