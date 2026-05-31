import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/core/auth/models/user.dart';
import 'package:boitex_pos/src/core/auth/providers/user_provider.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class UserEditDialog extends ConsumerStatefulWidget {
  final User? user;

  const UserEditDialog({super.key, this.user});

  @override
  ConsumerState<UserEditDialog> createState() => _UserEditDialogState();
}

class _UserEditDialogState extends ConsumerState<UserEditDialog> {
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
    _passwordController = TextEditingController(); // Empty password by default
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
    final isEditing = widget.user != null;

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: ListView(
            controller: scrollController,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? l10n.editUser : l10n.addUser,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppTheme.textPrimary),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              
              _buildLabel(l10n.username),
              const SizedBox(height: 8),
              TextFormField(
                controller: _usernameController,
                decoration: _inputDecoration(l10n.username),
                validator: (val) {
                  if (val == null || val.isEmpty) return l10n.fieldRequired;
                  if (!ref.read(userProvider.notifier).isUsernameUnique(val, widget.user?.id)) {
                    return "Username already exists"; // Add localized string if available
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              _buildLabel(l10n.password),
              const SizedBox(height: 8),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: _inputDecoration(isEditing ? "Leave blank to keep unchanged" : l10n.password),
                validator: (val) {
                  if (!isEditing && (val == null || val.isEmpty)) return l10n.fieldRequired;
                  return null;
                },
              ),
              const SizedBox(height: 24),

              _buildLabel(l10n.fullName),
              const SizedBox(height: 8),
              TextFormField(
                controller: _fullNameController,
                decoration: _inputDecoration(l10n.fullName),
                validator: (val) => val == null || val.isEmpty ? l10n.fieldRequired : null,
              ),
              const SizedBox(height: 24),

              _buildLabel(l10n.role),
              const SizedBox(height: 8),
              DropdownButtonFormField<UserRole>(
                value: _role,
                decoration: _inputDecoration(l10n.role),
                items: UserRole.values.map((r) => DropdownMenuItem(
                  value: r,
                  child: Text(_getRoleLabel(r, l10n)),
                )).toList(),
                onChanged: (val) => setState(() => _role = val!),
              ),
              const SizedBox(height: 24),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.isActive, style: const TextStyle(fontWeight: FontWeight.bold)),
                value: _isActive,
                activeColor: AppTheme.primaryBlue,
                onChanged: (val) => setState(() => _isActive = val),
              ),
              
              const SizedBox(height: 48),
              
              SizedBox(
                width: double.infinity,
                height: 56,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primaryBlue, Color(0xFF1D4ED8)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      l10n.save.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.grey[400], letterSpacing: 1.2),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.grey[50],
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey[200]!)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey[200]!)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppTheme.primaryBlue)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    );
  }

  String _getRoleLabel(UserRole r, AppLocalizations l10n) {
    switch (r) {
      case UserRole.admin: return l10n.adminRole;
      case UserRole.waiter: return l10n.waiterRole;
      case UserRole.chef: return l10n.chefRole;
    }
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final l10n = AppLocalizations.of(context);
      final password = _passwordController.text.isNotEmpty 
          ? _passwordController.text 
          : (widget.user?.password ?? '');

      final user = User(
        id: widget.user?.id ?? '',
        username: _usernameController.text.trim(),
        password: password,
        fullName: _fullNameController.text.trim(),
        role: _role,
        isActive: _isActive,
      );

      if (widget.user == null) {
        ref.read(userProvider.notifier).addUser(user);
      } else {
        ref.read(userProvider.notifier).updateUser(widget.user!.id, user);
      }

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.userSaved)));
    }
  }
}
