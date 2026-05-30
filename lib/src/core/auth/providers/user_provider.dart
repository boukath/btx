import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/core/auth/models/user.dart';

class UserNotifier extends StateNotifier<List<User>> {
  UserNotifier()
      : super([
          const User(
            id: '1',
            username: 'admin',
            password: '1234',
            fullName: 'Admin User',
            role: UserRole.admin,
          ),
          const User(
            id: '2',
            username: 'waiter',
            password: '1234',
            fullName: 'Waiter User',
            role: UserRole.waiter,
          ),
        ]);

  void addUser(User user) {
    state = [...state, user];
  }

  void updateUser(String id, User updatedUser) {
    state = [
      for (final user in state)
        if (user.id == id) updatedUser else user
    ];
  }

  void deleteUser(String id) {
    state = state.where((user) => user.id != id).toList();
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
}

final userProvider = StateNotifierProvider<UserNotifier, List<User>>((ref) {
  return UserNotifier();
});
