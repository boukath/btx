import 'package:flutter/material.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_group.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_option.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';

class ModifierSheet extends StatefulWidget {
  final MenuItem item;
  final Function(List<ModifierChoice> choices, Course course, String? notes) onAdd;

  const ModifierSheet({
    super.key,
    required this.item,
    required this.onAdd,
  });

  static void show(BuildContext context, MenuItem item, Function(List<ModifierChoice>, Course, String?) onAdd) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ModifierSheet(item: item, onAdd: onAdd),
    );
  }

  @override
  State<ModifierSheet> createState() => _ModifierSheetState();
}

class _ModifierSheetState extends State<ModifierSheet> {
  final Map<int, List<ModifierOption>> _selections = {};
  final TextEditingController _notesController = TextEditingController();
  Course _selectedCourse = Course.main;

  void _toggleOption(ModifierGroup group, ModifierOption option) {
    setState(() {
      final current = _selections[group.id] ?? [];
      if (current.contains(option)) {
        current.remove(option);
      } else {
        if (group.maxSelection == 1) {
          _selections[group.id] = [option];
        } else if (current.length < group.maxSelection) {
          current.add(option);
          _selections[group.id] = current;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                children: [
                  Expanded(child: Text(widget.item.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  const Text('Select Course', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                  const SizedBox(height: 12),
                  Row(
                    children: Course.values.map((c) => Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(c.displayName),
                        selected: _selectedCourse == c,
                        onSelected: (s) => setState(() => _selectedCourse = c),
                      ),
                    )).toList(),
                  ),
                  const SizedBox(height: 32),
                  ...widget.item.modifierGroups.map((group) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(group.name.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue, letterSpacing: 1)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: group.options.map((opt) => ChoiceChip(
                          label: Text(opt.name),
                          selected: (_selections[group.id] ?? []).contains(opt),
                          onSelected: (_) => _toggleOption(group, opt),
                        )).toList(),
                      ),
                      const SizedBox(height: 24),
                    ],
                  )),
                  TextField(
                    controller: _notesController,
                    decoration: const InputDecoration(labelText: 'Special Notes (optional)'),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    final choices = _selections.entries.map((e) {
                      final group = widget.item.modifierGroups.firstWhere((g) => g.id == e.key);
                      return ModifierChoice(group: group, selectedOptions: e.value);
                    }).toList();
                    widget.onAdd(choices, _selectedCourse, _notesController.text.isNotEmpty ? _notesController.text : null);
                    Navigator.pop(context);
                  },
                  child: const Text('ADD TO CART'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
