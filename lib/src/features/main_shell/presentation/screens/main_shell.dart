import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import 'package:boitex_pos/src/features/command_centre/presentation/screens/command_centre_screen.dart';
import 'package:boitex_pos/src/features/dashboard/presentation/screens/premium_dashboard.dart';
import 'package:boitex_pos/src/features/payment/presentation/screens/payments_overview_screen.dart';
import 'package:boitex_pos/src/features/kitchen/presentation/screens/kitchen_display.dart';
import 'package:boitex_pos/src/features/settings/presentation/screens/settings_screen.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:boitex_pos/src/features/notifications/presentation/widgets/notifications_panel.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/core/auth/auth_provider.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';
import 'package:boitex_pos/src/core/providers/sidebar_state_provider.dart';
import 'package:boitex_pos/src/features/main_shell/presentation/widgets/sidebar_collapse_button.dart';

// -----------------------------------------------------------------------------
// PREMIUM ODOO-INSPIRED PALETTE & DESIGN TOKENS
// -----------------------------------------------------------------------------
class _Palette {
  static const primary = Color(0xFF1E3A8A); // Deep Blue
  static const secondary = Color(0xFFDC2626); // Vibrant Red
  static const accent = Color(0xFFF59E0B); // Amber
  static const success = Color(0xFF059669); // Emerald
  static const bgWhite = Color(0xFFFFFFFF);
  static const bgOffWhite = Color(0xFFF9FAFB);
  static const bgGrey = Color(0xFFF3F4F6);
  static const textPrimary = Color(0xFF111827);
  static const textSecondary = Color(0xFF6B7280);
  static const cardBorder = Color(0xFFE5E7EB);
}

// -----------------------------------------------------------------------------
// MAIN SHELL WIDGET
// -----------------------------------------------------------------------------
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _currentIndex = 0;

  List<Widget> _getScreens(PosMode mode) {
    if (mode == PosMode.client) {
      return [
        const CommandCentreScreen(),
        const KitchenDisplay(),
        const SettingsScreen(),
      ];
    }
    // Main POS Mode - Replaced placeholder Dashboard with 4K Premium Dashboard View
    return [
      PremiumDashboard(onTabChange: _onTabSelected),
      const CommandCentreScreen(),
      const PaymentsOverviewScreen(),
      const KitchenDisplay(),
      const SettingsScreen(),
    ];
  }

  List<_NavItemData> _getNavItems(PosMode mode, AppLocalizations l10n) {
    if (mode == PosMode.client) {
      return [
        _NavItemData(Icons.table_bar_rounded, l10n.floorPlan),
        _NavItemData(Icons.soup_kitchen_rounded, l10n.kitchen),
        _NavItemData(Icons.settings_rounded, l10n.settings),
      ];
    }
    return [
      _NavItemData(Icons.dashboard_rounded, l10n.dashboard),
      _NavItemData(Icons.point_of_sale_rounded, 'Command Centre'),
      _NavItemData(Icons.payments_rounded, l10n.payments),
      _NavItemData(Icons.soup_kitchen_rounded, l10n.kitchen),
      _NavItemData(Icons.settings_rounded, l10n.settings),
    ];
  }

  void _onTabSelected(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.lightImpact();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final connection = ref.watch(connectionProvider);
    final mode = connection.mode ?? PosMode.main;
    final screens = _getScreens(mode);
    final navItems = _getNavItems(mode, l10n);

    if (_currentIndex >= screens.length) {
      _currentIndex = 0;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 900;

        return Scaffold(
          backgroundColor: _Palette.bgOffWhite,
          extendBody: true, // Crucial for floating bottom nav
          body: isMobile
              ? _buildMobileLayout(screens, navItems)
              : _buildTabletLayout(screens, navItems),
        );
      },
    );
  }

  Widget _buildMobileLayout(List<Widget> screens, List<_NavItemData> navItems) {
    return Column(
      children: [
        const _PremiumHeader(isMobile: true),
        Expanded(child: _buildCrossfadeStack(screens)),
        _MobileFloatingNavBar(
          items: navItems,
          currentIndex: _currentIndex,
          onTap: _onTabSelected,
        ),
      ],
    );
  }

  Widget _buildTabletLayout(List<Widget> screens, List<_NavItemData> navItems) {
    final sidebarMode = ref.watch(sidebarStateProvider);

    // Sidebar width per mode
    final double sidebarWidth;
    switch (sidebarMode) {
      case SidebarMode.expanded:
        sidebarWidth = 260;
      case SidebarMode.mini:
        sidebarWidth = 72;
      case SidebarMode.hidden:
        sidebarWidth = 0;
    }

    return Stack(
      children: [
        Row(
          children: [
            // ── Animated sidebar ──────────────────────────────────────────
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              width: sidebarWidth,
              child: sidebarMode == SidebarMode.hidden
                  ? const SizedBox.shrink()
                  : _TabletSidebar(
                      items: navItems,
                      currentIndex: _currentIndex,
                      onTap: _onTabSelected,
                      mode: sidebarMode,
                    ),
            ),
            // ── Main content area ─────────────────────────────────────────
            Expanded(
              child: Column(
                children: [
                  const _PremiumHeader(isMobile: false),
                  Expanded(child: _buildCrossfadeStack(screens)),
                ],
              ),
            ),
          ],
        ),

        // ── Floating restore button (visible only when sidebar is hidden) ─
        if (sidebarMode == SidebarMode.hidden)
          const Positioned(
            top: 16,
            left: 16,
            child: SidebarRestoreButton(),
          ),
      ],
    );
  }

  // Crossfade implementation that preserves the state of all inner screens
  Widget _buildCrossfadeStack(List<Widget> screens) {
    return RepaintBoundary(
      child: Stack(
        children: List.generate(screens.length, (index) {
          final isActive = index == _currentIndex;
          return AnimatedOpacity(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            opacity: isActive ? 1.0 : 0.0,
            child: IgnorePointer(
              ignoring: !isActive,
              child: screens[index],
            ),
          );
        }),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// PREMIUM HEADER
// -----------------------------------------------------------------------------
class _PremiumHeader extends StatelessWidget {
  final bool isMobile;
  const _PremiumHeader({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(isMobile ? 16 : 32, MediaQuery.of(context).padding.top + (isMobile ? 12 : 24), isMobile ? 16 : 32, isMobile ? 12 : 24),
      decoration: BoxDecoration(
        color: _Palette.bgWhite,
        border: const Border(bottom: BorderSide(color: _Palette.cardBorder, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Brand Logo
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [_Palette.primary, Color(0xFF3B82F6)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: _Palette.primary.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 2))],
                ),
                child: const Icon(Icons.restaurant_menu_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                'Boitex',
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: isMobile ? 22 : 26,
                  fontWeight: FontWeight.w800,
                  color: _Palette.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),

          // Right Actions
          Row(
            children: [
              if (!isMobile) const _TimeDisplay(),
              if (!isMobile) const SizedBox(width: 24),
              const _PulsingBellIcon(),
              const SizedBox(width: 16),
              const _AvatarMenu(),
            ],
          )
        ],
      ),
    );
  }

}

class _TimeDisplay extends StatelessWidget {
  const _TimeDisplay();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: Stream.periodic(const Duration(seconds: 1)),
      builder: (context, _) {
        final now = DateTime.now();
        return Text(
          DateFormat('EEEE, d MMMM yyyy  ·  HH:mm').format(now),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _Palette.textSecondary,
            letterSpacing: 0.2,
          ),
        );
      },
    );
  }
}

class _PulsingBellIcon extends ConsumerStatefulWidget {
  const _PulsingBellIcon();
  @override
  ConsumerState<_PulsingBellIcon> createState() => _PulsingBellIconState();
}

class _PulsingBellIconState extends ConsumerState<_PulsingBellIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const NotificationsPanel(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tables = ref.watch(tableProvider);
    final count = tables.where((t) => t.hasPendingCustomerOrder).length;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: _showNotifications,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(shape: BoxShape.circle, color: _Palette.bgGrey, border: Border.all(color: _Palette.cardBorder)),
            child: const Icon(Icons.notifications_none_rounded, color: _Palette.textPrimary, size: 22),
          ),
        ),
        if (count > 0)
          Positioned(
            top: -2,
            right: -2,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Transform.scale(
                  scale: 1.0 + (_controller.value * 0.15),
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: _Palette.secondary,
                      shape: BoxShape.circle,
                      border: Border.all(color: _Palette.bgWhite, width: 2),
                      boxShadow: [BoxShadow(color: _Palette.secondary.withValues(alpha: 0.5), blurRadius: 6)],
                    ),
                    child: Text('DZDcount', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
                  ),
                );
              },
            ),
          )
      ],
    );
  }
}

class _AvatarMenu extends ConsumerWidget {
  const _AvatarMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      offset: const Offset(0, 56),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (value) {
        if (value == 'profile') {
          context.push('/profile');
        } else if (value == 'logout') {
          ref.read(authProvider.notifier).logout();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'profile',
          child: Row(
            children: [
              const Icon(Icons.person_outline_rounded, size: 20, color: _Palette.textPrimary),
              const SizedBox(width: 12),
              Text(AppLocalizations.of(context).profile, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              const Icon(Icons.logout_rounded, size: 20, color: _Palette.secondary),
              const SizedBox(width: 12),
              Text(AppLocalizations.of(context).logout, style: const TextStyle(fontWeight: FontWeight.w600, color: _Palette.secondary)),
            ],
          ),
        ),
      ],
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _Palette.bgGrey,
          border: Border.all(color: _Palette.cardBorder, width: 2),
          image: const DecorationImage(
            image: NetworkImage('https://i.pravatar.cc/150?img=11'),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// NAVIGATION COMPONENTS
// -----------------------------------------------------------------------------

class _MobileFloatingNavBar extends StatelessWidget {
  final List<_NavItemData> items;
  final int currentIndex;
  final Function(int) onTap;

  const _MobileFloatingNavBar({required this.items, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(16),
        height: 72,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(36),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, 8))
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(36),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              color: _Palette.bgWhite.withValues(alpha: 0.85),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = constraints.maxWidth / items.length;
                  return Stack(
                    children: [
                      // Animated Indicator
                      AnimatedPositionedDirectional(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        start: currentIndex * itemWidth,
                        top: 8,
                        bottom: 8,
                        width: itemWidth,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: _Palette.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                      ),
                      // Icons
                      Row(
                        children: items.asMap().entries.map((entry) {
                          final isSelected = currentIndex == entry.key;
                          return SizedBox(
                            width: itemWidth,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => onTap(entry.key),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AnimatedScale(
                                    scale: isSelected ? 1.15 : 1.0,
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.elasticOut,
                                    child: Icon(
                                      entry.value.icon,
                                      color: isSelected ? _Palette.primary : _Palette.textSecondary,
                                      size: 26,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    entry.value.label,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                      color: isSelected ? _Palette.primary : _Palette.textSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabletSidebar extends StatelessWidget {
  final List<_NavItemData> items;
  final int currentIndex;
  final Function(int) onTap;
  final SidebarMode mode;

  const _TabletSidebar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    required this.mode,
  });

  bool get _isMini => mode == SidebarMode.mini;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      // Width is controlled by the parent AnimatedContainer
      decoration: BoxDecoration(
        color: _Palette.bgWhite,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 15, offset: const Offset(4, 0))
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 32),
          // ── Sidebar Logo Area ─────────────────────────────────────────
          if (_isMini)
            // Mini mode: icon only, centred
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: _Palette.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.grid_view_rounded, color: Colors.white, size: 20),
              ),
            )
          else
            // Expanded mode: icon + label
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: _Palette.primary, borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.grid_view_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      l10n.appName.toUpperCase(),
                      style: const TextStyle(
                        color: _Palette.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),

          // ── Navigation items ──────────────────────────────────────────
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final isSelected = currentIndex == index;
                final item = items[index];

                if (_isMini) {
                  // Mini mode: centred icon, no label
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Tooltip(
                      message: item.label,
                      preferBelow: false,
                      child: InkWell(
                        onTap: () => onTap(index),
                        customBorder: const CircleBorder(),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? _Palette.primary.withValues(alpha: 0.08)
                                : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item.icon,
                            color: isSelected ? _Palette.primary : _Palette.textSecondary,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  );
                }

                // Expanded mode: icon + label
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: InkWell(
                    onTap: () => onTap(index),
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        color: isSelected ? _Palette.primary.withValues(alpha: 0.08) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(item.icon, color: isSelected ? _Palette.primary : _Palette.textSecondary, size: 24),
                          const SizedBox(width: 16),
                          Flexible(
                            child: Text(
                              item.label,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? _Palette.primary : _Palette.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isSelected) ...[
                            const Spacer(),
                            Container(width: 4, height: 24, decoration: BoxDecoration(color: _Palette.primary, borderRadius: BorderRadius.circular(2)))
                          ]
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // ── Collapse button at the bottom of the sidebar ──────────────
          const Divider(height: 1, color: _Palette.cardBorder),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: SidebarCollapseButton(),
          ),
        ],
      ),
    );
  }
}

class _NavItemData {
  final IconData icon;
  final String label;
  _NavItemData(this.icon, this.label);
}

// -----------------------------------------------------------------------------
// PREMIUM DASHBOARD VIEW (THE 4K COMMAND CENTRE)
// -----------------------------------------------------------------------------
