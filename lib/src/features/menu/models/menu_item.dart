import 'package:boitex_pos/src/features/menu/models/modifier_group.dart';

class MenuItem {
  final int id;
  final String name;
  final String category;
  final double price;
  final List<ModifierGroup> modifierGroups;
  final String? imageUrl;
  final String? description;
  final List<String> dietaryTags;
  final int? prepTimeMinutes;
  final bool isAvailable;
  final int sortOrder;
  final int spiceLevel; // 0-5
  final int? calories;

  const MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.modifierGroups = const [],
    this.imageUrl,
    this.description,
    this.dietaryTags = const [],
    this.prepTimeMinutes,
    this.isAvailable = true,
    this.sortOrder = 0,
    this.spiceLevel = 0,
    this.calories,
  });

  MenuItem copyWith({
    int? id,
    String? name,
    String? category,
    double? price,
    List<ModifierGroup>? modifierGroups,
    String? imageUrl,
    String? description,
    List<String>? dietaryTags,
    int? prepTimeMinutes,
    bool? isAvailable,
    int? sortOrder,
    int? spiceLevel,
    int? calories,
  }) {
    return MenuItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      modifierGroups: modifierGroups ?? this.modifierGroups,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      dietaryTags: dietaryTags ?? this.dietaryTags,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      isAvailable: isAvailable ?? this.isAvailable,
      sortOrder: sortOrder ?? this.sortOrder,
      spiceLevel: spiceLevel ?? this.spiceLevel,
      calories: calories ?? this.calories,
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
      'imageUrl': imageUrl,
      'description': description,
      'dietaryTags': dietaryTags,
      'prepTimeMinutes': prepTimeMinutes,
      'isAvailable': isAvailable,
      'sortOrder': sortOrder,
      'spiceLevel': spiceLevel,
      'calories': calories,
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
      imageUrl: map['imageUrl'],
      description: map['description'],
      dietaryTags: List<String>.from(map['dietaryTags'] ?? []),
      prepTimeMinutes: map['prepTimeMinutes'],
      isAvailable: map['isAvailable'] ?? true,
      sortOrder: map['sortOrder'] ?? 0,
      spiceLevel: map['spiceLevel'] ?? 0,
      calories: map['calories'],
    );
  }
}
