import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:boitex_pos/src/core/auth/auth_provider.dart';
import 'package:boitex_pos/src/core/auth/models/user.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/action_bar_button.dart';

/// Settings shortcut – only rendered when the logged-in user is an admin.
/// Navigates to /settings/menu on tap.
class SettingsActionButton extends ConsumerWidget {
  const SettingsActionButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    // Only show for admins
    if (user?.role != UserRole.admin) return const SizedBox.shrink();

    return ActionBarButton(
      icon: Icons.settings_rounded,
      label: "Config",
      onTap: () => context.push('/settings/menu'),
    );
  }
}
