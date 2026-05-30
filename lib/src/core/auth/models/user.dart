enum UserRole { admin, waiter }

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
}
