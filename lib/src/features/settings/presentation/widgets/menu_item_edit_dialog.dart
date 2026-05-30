import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_group.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_option.dart';
import 'package:boitex_pos/src/features/menu/providers/menu_provider.dart';

class MenuItemEditDialog extends ConsumerStatefulWidget {
  final MenuItem? item;

  const MenuItemEditDialog({super.key, this.item});

  @override
  ConsumerState<MenuItemEditDialog> createState() => _MenuItemEditDialogState();
}

class _MenuItemEditDialogState extends ConsumerState<MenuItemEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late String _category;
  late List<ModifierGroup> _modifierGroups;
  final _newCategoryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item?.name ?? '');
    _priceController = TextEditingController(text: widget.item?.price.toString() ?? '');
    _category = widget.item?.category ?? 'Mains';
    _modifierGroups = widget.item?.modifierGroups.map((g) => g.copyWith()).toList() ?? [];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _newCategoryController.dispose();
    super.dispose();
  }

  void _addModifierGroup() {
    setState(() {
      _modifierGroups.add(ModifierGroup(
        id: DateTime.now().millisecondsSinceEpoch,
        name: 'New Group',
        isRequired: false,
        minSelection: 0,
        maxSelection: 1,
        options: [],
      ));
    });
  }

  void _removeModifierGroup(int index) {
    setState(() {
      _modifierGroups.removeAt(index);
    });
  }

  void _addModifierOption(int groupIndex) {
    setState(() {
      final group = _modifierGroups[groupIndex];
      final updatedOptions = List<ModifierOption>.from(group.options)
        ..add(ModifierOption(
          id: DateTime.now().millisecondsSinceEpoch,
          name: 'New Option',
          priceAdjustment: 0.0,
        ));
      _modifierGroups[groupIndex] = group.copyWith(options: updatedOptions);
    });
  }

  void _removeModifierOption(int groupIndex, int optionIndex) {
    setState(() {
      final group = _modifierGroups[groupIndex];
      final updatedOptions = List<ModifierOption>.from(group.options)..removeAt(optionIndex);
      _modifierGroups[groupIndex] = group.copyWith(options: updatedOptions);
    });
  }

  @override
  Widget build(BuildContext context) {
    final menuItems = ref.watch(menuProvider);
    final existingCategories = menuItems.map((e) => e.category).toSet().toList();
    if (!existingCategories.contains(_category)) {
      existingCategories.add(_category);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Add Menu Item' : 'Edit Menu Item'),
        actions: [
          TextButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                final item = MenuItem(
                  id: widget.item?.id ?? DateTime.now().millisecondsSinceEpoch,
                  name: _nameController.text,
                  category: _category,
                  price: double.tryParse(_priceController.text) ?? 0.0,
                  modifierGroups: _modifierGroups,
                );
                Navigator.pop(context, item);
              }
            },
            child: const Text('SAVE', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Item Name', border: OutlineInputBorder()),
              validator: (val) => val == null || val.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _category,
                    decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                    items: existingCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _category = val);
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: _showNewCategoryDialog,
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: 'Base Price', border: OutlineInputBorder(), prefixText: '\$'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (val) => val == null || double.tryParse(val) == null ? 'Invalid price' : null,
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Modifier Groups', style: Theme.of(context).textTheme.titleLarge),
                ElevatedButton.icon(
                  onPressed: _addModifierGroup,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Group'),
                ),
              ],
            ),
            const Divider(),
            if (_modifierGroups.isEmpty)
              const Center(child: Padding(padding: EdgeInsets.all(16.0), child: Text('No modifiers for this item.'))),
            ..._modifierGroups.asMap().entries.map((entry) => _buildModifierGroupEditor(entry.key, entry.value)),
          ],
        ),
      ),
    );
  }

  Widget _buildModifierGroupEditor(int index, ModifierGroup group) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: group.name,
                    decoration: const InputDecoration(labelText: 'Group Name'),
                    onChanged: (val) => _modifierGroups[index] = group.copyWith(name: val),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _removeModifierGroup(index),
                ),
              ],
            ),
            Row(
              children: [
                Checkbox(
                  value: group.isRequired,
                  onChanged: (val) => setState(() => _modifierGroups[index] = group.copyWith(isRequired: val ?? false)),
                ),
                const Text('Required'),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    initialValue: group.minSelection.toString(),
                    decoration: const InputDecoration(labelText: 'Min'),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => _modifierGroups[index] = group.copyWith(minSelection: int.tryParse(val) ?? 0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    initialValue: group.maxSelection.toString(),
                    decoration: const InputDecoration(labelText: 'Max'),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => _modifierGroups[index] = group.copyWith(maxSelection: int.tryParse(val) ?? 1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Align(alignment: Alignment.centerLeft, child: Text('Options:', style: TextStyle(fontWeight: FontWeight.bold))),
            ...group.options.asMap().entries.map((optEntry) {
              final optIndex = optEntry.key;
              final option = optEntry.value;
              return Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      initialValue: option.name,
                      decoration: const InputDecoration(hintText: 'Option Name'),
                      onChanged: (val) {
                        final updatedOptions = List<ModifierOption>.from(group.options);
                        updatedOptions[optIndex] = option.copyWith(name: val);
                        _modifierGroups[index] = group.copyWith(options: updatedOptions);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      initialValue: option.priceAdjustment.toString(),
                      decoration: const InputDecoration(hintText: 'Price +', prefixText: '\$'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (val) {
                        final updatedOptions = List<ModifierOption>.from(group.options);
                        updatedOptions[optIndex] = option.copyWith(priceAdjustment: double.tryParse(val) ?? 0.0);
                        _modifierGroups[index] = group.copyWith(options: updatedOptions);
                      },
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline, color: Colors.grey),
                    onPressed: () => _removeModifierOption(index, optIndex),
                  ),
                ],
              );
            }),
            TextButton.icon(
              onPressed: () => _addModifierOption(index),
              icon: const Icon(Icons.add),
              label: const Text('Add Option'),
            ),
          ],
        ),
      ),
    );
  }

  void _showNewCategoryDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Category'),
        content: TextField(
          controller: _newCategoryController,
          decoration: const InputDecoration(hintText: 'Enter category name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (_newCategoryController.text.isNotEmpty) {
                setState(() => _category = _newCategoryController.text);
                _newCategoryController.clear();
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
