import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:boitex_pos/src/core/auth/auth_provider.dart';
import 'package:boitex_pos/src/core/auth/models/user.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader('RESTAURANT'),
          _buildCard([
            _buildTile(icon: Icons.store_rounded, title: 'Store Name', subtitle: 'Boitex Fine Dining', onTap: () {}),
            _buildTile(icon: Icons.payments_rounded, title: 'Currency', subtitle: '\$ USD', onTap: () {}),
          ]),
          
          const SizedBox(height: 32),
          
          if (user?.role == UserRole.admin) ...[
            _buildHeader('MANAGEMENT'),
            _buildCard([
              _buildTile(icon: Icons.people_rounded, title: 'Team', subtitle: 'Manage staff accounts', onTap: () => context.push('/settings/users')),
              _buildTile(icon: Icons.restaurant_menu_rounded, title: 'Menu', subtitle: 'Editor items & modifiers', onTap: () => context.push('/settings/menu')),
              _buildTile(icon: Icons.grid_view_rounded, title: 'Floor Plan', subtitle: 'Designer studio', onTap: () => context.push('/settings/floor-editor')),
            ]),
            const SizedBox(height: 32),
          ],
          
          _buildHeader('SESSION'),
          _buildCard([
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              leading: CircleAvatar(
                backgroundColor: AppTheme.primaryBlue,
                child: Text(user?.fullName[0] ?? '?', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              title: Text(user?.fullName ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(user?.role.name.toUpperCase() ?? '', style: const TextStyle(fontSize: 10, letterSpacing: 1, color: AppTheme.primaryBlue)),
              trailing: TextButton.icon(
                onPressed: () => ref.read(authProvider.notifier).logout(),
                icon: const Icon(Icons.logout_rounded, size: 18, color: AppTheme.secondaryRed),
                label: const Text('LOGOUT', style: TextStyle(color: AppTheme.secondaryRed, fontWeight: FontWeight.bold)),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 12),
      child: Text(title, style: const TextStyle(fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20)],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildTile({required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      leading: Icon(icon, color: AppTheme.primaryBlue),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20, color: Colors.black12),
      onTap: onTap,
    );
  }
}
