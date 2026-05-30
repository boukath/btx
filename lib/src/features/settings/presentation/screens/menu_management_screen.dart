import 'package:flutter/material.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/menu/providers/menu_provider.dart';
import 'package:boitex_pos/src/features/settings/presentation/widgets/menu_item_edit_dialog.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class MenuManagementScreen extends ConsumerWidget {
  const MenuManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final menuItems = ref.watch(menuProvider);
    final categories = menuItems.map((e) => e.category).toSet().toList()..sort();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.menuManagement)),
      body: ListView.builder(
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final itemsInCategory = menuItems.where((e) => e.category == category).toList();

          return ExpansionTile(
            title: Text(category, style: const TextStyle(fontWeight: FontWeight.bold)),
            children: itemsInCategory.map((item) {
              return ListTile(
                title: Text(item.name),
                subtitle: Text('${CurrencyFormatter.format(item.price)} • ${item.modifierGroups.length} ${l10n.modifiers}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _editItem(context, ref, item),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDelete(context, ref, item),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addItem(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _addItem(BuildContext context, WidgetRef ref) async {
    final newItem = await showDialog<MenuItem>(
      context: context,
      builder: (context) => const MenuItemEditDialog(),
    );
    if (newItem != null) {
      ref.read(menuProvider.notifier).addItem(newItem);
    }
  }

  void _editItem(BuildContext context, WidgetRef ref, MenuItem item) async {
    final updatedItem = await showDialog<MenuItem>(
      context: context,
      builder: (context) => MenuItemEditDialog(item: item),
    );
    if (updatedItem != null) {
      ref.read(menuProvider.notifier).updateItem(item.id, updatedItem);
    }
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, MenuItem item) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteTable), // Placeholder for delete item
        content: Text('Are you sure?'),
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
}
