import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/core/auth/models/user.dart';
import 'package:boitex_pos/src/core/auth/providers/user_provider.dart';

class AuthNotifier extends StateNotifier<User?> {
  final Ref _ref;

  AuthNotifier(this._ref) : super(null);

  // Updated to only accept username and password
  Future<void> login(String username, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Removed restaurantId validation
    if (username.trim().isEmpty || password.trim().isEmpty) {
      throw Exception("Invalid credentials. All fields are required.");
    }

    final user = _ref.read(userProvider.notifier).authenticate(username, password);

    if (user == null) {
      throw Exception("Invalid username or password, or account is disabled.");
    }

    state = user;
  }

  void logout() {
    state = null;
  }

  User? get currentUser => state;
}

// Global provider for the auth state
final authProvider = StateNotifierProvider<AuthNotifier, User?>((ref) {
  return AuthNotifier(ref);
});