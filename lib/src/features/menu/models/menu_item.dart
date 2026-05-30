import 'package:boitex_pos/src/features/menu/models/modifier_group.dart';

class MenuItem {
  final int id;
  final String name;
  final String category;
  final double price;
  final List<ModifierGroup> modifierGroups;

  const MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.modifierGroups = const [],
  });

  MenuItem copyWith({
    int? id,
    String? name,
    String? category,
    double? price,
    List<ModifierGroup>? modifierGroups,
  }) {
    return MenuItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      modifierGroups: modifierGroups ?? this.modifierGroups,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is MenuItem && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'modifierGroups': modifierGroups.map((x) => x.toMap()).toList(),
    };
  }

  factory MenuItem.fromMap(Map<String, dynamic> map) {
    return MenuItem(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      price: (map['price'] as num).toDouble(),
      modifierGroups: List<ModifierGroup>.from(
        map['modifierGroups']?.map((x) => ModifierGroup.fromMap(x)) ?? [],
      ),
    );
  }
}
