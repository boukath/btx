import 'package:boitex_pos/src/features/menu/models/modifier_option.dart';

class ModifierGroup {
  final int id;
  final String name;
  final bool isRequired;
  final int minSelection;
  final int maxSelection;
  final List<ModifierOption> options;

  const ModifierGroup({
    required this.id,
    required this.name,
    required this.isRequired,
    required this.minSelection,
    required this.maxSelection,
    required this.options,
  });

  ModifierGroup copyWith({
    int? id,
    String? name,
    bool? isRequired,
    int? minSelection,
    int? maxSelection,
    List<ModifierOption>? options,
  }) {
    return ModifierGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      isRequired: isRequired ?? this.isRequired,
      minSelection: minSelection ?? this.minSelection,
      maxSelection: maxSelection ?? this.maxSelection,
      options: options ?? this.options,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModifierGroup && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'isRequired': isRequired,
      'minSelection': minSelection,
      'maxSelection': maxSelection,
      'options': options.map((x) => x.toMap()).toList(),
    };
  }

  factory ModifierGroup.fromMap(Map<String, dynamic> map) {
    return ModifierGroup(
      id: map['id'],
      name: map['name'],
      isRequired: map['isRequired'],
      minSelection: map['minSelection'],
      maxSelection: map['maxSelection'],
      options: List<ModifierOption>.from(
        map['options']?.map((x) => ModifierOption.fromMap(x)) ?? [],
      ),
    );
  }
}
