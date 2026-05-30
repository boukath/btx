import 'package:flutter/material.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:flutter/services.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class SplitCheckDialog extends StatefulWidget {
  final Order order;
  final Function(int guestCount) onEqualSplit;
  final Function(List<List<int>> itemIndicesGroups) onCustomSplit;

  const SplitCheckDialog({
    super.key,
    required this.order,
    required this.onEqualSplit,
    required this.onCustomSplit,
  });

  @override
  State<SplitCheckDialog> createState() => _SplitCheckDialogState();
}

class _SplitCheckDialogState extends State<SplitCheckDialog> {
  final TextEditingController _guestCountController = TextEditingController(text: '2');
  bool _isCustomSplit = false;
  final List<Set<int>> _groups = [{}];
  int _activeGroupIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(_isCustomSplit ? l10n.customSplit : l10n.splitCheck),
      content: SizedBox(
        width: 500,
        child: _isCustomSplit ? _buildCustomSplit(l10n) : _buildEqualSplit(l10n),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        if (!_isCustomSplit)
          TextButton(
            onPressed: () => setState(() => _isCustomSplit = true),
            child: Text(l10n.customSplit),
          ),
        FilledButton(
          onPressed: _handleSplit,
          child: Text(l10n.splitAndPay),
        ),
      ],
    );
  }

  Widget _buildEqualSplit(AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.numberOfGuests), // Simple placeholder for explanation
        const SizedBox(height: 24),
        TextField(
          controller: _guestCountController,
          decoration: InputDecoration(
            labelText: l10n.numberOfGuests,
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.people_rounded),
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: 16),
        Text(
          '${l10n.total}: ${CurrencyFormatter.format(widget.order.total)}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ],
    );
  }

  Widget _buildCustomSplit(AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(_groups.length, (index) {
                    final isSelected = _activeGroupIndex == index;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text('${l10n.check} ${index + 1}'),
                        selected: isSelected,
                        onSelected: (_) => setState(() => _activeGroupIndex = index),
                      ),
                    );
                  }),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => setState(() {
                _groups.add({});
                _activeGroupIndex = _groups.length - 1;
              }),
            ),
          ],
        ),
        const Divider(),
        SizedBox(
          height: 300,
          child: ListView.builder(
            itemCount: widget.order.items.length,
            itemBuilder: (context, index) {
              final item = widget.order.items[index];
              final currentGroup = _groups.indexWhere((g) => g.contains(index));
              
              return CheckboxListTile(
                title: Text(item.item.name),
                subtitle: Text(CurrencyFormatter.format(item.totalPrice)),
                value: currentGroup == _activeGroupIndex,
                onChanged: (val) {
                  setState(() {
                    if (val == true) {
                      // Remove from any other group first
                      for (var g in _groups) {
                        g.remove(index);
                      }
                      _groups[_activeGroupIndex].add(index);
                    } else {
                      _groups[_activeGroupIndex].remove(index);
                    }
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _handleSplit() {
    if (_isCustomSplit) {
      final groups = _groups.where((g) => g.isNotEmpty).map((g) => g.toList()).toList();
      if (groups.isEmpty) return;
      widget.onCustomSplit(groups);
    } else {
      final count = int.tryParse(_guestCountController.text) ?? 1;
      if (count < 1) return;
      widget.onEqualSplit(count);
    }
    Navigator.of(context).pop();
  }
}
