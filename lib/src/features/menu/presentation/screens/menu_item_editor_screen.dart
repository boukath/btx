import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_group.dart';
import 'package:boitex_pos/src/features/menu/providers/menu_provider.dart';
import 'package:boitex_pos/src/features/menu/presentation/widgets/menu_item_photo_picker.dart';
import 'package:boitex_pos/src/features/menu/presentation/widgets/dietary_tags_selector.dart';
import 'package:boitex_pos/src/features/menu/presentation/widgets/modifier_editor_sheet.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class MenuItemEditorScreen extends ConsumerStatefulWidget {
  final MenuItem? item;
  const MenuItemEditorScreen({super.key, this.item});

  @override
  ConsumerState<MenuItemEditorScreen> createState() => _MenuItemEditorScreenState();
}

class _MenuItemEditorScreenState extends ConsumerState<MenuItemEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _descriptionController;
  late TextEditingController _prepTimeController;
  late TextEditingController _caloriesController;
  
  String? _imageUrl;
  String _category = '';
  List<String> _dietaryTags = [];
  List<ModifierGroup> _modifierGroups = [];
  bool _isAvailable = true;
  double _spiceLevel = 0;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _nameController = TextEditingController(text: item?.name ?? '');
    _priceController = TextEditingController(text: item?.price.toString() ?? '');
    _descriptionController = TextEditingController(text: item?.description ?? '');
    _prepTimeController = TextEditingController(text: item?.prepTimeMinutes?.toString() ?? '');
    _caloriesController = TextEditingController(text: item?.calories?.toString() ?? '');
    
    _imageUrl = item?.imageUrl;
    _category = item?.category ?? '';
    _dietaryTags = List.from(item?.dietaryTags ?? []);
    _modifierGroups = List.from(item?.modifierGroups ?? []);
    _isAvailable = item?.isAvailable ?? true;
    _spiceLevel = (item?.spiceLevel ?? 0).toDouble();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _prepTimeController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final newItem = MenuItem(
        id: widget.item?.id ?? DateTime.now().millisecondsSinceEpoch,
        name: _nameController.text,
        category: _category,
        price: double.parse(_priceController.text),
        description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
        imageUrl: _imageUrl,
        dietaryTags: _dietaryTags,
        modifierGroups: _modifierGroups,
        prepTimeMinutes: int.tryParse(_prepTimeController.text),
        isAvailable: _isAvailable,
        spiceLevel: _spiceLevel.toInt(),
        calories: int.tryParse(_caloriesController.text),
        sortOrder: widget.item?.sortOrder ?? 0,
      );

      if (widget.item == null) {
        ref.read(menuProvider.notifier).addItem(newItem);
      } else {
        ref.read(menuProvider.notifier).updateItem(widget.item!.id, newItem);
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final menuItems = ref.watch(menuProvider);
    final categories = menuItems.map((e) => e.category).toSet().toList()..sort();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.item == null ? l10n.addItem : l10n.editItem),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: AppTheme.primaryBlue),
            onPressed: _save,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MenuItemPhotoPicker(
                itemId: widget.item?.id ?? DateTime.now().millisecondsSinceEpoch,
                imageUrl: _imageUrl,
                onImageSelected: (path) => setState(() => _imageUrl = path),
              ),
              const SizedBox(height: 32),
              
              _buildSectionTitle(l10n.itemName),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: 'e.g. Classic Margherita',
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
                validator: (v) => v == null || v.isEmpty ? l10n.fieldRequired : null,
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(l10n.category),
                        DropdownButtonFormField<String>(
                          value: _category.isEmpty ? null : _category,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey[50],
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                          items: [
                            ...categories.map((c) => DropdownMenuItem(value: c, child: Text(c))),
                            DropdownMenuItem(value: 'NEW', child: Text('+ ${l10n.newCategory}')),
                          ],
                          onChanged: (v) async {
                            if (v == 'NEW') {
                              final newCat = await _showNewCategoryDialog();
                              if (newCat != null) setState(() => _category = newCat);
                            } else {
                              setState(() => _category = v ?? '');
                            }
                          },
                          validator: (v) => v == null || v.isEmpty ? l10n.fieldRequired : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(l10n.price),
                        TextFormField(
                          controller: _priceController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            suffixText: 'DA',
                            filled: true,
                            fillColor: Colors.grey[50],
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                          validator: (v) => v == null || v.isEmpty ? l10n.fieldRequired : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              _buildSectionTitle(l10n.description),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Describe the ingredients and preparation...',
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 32),

              _buildSectionTitle(l10n.dietaryTags),
              DietaryTagsSelector(
                selectedTags: _dietaryTags,
                onChanged: (tags) => setState(() => _dietaryTags = tags),
              ),
              const SizedBox(height: 32),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(l10n.prepTime),
                        TextFormField(
                          controller: _prepTimeController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey[50],
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(l10n.calories),
                        TextFormField(
                          controller: _caloriesController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey[50],
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              _buildSectionTitle(l10n.spiceLevel),
              Row(
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      index < _spiceLevel ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: index < _spiceLevel ? Colors.orange : Colors.grey,
                      size: 32,
                    ),
                    onPressed: () => setState(() => _spiceLevel = (index + 1).toDouble()),
                  );
                }),
              ),
              const SizedBox(height: 32),

              SwitchListTile(
                title: Text(l10n.availability, style: const TextStyle(fontWeight: FontWeight.bold)),
                value: _isAvailable,
                activeColor: AppTheme.primaryBlue,
                onChanged: (v) => setState(() => _isAvailable = v),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(
                      builder: (context) => ModifierEditorSheet(
                        initialGroups: _modifierGroups,
                        onSave: (groups) => setState(() => _modifierGroups = groups),
                      ),
                    ));
                  },
                  icon: const Icon(Icons.tune),
                  label: Text(l10n.manageModifiers),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey[600])),
    );
  }

  Future<String?> _showNewCategoryDialog() async {
    String name = '';
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Category'),
        content: TextField(onChanged: (v) => name = v, decoration: const InputDecoration(hintText: 'Category name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, name), child: const Text('Add')),
        ],
      ),
    );
  }
}
