import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:boitex_pos/src/core/auth/auth_provider.dart';
import 'package:boitex_pos/src/core/auth/models/user.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(l10n.restaurantInfo.toUpperCase()),
          _buildCard([
            _buildTile(icon: Icons.store_rounded, title: l10n.restaurantName, subtitle: 'Boitex Fine Dining', onTap: () {}),
            _buildTile(icon: Icons.payments_rounded, title: l10n.currency, subtitle: '\USD', onTap: () {}),
          ]),
          
          const SizedBox(height: 32),
          
          if (user?.role == UserRole.admin) ...[
            _buildHeader(l10n.dashboard.toUpperCase()), // Placeholder for management
            _buildCard([
              _buildTile(icon: Icons.people_rounded, title: l10n.manageUsers, subtitle: l10n.userManagement, onTap: () => context.push('/settings/users')),
              _buildTile(icon: Icons.restaurant_menu_rounded, title: l10n.manageMenu, subtitle: l10n.menuManagement, onTap: () => context.push('/settings/menu')),
              _buildTile(icon: Icons.grid_view_rounded, title: l10n.editFloorPlan, subtitle: l10n.floorEditor, onTap: () => context.push('/settings/floor-editor')),
            ]),
            const SizedBox(height: 32),
          ],
          
          _buildHeader(l10n.profile.toUpperCase()),
          _buildCard([
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              leading: CircleAvatar(
                backgroundColor: AppTheme.primaryBlue,
                child: Text(user?.fullName[0] ?? '?', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              title: Text(user?.fullName ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(_getRoleName(user?.role, l10n), style: const TextStyle(fontSize: 10, letterSpacing: 1, color: AppTheme.primaryBlue)),
              trailing: TextButton.icon(
                onPressed: () => ref.read(authProvider.notifier).logout(),
                icon: const Icon(Icons.logout_rounded, size: 18, color: AppTheme.secondaryRed),
                label: Text(l10n.logout.toUpperCase(), style: const TextStyle(color: AppTheme.secondaryRed, fontWeight: FontWeight.bold)),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  String _getRoleName(UserRole? role, AppLocalizations l10n) {
    switch (role) {
      case UserRole.admin: return l10n.adminRole.toUpperCase();
      case UserRole.waiter: return l10n.waiterRole.toUpperCase();
      case UserRole.chef: return l10n.chefRole.toUpperCase();
      default: return '';
    }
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
