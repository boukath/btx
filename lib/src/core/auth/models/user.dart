enum UserRole { admin, waiter, chef }

class User {
  final String id;
  final String username;
  final String password;
  final String fullName;
  final UserRole role;
  final bool isActive;

  const User({
    required this.id,
    required this.username,
    required this.password,
    required this.fullName,
    required this.role,
    this.isActive = true,
  });

  User copyWith({
    String? id,
    String? username,
    String? password,
    String? fullName,
    UserRole? role,
    bool? isActive,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      password: password ?? this.password,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'fullName': fullName,
      'role': role.name,
      'isActive': isActive,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'],
      password: map['password'],
      fullName: map['fullName'],
      role: UserRole.values.firstWhere((e) => e.name == map['role']),
      isActive: map['isActive'] ?? true,
    );
  }
}
