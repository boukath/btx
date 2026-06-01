import 'package:flutter_riverpod/flutter_riverpod.dart';

// ─── Sidebar display modes ──────────────────────────────────────────────────
/// Controls how the main navigation sidebar is rendered.
///
/// [expanded] – Icons + labels visible (default, 260dp).
/// [mini]     – Icons only, no labels (72dp).
/// [hidden]   – Sidebar fully removed (0dp); a floating toggle appears instead.
enum SidebarMode { expanded, mini, hidden }

/// Global provider for the current sidebar display mode.
///
/// Used by [MainShell] to animate sidebar width and by the
/// [SidebarCollapseButton] to cycle through modes.
/// Ephemeral – does not persist across app restarts.
final sidebarStateProvider = StateProvider<SidebarMode>(
  (ref) => SidebarMode.expanded,
);
