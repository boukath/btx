import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_group.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_option.dart';

class MenuNotifier extends StateNotifier<List<MenuItem>> {
  MenuNotifier() : super(_initialMenu);

  void addItem(MenuItem item) {
    state = [...state, item];
  }

  void updateItem(int id, MenuItem updatedItem) {
    state = [
      for (final item in state)
        if (item.id == id) updatedItem else item
    ];
  }

  void deleteItem(int id) {
    state = state.where((item) => item.id != id).toList();
  }

  void setMenu(List<MenuItem> menu) {
    state = menu;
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
        price: 8.50,
        modifierGroups: [
          ModifierGroup(
            id: 2,
            name: 'Add Protein',
            isRequired: false,
            minSelection: 0,
            maxSelection: 1,
            options: [
              ModifierOption(id: 201, name: 'Grilled Chicken', priceAdjustment: 4.00),
              ModifierOption(id: 202, name: 'Shrimp', priceAdjustment: 5.00),
            ],
          )
        ]
    ),
    const MenuItem(id: 2, name: 'Garlic Bread', category: 'Appetizers', price: 4.00),
    const MenuItem(id: 3, name: 'Mozzarella Sticks', category: 'Appetizers', price: 6.50),
    const MenuItem(id: 4, name: 'Soup of the Day', category: 'Appetizers', price: 5.50),

    // --- Mains ---
    const MenuItem(id: 5, name: 'Grilled Salmon', category: 'Mains', price: 18.00),
    const MenuItem(
        id: 6,
        name: 'Ribeye Steak',
        category: 'Mains',
        price: 24.50,
        modifierGroups: [
          _tempGroup,
          ModifierGroup(
              id: 3,
              name: 'Sides',
              isRequired: false,
              minSelection: 0,
              maxSelection: 2,
              options: [
                ModifierOption(id: 301, name: 'Mashed Potatoes', priceAdjustment: 2.00),
                ModifierOption(id: 302, name: 'Fries', priceAdjustment: 1.50),
                ModifierOption(id: 303, name: 'Seasonal Veggies', priceAdjustment: 2.50),
              ]
          ),
          ModifierGroup(
              id: 4,
              name: 'Extras',
              isRequired: false,
              minSelection: 0,
              maxSelection: 3,
              options: [
                ModifierOption(id: 401, name: 'Grilled Onions', priceAdjustment: 1.00),
                ModifierOption(id: 402, name: 'Blue Cheese Crust', priceAdjustment: 3.00),
              ]
          )
        ]
    ),
    const MenuItem(id: 7, name: 'Margherita Pizza', category: 'Mains', price: 12.00),
    const MenuItem(
        id: 8,
        name: 'Classic Burger',
        category: 'Mains',
        price: 14.50,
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
                ModifierOption(id: 504, name: 'Bacon', priceAdjustment: 2.00),
                ModifierOption(id: 505, name: 'Cheese', priceAdjustment: 1.50),
              ]
          )
        ]
    ),

    // --- Drinks ---
    const MenuItem(id: 9, name: 'Coca Cola', category: 'Drinks', price: 2.50),
    const MenuItem(id: 10, name: 'Lemonade', category: 'Drinks', price: 3.00),

    // --- Desserts ---
    const MenuItem(id: 13, name: 'Cheesecake', category: 'Desserts', price: 6.00),
  ];
}

final menuProvider = StateNotifierProvider<MenuNotifier, List<MenuItem>>((ref) {
  return MenuNotifier();
});
