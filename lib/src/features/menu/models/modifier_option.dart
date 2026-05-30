class ModifierOption {
  final int id;
  final String name;
  final double priceAdjustment;

  const ModifierOption({
    required this.id,
    required this.name,
    this.priceAdjustment = 0.0,
  });

  ModifierOption copyWith({
    int? id,
    String? name,
    double? priceAdjustment,
  }) {
    return ModifierOption(
      id: id ?? this.id,
      name: name ?? this.name,
      priceAdjustment: priceAdjustment ?? this.priceAdjustment,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModifierOption && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'priceAdjustment': priceAdjustment,
    };
  }

  factory ModifierOption.fromMap(Map<String, dynamic> map) {
    return ModifierOption(
      id: map['id'],
      name: map['name'],
      priceAdjustment: (map['priceAdjustment'] as num).toDouble(),
    );
  }
}
