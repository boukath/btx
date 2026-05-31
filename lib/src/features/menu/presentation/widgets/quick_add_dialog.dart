import 'package:flutter/material.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class QuickAddDialog extends StatefulWidget {
  final List<String> categories;
  const QuickAddDialog({super.key, required this.categories});

  @override
  State<QuickAddDialog> createState() => _QuickAddDialogState();
}

class _QuickAddDialogState extends State<QuickAddDialog> {
  final _formKey = GlobalKey<FormState>();
  String name = '';
  String category = '';
  double price = 0;

  @override
  void initState() {
    super.initState();
    if (widget.categories.isNotEmpty) {
      category = widget.categories.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.quickAdd),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              decoration: InputDecoration(labelText: l10n.itemName),
              validator: (v) => v == null || v.isEmpty ? l10n.fieldRequired : null,
              onChanged: (v) => name = v,
            ),
            DropdownButtonFormField<String>(
              value: category.isEmpty ? null : category,
              decoration: InputDecoration(labelText: l10n.category),
              items: widget.categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => category = v ?? ''),
            ),
            TextFormField(
              decoration: InputDecoration(labelText: l10n.price, suffixText: 'DA'),
              keyboardType: TextInputType.number,
              validator: (v) => v == null || v.isEmpty ? l10n.fieldRequired : null,
              onChanged: (v) => price = double.tryParse(v) ?? 0,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final newItem = MenuItem(
                id: DateTime.now().millisecondsSinceEpoch,
                name: name,
                category: category,
                price: price,
              );
              Navigator.pop(context, newItem);
            }
          },
          child: Text(l10n.confirm),
        ),
      ],
    );
  }
}
