import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_group.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_option.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:path/path.dart' as p;

class MenuNotifier extends StateNotifier<List<MenuItem>> {
  final Ref ref;
  MenuNotifier(this.ref) : super(_initialMenu);

  void addItem(MenuItem item) {
    state = [...state, item];
    _syncMenu();
  }

  void updateItem(int id, MenuItem updatedItem) {
    state = [
      for (final item in state)
        if (item.id == id) updatedItem else item
    ];
    _syncMenu();
  }

  void deleteItem(int id) async {
    final item = state.firstWhere((item) => item.id == id);
    if (item.imageUrl != null) {
      final appDocDir = await getApplicationDocumentsDirectory();
      final fileName = item.imageUrl!.split('/').last;
      final file = File(p.join(appDocDir.path, 'menu_images', fileName));
      if (await file.exists()) {
        await file.delete();
      }
    }
    state = state.where((item) => item.id != id).toList();
    _syncMenu();
  }

  void setMenu(List<MenuItem> menu) {
    state = menu;
  }

  void reorderItems(int oldIndex, int newIndex) {
    final list = [...state];
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    
    // Update sortOrder for all items
    state = list.asMap().entries.map((e) => e.value.copyWith(sortOrder: e.key)).toList();
    _syncMenu();
  }

  void _syncMenu() {
    final connectionState = ref.read(connectionProvider);
    if (connectionState.mode == PosMode.main) {
      ref.read(connectionProvider.notifier).broadcast({
        'type': 'menu_updated',
        'payload': state.map((m) => m.toMap()).toList(),
      });
    }
  }

  static const _tempGroup = ModifierGroup(
    id: 1,
    name: 'Temperature',
    isRequired: true,
    minSelection: 1,
    maxSelection: 1,
    options: [
      ModifierOption(id: 101, name: 'Rare'),
      ModifierOption(id: 102, name: 'Medium Rare'),
      ModifierOption(id: 103, name: 'Medium'),
      ModifierOption(id: 104, name: 'Medium Well'),
      ModifierOption(id: 105, name: 'Well Done'),
    ],
  );

  static final List<MenuItem> _initialMenu = [
    // --- Appetizers ---
    const MenuItem(
        id: 1,
        name: 'Caesar Salad',
        category: 'Appetizers',
        price: 850.00,
        sortOrder: 0,
        modifierGroups: [
          ModifierGroup(
            id: 2,
            name: 'Add Protein',
            isRequired: false,
            minSelection: 0,
            maxSelection: 1,
            options: [
              ModifierOption(id: 201, name: 'Grilled Chicken', priceAdjustment: 400.00),
              ModifierOption(id: 202, name: 'Shrimp', priceAdjustment: 500.00),
            ],
          )
        ]
    ),
    const MenuItem(id: 2, name: 'Garlic Bread', category: 'Appetizers', price: 400.00, sortOrder: 1),
    const MenuItem(id: 3, name: 'Mozzarella Sticks', category: 'Appetizers', price: 650.00, sortOrder: 2),
    const MenuItem(id: 4, name: 'Soup of the Day', category: 'Appetizers', price: 550.00, sortOrder: 3),

    // --- Mains ---
    const MenuItem(id: 5, name: 'Grilled Salmon', category: 'Mains', price: 1800.00, sortOrder: 4),
    const MenuItem(
        id: 6,
        name: 'Ribeye Steak',
        category: 'Mains',
        price: 2450.00,
        sortOrder: 5,
        modifierGroups: [
          _tempGroup,
          ModifierGroup(
              id: 3,
              name: 'Sides',
              isRequired: false,
              minSelection: 0,
              maxSelection: 2,
              options: [
                ModifierOption(id: 301, name: 'Mashed Potatoes', priceAdjustment: 200.00),
                ModifierOption(id: 302, name: 'Fries', priceAdjustment: 150.00),
                ModifierOption(id: 303, name: 'Seasonal Veggies', priceAdjustment: 250.00),
              ]
          ),
          ModifierGroup(
              id: 4,
              name: 'Extras',
              isRequired: false,
              minSelection: 0,
              maxSelection: 3,
              options: [
                ModifierOption(id: 401, name: 'Grilled Onions', priceAdjustment: 100.00),
                ModifierOption(id: 402, name: 'Blue Cheese Crust', priceAdjustment: 300.00),
              ]
          )
        ]
    ),
    const MenuItem(id: 7, name: 'Margherita Pizza', category: 'Mains', price: 1200.00, sortOrder: 6),
    const MenuItem(
        id: 8,
        name: 'Classic Burger',
        category: 'Mains',
        price: 1450.00,
        sortOrder: 7,
        modifierGroups: [
          _tempGroup,
          ModifierGroup(
              id: 5,
              name: 'Toppings',
              isRequired: false,
              minSelection: 0,
              maxSelection: 4,
              options: [
                ModifierOption(id: 501, name: 'Lettuce', priceAdjustment: 0.00),
                ModifierOption(id: 502, name: 'Tomato', priceAdjustment: 0.00),
                ModifierOption(id: 503, name: 'Pickles', priceAdjustment: 0.00),
                ModifierOption(id: 504, name: 'Bacon', priceAdjustment: 200.00),
                ModifierOption(id: 505, name: 'Cheese', priceAdjustment: 150.00),
              ]
          )
        ]
    ),

    // --- Drinks ---
    const MenuItem(id: 9, name: 'Coca Cola', category: 'Drinks', price: 250.00, sortOrder: 8),
    const MenuItem(id: 10, name: 'Lemonade', category: 'Drinks', price: 300.00, sortOrder: 9),

    // --- Desserts ---
    const MenuItem(id: 13, name: 'Cheesecake', category: 'Desserts', price: 600.00, sortOrder: 10),
  ];
}

final menuProvider = StateNotifierProvider<MenuNotifier, List<MenuItem>>((ref) {
  return MenuNotifier(ref);
});
