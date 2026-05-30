enum TableStatus { available, occupied, dirty, reserved, paying }

class TableModel {
  final int id;
  final String number;
  final int seats;
  final TableStatus status;
  final double x;
  final double y;
  final DateTime? seatedAt;
  final String? serverName;
  final String? guestName;
  final bool hasPendingCustomerOrder;

  TableModel({
    required this.id,
    required this.number,
    required this.seats,
    required this.status,
    this.x = 0.0,
    this.y = 0.0,
    this.seatedAt,
    this.serverName,
    this.guestName,
    this.hasPendingCustomerOrder = false,
  });

  TableModel copyWith({
    int? id,
    String? number,
    int? seats,
    TableStatus? status,
    double? x,
    double? y,
    DateTime? seatedAt,
    String? serverName,
    String? guestName,
    bool? hasPendingCustomerOrder,
  }) {
    return TableModel(
      id: id ?? this.id,
      number: number ?? this.number,
      seats: seats ?? this.seats,
      status: status ?? this.status,
      x: x ?? this.x,
      y: y ?? this.y,
      seatedAt: seatedAt ?? this.seatedAt,
      serverName: serverName ?? this.serverName,
      guestName: guestName ?? this.guestName,
      hasPendingCustomerOrder: hasPendingCustomerOrder ?? this.hasPendingCustomerOrder,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'number': number,
      'seats': seats,
      'status': status.name,
      'x': x,
      'y': y,
      'seatedAt': seatedAt?.toIso8601String(),
      'serverName': serverName,
      'guestName': guestName,
      'hasPendingCustomerOrder': hasPendingCustomerOrder,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TableModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
