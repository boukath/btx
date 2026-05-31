import 'package:flutter/material.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_group.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_option.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class ModifierEditorSheet extends StatefulWidget {
  final List<ModifierGroup> initialGroups;
  final Function(List<ModifierGroup>) onSave;

  const ModifierEditorSheet({
    super.key,
    required this.initialGroups,
    required this.onSave,
  });

  @override
  State<ModifierEditorSheet> createState() => _ModifierEditorSheetState();
}

class _ModifierEditorSheetState extends State<ModifierEditorSheet> {
  late List<ModifierGroup> groups;

  @override
  void initState() {
    super.initState();
    groups = List.from(widget.initialGroups);
  }

  void _addGroup() {
    setState(() {
      groups.add(ModifierGroup(
        id: DateTime.now().millisecondsSinceEpoch,
        name: '',
        isRequired: false,
        minSelection: 0,
        maxSelection: 1,
        options: [],
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.modifiers),
        actions: [
          TextButton(
            onPressed: () {
              widget.onSave(groups);
              Navigator.pop(context);
            },
            child: Text(l10n.save, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: groups.length,
        itemBuilder: (context, index) {
          final group = groups[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: group.name,
                          decoration: InputDecoration(labelText: l10n.groupName),
                          onChanged: (val) => groups[index] = group.copyWith(name: val),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => setState(() => groups.removeAt(index)),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: CheckboxListTile(
                          title: Text(l10n.isRequired),
                          value: group.isRequired,
                          onChanged: (val) => setState(() => groups[index] = group.copyWith(isRequired: val ?? false)),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                  const Divider(),
                  Text(l10n.options, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ...group.options.asMap().entries.map((entry) {
                    final optIdx = entry.key;
                    final opt = entry.value;
                    return Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            initialValue: opt.name,
                            decoration: InputDecoration(labelText: l10n.optionName),
                            onChanged: (val) {
                              final newOpts = List<ModifierOption>.from(group.options);
                              newOpts[optIdx] = opt.copyWith(name: val);
                              groups[index] = group.copyWith(options: newOpts);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            initialValue: opt.priceAdjustment.toString(),
                            decoration: InputDecoration(labelText: l10n.price, suffixText: 'DA'),
                            keyboardType: TextInputType.number,
                            onChanged: (val) {
                              final newOpts = List<ModifierOption>.from(group.options);
                              newOpts[optIdx] = opt.copyWith(priceAdjustment: double.tryParse(val) ?? 0);
                              groups[index] = group.copyWith(options: newOpts);
                            },
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                          onPressed: () => setState(() {
                            final newOpts = List<ModifierOption>.from(group.options);
                            newOpts.removeAt(optIdx);
                            groups[index] = group.copyWith(options: newOpts);
                          }),
                        ),
                      ],
                    );
                  }),
                  TextButton.icon(
                    onPressed: () => setState(() {
                      final newOpts = List<ModifierOption>.from(group.options);
                      newOpts.add(ModifierOption(id: DateTime.now().millisecondsSinceEpoch, name: ''));
                      groups[index] = group.copyWith(options: newOpts);
                    }),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addOption),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addGroup,
        label: Text(l10n.addModifierGroup),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
