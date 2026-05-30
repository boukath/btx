import 'package:flutter/material.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_group.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_option.dart';
import 'package:boitex_pos/src/features/menu/providers/menu_provider.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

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
    final l10n = AppLocalizations.of(context);
    final menuItems = ref.watch(menuProvider);
    final existingCategories = menuItems.map((e) => e.category).toSet().toList();
    if (!existingCategories.contains(_category)) {
      existingCategories.add(_category);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? l10n.addItem : l10n.editItem),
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
            child: Text(l10n.save.toUpperCase(), style: const TextStyle(color: Colors.white)),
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
              decoration: InputDecoration(labelText: l10n.itemName, border: const OutlineInputBorder()),
              validator: (val) => val == null || val.isEmpty ? l10n.fieldRequired : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _category,
                    decoration: InputDecoration(labelText: l10n.category, border: const OutlineInputBorder()),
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
              decoration: InputDecoration(labelText: l10n.price, border: const OutlineInputBorder(), suffixText: 'DA'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (val) => val == null || double.tryParse(val) == null ? l10n.error : null,
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.modifierGroups, style: Theme.of(context).textTheme.titleLarge),
                ElevatedButton.icon(
                  onPressed: _addModifierGroup,
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addModifierGroup),
                ),
              ],
            ),
            const Divider(),
            if (_modifierGroups.isEmpty)
              Center(child: Padding(padding: const EdgeInsets.all(16.0), child: Text(l10n.noModifiers))),
            ..._modifierGroups.asMap().entries.map((entry) => _buildModifierGroupEditor(entry.key, entry.value, l10n)),
          ],
        ),
      ),
    );
  }

  Widget _buildModifierGroupEditor(int index, ModifierGroup group, AppLocalizations l10n) {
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
                    decoration: InputDecoration(labelText: l10n.groupName),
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
                Text(l10n.required),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    initialValue: group.minSelection.toString(),
                    decoration: InputDecoration(labelText: l10n.minSelection),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => _modifierGroups[index] = group.copyWith(minSelection: int.tryParse(val) ?? 0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    initialValue: group.maxSelection.toString(),
                    decoration: InputDecoration(labelText: l10n.maxSelection),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => _modifierGroups[index] = group.copyWith(maxSelection: int.tryParse(val) ?? 1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(alignment: Alignment.centerLeft, child: Text('${l10n.options}:', style: const TextStyle(fontWeight: FontWeight.bold))),
            ...group.options.asMap().entries.map((optEntry) {
              final optIndex = optEntry.key;
              final option = optEntry.value;
              return Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      initialValue: option.name,
                      decoration: InputDecoration(hintText: l10n.optionName),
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
                      decoration: InputDecoration(hintText: l10n.priceAdjustment, suffixText: 'DA'),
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
              label: Text(l10n.addOption),
            ),
          ],
        ),
      ),
    );
  }

  void _showNewCategoryDialog() {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.category),
        content: TextField(
          controller: _newCategoryController,
          decoration: InputDecoration(hintText: l10n.itemName),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          ElevatedButton(
            onPressed: () {
              if (_newCategoryController.text.isNotEmpty) {
                setState(() => _category = _newCategoryController.text);
                _newCategoryController.clear();
                Navigator.pop(context);
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
