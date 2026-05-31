import 'package:flutter/material.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';

class DietaryTagsSelector extends StatelessWidget {
  final List<String> selectedTags;
  final Function(List<String>) onChanged;

  static const List<Map<String, dynamic>> tags = [
    {'name': 'Vegetarian', 'color': Colors.green},
    {'name': 'Vegan', 'color': Colors.lightGreen},
    {'name': 'Gluten-Free', 'color': Colors.orange},
    {'name': 'Halal', 'color': Colors.blue},
    {'name': 'Spicy', 'color': Colors.red},
    {'name': 'Contains Nuts', 'color': Colors.brown},
  ];

  const DietaryTagsSelector({
    super.key,
    required this.selectedTags,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: tags.map((tag) {
        final isSelected = selectedTags.contains(tag['name']);
        return FilterChip(
          label: Text(tag['name']),
          selected: isSelected,
          selectedColor: (tag['color'] as Color).withValues(alpha: 0.2),
          checkmarkColor: tag['color'],
          labelStyle: TextStyle(
            color: isSelected ? tag['color'] : Colors.grey[700],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
          onSelected: (selected) {
            final newList = List<String>.from(selectedTags);
            if (selected) {
              newList.add(tag['name']);
            } else {
              newList.remove(tag['name']);
            }
            onChanged(newList);
          },
        );
      }).toList(),
    );
  }
}
