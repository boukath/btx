import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/core/auth/models/user.dart';
import 'package:boitex_pos/src/core/auth/providers/user_provider.dart';
import 'package:boitex_pos/src/features/settings/presentation/widgets/user_edit_dialog.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class UserManagementScreen extends ConsumerWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(userProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.userManagement)),
      body: ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              title: Text(user.fullName),
              subtitle: Text('${user.username} • ${_getRoleName(user.role, l10n)}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch(
                    value: user.isActive,
                    onChanged: (val) {
                      ref.read(userProvider.notifier).updateUser(user.id, user.copyWith(isActive: val));
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () async {
                      final updatedUser = await showDialog<User>(
                        context: context,
                        builder: (context) => UserEditDialog(user: user),
                      );
                      if (updatedUser != null) {
                        ref.read(userProvider.notifier).updateUser(user.id, updatedUser);
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text(l10n.deleteTable), // Using deleteTable as generic delete
                          content: const Text('Are you sure?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                              onPressed: () {
                                ref.read(userProvider.notifier).deleteUser(user.id);
                                Navigator.pop(context);
                              },
                              child: Text(l10n.delete),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newUser = await showDialog<User>(
            context: context,
            builder: (context) => const UserEditDialog(),
          );
          if (newUser != null) {
            ref.read(userProvider.notifier).addUser(newUser);
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  String _getRoleName(UserRole role, AppLocalizations l10n) {
    if (role == UserRole.admin) return l10n.admin.toUpperCase();
    if (role == UserRole.waiter) return l10n.waiter.toUpperCase();
    return '';
  }
}
