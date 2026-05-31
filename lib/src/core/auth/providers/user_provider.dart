import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:boitex_pos/src/core/auth/models/user.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';

class UserNotifier extends StateNotifier<List<User>> {
  final Ref ref;
  final Box _box = Hive.box('users');
  final _uuid = const Uuid();

  UserNotifier(this.ref) : super([]) {
    _loadUsers();
  }

  void _loadUsers() {
    final List<dynamic> savedUsers = _box.get('user_list', defaultValue: []);
    if (savedUsers.isEmpty) {
      // Default admin
      final defaultAdmin = User(
        id: _uuid.v4(),
        username: 'admin',
        password: '1234',
        fullName: 'Administrator',
        role: UserRole.admin,
        isActive: true,
      );
      state = [defaultAdmin];
      _saveToHive();
    } else {
      state = savedUsers.map((u) => User.fromMap(Map<String, dynamic>.from(u))).toList();
    }
  }

  void _saveToHive() {
    _box.put('user_list', state.map((u) => u.toMap()).toList());
    _broadcastUsers();
  }

  void _broadcastUsers() {
    final connectionState = ref.read(connectionProvider);
    if (connectionState.mode == PosMode.main) {
      ref.read(connectionProvider.notifier).broadcast({
        'type': 'users_updated',
        'payload': state.map((u) => u.toMap()).toList(),
      });
    }
  }

  void setUsers(List<User> users) {
    state = users;
    _box.put('user_list', state.map((u) => u.toMap()).toList());
  }

  void addUser(User user) {
    final newUser = user.copyWith(id: _uuid.v4());
    state = [...state, newUser];
    _saveToHive();
  }

  void updateUser(String id, User updatedUser) {
    state = [
      for (final user in state)
        if (user.id == id) updatedUser else user
    ];
    _saveToHive();
  }

  void deleteUser(String id) {
    state = state.where((user) => user.id != id).toList();
    _saveToHive();
  }

  User? authenticate(String username, String password) {
    try {
      return state.firstWhere(
        (user) =>
            user.username == username &&
            user.password == password &&
            user.isActive,
      );
    } catch (_) {
      return null;
    }
  }

  bool isUsernameUnique(String username, String? excludeId) {
    return !state.any((u) => u.username == username && u.id != excludeId);
  }
}

final userProvider = StateNotifierProvider<UserNotifier, List<User>>((ref) {
  return UserNotifier(ref);
});
