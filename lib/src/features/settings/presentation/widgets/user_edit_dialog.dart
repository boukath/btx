import 'package:flutter/material.dart';
import 'package:boitex_pos/src/core/auth/models/user.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class UserEditDialog extends StatefulWidget {
  final User? user;

  const UserEditDialog({super.key, this.user});

  @override
  State<UserEditDialog> createState() => _UserEditDialogState();
}

class _UserEditDialogState extends State<UserEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  late TextEditingController _fullNameController;
  late UserRole _role;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.user?.username ?? '');
    _passwordController = TextEditingController(text: widget.user?.password ?? '');
    _fullNameController = TextEditingController(text: widget.user?.fullName ?? '');
    _role = widget.user?.role ?? UserRole.waiter;
    _isActive = widget.user?.isActive ?? true;
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _fullNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(widget.user == null ? l10n.addUser : l10n.editUser),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _usernameController,
                decoration: InputDecoration(labelText: l10n.usernameLabel),
                validator: (val) => val == null || val.isEmpty ? l10n.fieldRequired : null,
              ),
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(labelText: l10n.passwordLabel),
                validator: (val) => val == null || val.isEmpty ? l10n.fieldRequired : null,
              ),
              TextFormField(
                controller: _fullNameController,
                decoration: InputDecoration(labelText: l10n.fullName),
                validator: (val) => val == null || val.isEmpty ? l10n.fieldRequired : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<UserRole>(
                value: _role,
                decoration: InputDecoration(labelText: l10n.role),
                items: UserRole.values
                    .map((r) => DropdownMenuItem(
                          value: r,
                          child: Text(_getRoleName(r, l10n)),
                        ))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _role = val);
                },
              ),
              SwitchListTile(
                title: Text(l10n.isActive),
                value: _isActive,
                onChanged: (val) => setState(() => _isActive = val),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final newUser = User(
                id: widget.user?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                username: _usernameController.text,
                password: _passwordController.text,
                fullName: _fullNameController.text,
                role: _role,
                isActive: _isActive,
              );
              Navigator.pop(context, newUser);
            }
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }

  String _getRoleName(UserRole role, AppLocalizations l10n) {
    if (role == UserRole.admin) return l10n.admin.toUpperCase();
    if (role == UserRole.waiter) return l10n.waiter.toUpperCase();
    return '';
  }
}
