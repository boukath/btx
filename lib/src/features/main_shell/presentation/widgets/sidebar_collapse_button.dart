import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/core/providers/sidebar_state_provider.dart';

// ─── Design tokens ──────────────────────────────────────────────────────────
const _kButtonColor = Color(0xFF1565C0);

/// A button that cycles the sidebar through three display modes:
/// `expanded → mini → hidden → expanded`.
///
/// In **expanded** and **mini** states the button is rendered as a compact
/// `IconButton` meant to sit inside the sidebar itself (typically at the
/// bottom).
///
/// In **hidden** state the [MainShell] renders a separate floating restore
/// button via [SidebarRestoreButton].
class SidebarCollapseButton extends ConsumerWidget {
  const SidebarCollapseButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(sidebarStateProvider);

    return IconButton(
      tooltip: _tooltipFor(mode),
      icon: Icon(
        mode == SidebarMode.expanded ? Icons.menu_open : Icons.menu,
        color: const Color(0xFF616161),
        size: 22,
      ),
      onPressed: () {
        HapticFeedback.lightImpact();
        ref.read(sidebarStateProvider.notifier).state = _nextMode(mode);
      },
    );
  }

  /// Cycle: expanded → mini → hidden → expanded
  static SidebarMode _nextMode(SidebarMode current) {
    switch (current) {
      case SidebarMode.expanded:
        return SidebarMode.mini;
      case SidebarMode.mini:
        return SidebarMode.hidden;
      case SidebarMode.hidden:
        return SidebarMode.expanded;
    }
  }

  static String _tooltipFor(SidebarMode mode) {
    switch (mode) {
      case SidebarMode.expanded:
        return 'Réduire le menu';
      case SidebarMode.mini:
        return 'Masquer le menu';
      case SidebarMode.hidden:
        return 'Afficher le menu';
    }
  }
}

/// A floating circular button (48×48dp) shown when the sidebar is completely
/// hidden.  Tapping it restores the sidebar to [SidebarMode.expanded].
///
/// Positioned by the parent at 16dp from the left and top edges.
class SidebarRestoreButton extends ConsumerWidget {
  const SidebarRestoreButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: 48,
      height: 48,
      child: FloatingActionButton(
        heroTag: 'sidebar_restore',
        backgroundColor: _kButtonColor.withValues(alpha: 0.85),
        elevation: 6,
        onPressed: () {
          HapticFeedback.lightImpact();
          ref.read(sidebarStateProvider.notifier).state = SidebarMode.expanded;
        },
        child: const Icon(Icons.menu, color: Colors.white, size: 24),
      ),
    );
  }
}
