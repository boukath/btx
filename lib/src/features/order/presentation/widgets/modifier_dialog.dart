import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_group.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_option.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class ModifierDialog extends StatefulWidget {
  final MenuItem item;
  final Function(List<ModifierChoice> choices, Course course, String? notes) onAdd;

  const ModifierDialog({
    super.key,
    required this.item,
    required this.onAdd,
  });

  static Future<void> show(
      BuildContext context,
      MenuItem item,
      Function(List<ModifierChoice>, Course, String?) onAdd
      ) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ModifierDialog(
        item: item,
        onAdd: onAdd,
      ),
    );
  }

  @override
  State<ModifierDialog> createState() => _ModifierDialogState();
}

class _ModifierDialogState extends State<ModifierDialog> {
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

  String _getCourseDisplayName(Course course, AppLocalizations l10n) {
    switch (course) {
      case Course.appetizer: return l10n.appetizer;
      case Course.main: return l10n.main;
      case Course.dessert: return l10n.dessert;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isPhone = screenWidth < 600;

    return DraggableScrollableSheet(
      initialChildSize: isPhone ? 0.95 : 0.85,
      minChildSize: 0.5,
      maxChildSize: 1.0,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(isPhone ? 20 : 24),
              child: Row(
                children: [
                  Expanded(
                    child: Text(widget.item.name, 
                        style: TextStyle(
                          fontSize: isPhone ? 20 : 24, 
                          fontWeight: FontWeight.bold, 
                          color: AppTheme.textPrimary
                        )),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: EdgeInsets.symmetric(horizontal: isPhone ? 20 : 24),
                children: [
                  DropdownButtonFormField<Course>(
                    value: _selectedCourse,
                    decoration: InputDecoration(labelText: l10n.course),
                    items: Course.values
                        .map((c) => DropdownMenuItem(value: c, child: Text(_getCourseDisplayName(c, l10n))))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedCourse = v!),
                  ),
                  const SizedBox(height: 32),
                  ...widget.item.modifierGroups.map((group) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(group.name.toUpperCase(), 
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue, letterSpacing: 1)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: group.options.map((opt) {
                          final isSelected = (_selections[group.id] ?? []).contains(opt);
                          final priceLabel = opt.priceAdjustment > 0 ? ' (+${CurrencyFormatter.format(opt.priceAdjustment)})' : '';
                          return ChoiceChip(
                            label: Text('${opt.name}$priceLabel'),
                            selected: isSelected,
                            onSelected: (_) => _toggleOption(group, opt),
                            padding: isPhone ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8) : null,
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                    ],
                  )),
                  TextField(
                    controller: _notesController,
                    decoration: InputDecoration(labelText: l10n.specialInstructions),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 100), // Space for bottom button
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(isPhone ? 20 : 24),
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
                  child: Text(l10n.addToOrder.toUpperCase()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
