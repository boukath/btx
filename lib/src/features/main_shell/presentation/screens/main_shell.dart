import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:boitex_pos/src/features/floor_plan/presentation/screens/floor_plan_screen.dart';
import 'package:boitex_pos/src/features/kitchen/presentation/screens/kitchen_display.dart';
import 'package:boitex_pos/src/features/settings/presentation/screens/settings_screen.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';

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
        const FloorPlanScreen(),
        const KitchenDisplay(),
        const SettingsScreen(),
      ];
    }
    // Main POS Mode - Replaced placeholder Dashboard with 4K Premium Dashboard View
    return [
      const _PremiumDashboard(),
      const FloorPlanScreen(),
      const Scaffold(backgroundColor: Colors.transparent, body: Center(child: Text('Orders', style: TextStyle(fontSize: 24, color: _Palette.textSecondary)))),
      const Scaffold(backgroundColor: Colors.transparent, body: Center(child: Text('Payments', style: TextStyle(fontSize: 24, color: _Palette.textSecondary)))),
      const KitchenDisplay(),
      const SettingsScreen(),
    ];
  }

  List<_NavItemData> _getNavItems(PosMode mode) {
    if (mode == PosMode.client) {
      return [
        _NavItemData(Icons.table_bar_rounded, 'Floor Plan'),
        _NavItemData(Icons.soup_kitchen_rounded, 'Kitchen'),
        _NavItemData(Icons.settings_rounded, 'Settings'),
      ];
    }
    return [
      _NavItemData(Icons.dashboard_rounded, 'Dashboard'),
      _NavItemData(Icons.table_bar_rounded, 'Floor Plan'),
      _NavItemData(Icons.receipt_long_rounded, 'Orders'),
      _NavItemData(Icons.payments_rounded, 'Payments'),
      _NavItemData(Icons.soup_kitchen_rounded, 'Kitchen'),
      _NavItemData(Icons.settings_rounded, 'Settings'),
    ];
  }

  void _onTabSelected(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.lightImpact();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final connection = ref.watch(connectionProvider);
    final mode = connection.mode ?? PosMode.main;
    final screens = _getScreens(mode);
    final navItems = _getNavItems(mode);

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
    return Row(
      children: [
        _TabletSidebar(
          items: navItems,
          currentIndex: _currentIndex,
          onTap: _onTabSelected,
        ),
        Expanded(
          child: Column(
            children: [
              const _PremiumHeader(isMobile: false),
              Expanded(child: _buildCrossfadeStack(screens)),
            ],
          ),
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
              _buildAvatar(),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _Palette.bgGrey,
        border: Border.all(color: _Palette.cardBorder, width: 2),
        image: const DecorationImage(
          image: NetworkImage('https://i.pravatar.cc/150?img=11'), // Placeholder avatar
          fit: BoxFit.cover,
        ),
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

class _PulsingBellIcon extends StatefulWidget {
  const _PulsingBellIcon();
  @override
  State<_PulsingBellIcon> createState() => _PulsingBellIconState();
}

class _PulsingBellIconState extends State<_PulsingBellIcon> with SingleTickerProviderStateMixin {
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

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(shape: BoxShape.circle, color: _Palette.bgGrey, border: Border.all(color: _Palette.cardBorder)),
          child: const Icon(Icons.notifications_none_rounded, color: _Palette.textPrimary, size: 22),
        ),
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
                  child: const Text('3', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
                ),
              );
            },
          ),
        )
      ],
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
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        left: currentIndex * itemWidth,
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

  const _TabletSidebar({required this.items, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: _Palette.bgWhite,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 15, offset: const Offset(4, 0))
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 32),
          // Sidebar Logo Area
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
                const Text('MAIN MENU', style: TextStyle(color: _Palette.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final isSelected = currentIndex == index;
                final item = items[index];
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
                          Text(
                            item.label,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? _Palette.primary : _Palette.textPrimary,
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
class _PremiumDashboard extends StatefulWidget {
  const _PremiumDashboard();

  @override
  State<_PremiumDashboard> createState() => _PremiumDashboardState();
}

class _PremiumDashboardState extends State<_PremiumDashboard> with SingleTickerProviderStateMixin {
  late AnimationController _entranceController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 900;
          final padding = isMobile ? 16.0 : 32.0;

          return RefreshIndicator(
            onRefresh: () async {
              HapticFeedback.mediumImpact();
              await Future.delayed(const Duration(seconds: 1));
              _entranceController.forward(from: 0.0);
            },
            color: _Palette.primary,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              padding: EdgeInsets.fromLTRB(padding, padding, padding, padding + 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Overview'),
                  const SizedBox(height: 16),
                  _buildKpiGrid(isMobile),
                  const SizedBox(height: 32),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionTitle('Quick Actions'),
                            const SizedBox(height: 16),
                            _buildActionsGrid(isMobile),
                          ],
                        ),
                      ),
                      if (!isMobile) const SizedBox(width: 32),
                      if (!isMobile)
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionTitle('Live Floor Status'),
                              const SizedBox(height: 16),
                              const _MiniFloorPlanPreview(),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  _buildSectionTitle('Active Orders'),
                  const SizedBox(height: 16),
                  const _LiveOrderFeed(),
                ],
              ),
            ),
          );
        }
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _Palette.textPrimary, letterSpacing: -0.5),
    );
  }

  Widget _buildKpiGrid(bool isMobile) {
    return LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount = isMobile ? 2 : 4;
          return GridView.count(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: isMobile ? 1.4 : 1.8,
            children: [
              _AnimatedEntrance(controller: _entranceController, index: 0, child: const _KpiCard(title: "Today's Revenue", value: 4250.00, prefix: '\$', icon: Icons.payments_rounded, color: _Palette.success)),
              _AnimatedEntrance(controller: _entranceController, index: 1, child: const _KpiCard(title: "Active Orders", value: 12, icon: Icons.receipt_long_rounded, color: _Palette.primary)),
              _AnimatedEntrance(controller: _entranceController, index: 2, child: const _KpiCard(title: "Occupancy Rate", value: 85, suffix: '%', icon: Icons.people_alt_rounded, color: _Palette.accent)),
              _AnimatedEntrance(controller: _entranceController, index: 3, child: const _KpiCard(title: "Pending Payments", value: 3, icon: Icons.pending_actions_rounded, color: _Palette.secondary)),
            ],
          );
        }
    );
  }

  Widget _buildActionsGrid(bool isMobile) {
    return GridView.count(
      crossAxisCount: isMobile ? 2 : 3,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.2,
      children: [
        _AnimatedEntrance(controller: _entranceController, index: 2, child: const _ActionCard(icon: Icons.add_circle_outline_rounded, label: 'New Order')),
        _AnimatedEntrance(controller: _entranceController, index: 3, child: const _ActionCard(icon: Icons.table_restaurant_rounded, label: 'Manage Tables')),
        _AnimatedEntrance(controller: _entranceController, index: 4, child: const _ActionCard(icon: Icons.credit_card_rounded, label: 'Take Payment')),
        _AnimatedEntrance(controller: _entranceController, index: 5, child: const _ActionCard(icon: Icons.calendar_month_rounded, label: 'Reservations')),
        _AnimatedEntrance(controller: _entranceController, index: 6, child: const _ActionCard(icon: Icons.print_rounded, label: 'Print Reports')),
        _AnimatedEntrance(controller: _entranceController, index: 7, child: const _ActionCard(icon: Icons.settings_rounded, label: 'Settings')),
      ],
    );
  }
}

// Custom staggered animation wrapper
class _AnimatedEntrance extends StatelessWidget {
  final AnimationController controller;
  final int index;
  final Widget child;

  const _AnimatedEntrance({required this.controller, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    final start = (index * 0.1).clamp(0.0, 1.0);
    final end = (start + 0.4).clamp(0.0, 1.0);
    final animation = CurvedAnimation(parent: controller, curve: Interval(start, end, curve: Curves.easeOutBack));

    return FadeTransition(
      opacity: CurvedAnimation(parent: controller, curve: Interval(start, end, curve: Curves.easeIn)),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(animation),
        child: child,
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final double value;
  final String prefix;
  final String suffix;
  final IconData icon;
  final Color color;

  const _KpiCard({required this.title, required this.value, this.prefix = '', this.suffix = '', required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _Palette.bgWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _Palette.cardBorder),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Stack(
        children: [
          Positioned(top: 0, left: 0, bottom: 0, child: Container(width: 4, decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20))))),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _Palette.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                    Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 18)),
                  ],
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: value),
                  duration: const Duration(seconds: 2),
                  curve: Curves.easeOutCubic,
                  builder: (context, val, _) {
                    final displayVal = value % 1 == 0 ? val.toInt().toString() : val.toStringAsFixed(2);
                    return Text('$prefix$displayVal$suffix', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: _Palette.textPrimary, letterSpacing: -1));
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatefulWidget {
  final IconData icon;
  final String label;

  const _ActionCard({required this.icon, required this.label});

  @override
  State<_ActionCard> createState() => _ActionCardState();
}

class _ActionCardState extends State<_ActionCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() { _isPressed = true; HapticFeedback.lightImpact(); }),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [_Palette.primary, Color(0xFF3B82F6)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: _Palette.primary.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8))],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle), child: Icon(widget.icon, color: Colors.white, size: 28)),
              const SizedBox(height: 12),
              Text(widget.label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveOrderFeed extends StatelessWidget {
  const _LiveOrderFeed();

  @override
  Widget build(BuildContext context) {
    // Mock Data for UI presentation
    final mockOrders = [
      {'table': 'T12', 'guest': 'Sarah J.', 'time': '12m', 'total': '\$85.50', 'status': 'Ordering', 'color': _Palette.accent},
      {'table': 'T04', 'guest': 'Mike R.', 'time': '45m', 'total': '\$120.00', 'status': 'Dining', 'color': _Palette.primary},
      {'table': 'T09', 'guest': 'Emma W.', 'time': '5m', 'total': '\$0.00', 'status': 'Seated', 'color': _Palette.success},
      {'table': 'T22', 'guest': 'Walk-in', 'time': '1h 10m', 'total': '\$240.25', 'status': 'Paying', 'color': _Palette.secondary},
    ];

    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: mockOrders.length,
        clipBehavior: Clip.none,
        itemBuilder: (context, index) {
          final order = mockOrders[index];
          return Container(
            width: 280,
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: _Palette.bgWhite,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _Palette.cardBorder),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 4))],
            ),
            child: Row(
              children: [
                Container(width: 6, decoration: BoxDecoration(color: order['color'] as Color, borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)))),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(order['table'] as String, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: _Palette.textPrimary)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: (order['color'] as Color).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                              child: Text(order['status'] as String, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: order['color'] as Color)),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(order['guest'] as String, style: const TextStyle(fontSize: 13, color: _Palette.textSecondary, fontWeight: FontWeight.w500)),
                                const SizedBox(height: 2),
                                Row(children: [const Icon(Icons.timer_outlined, size: 12, color: _Palette.textSecondary), const SizedBox(width: 4), Text(order['time'] as String, style: const TextStyle(fontSize: 12, color: _Palette.textSecondary))]),
                              ],
                            ),
                            Text(order['total'] as String, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: _Palette.primary)),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MiniFloorPlanPreview extends StatelessWidget {
  const _MiniFloorPlanPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        color: _Palette.primary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: _Palette.primary.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Stack(
        children: [
          // Background grid
          Positioned.fill(child: CustomPaint(painter: const _SubtleGridPainter())),
          // Glass overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(colors: [Colors.white.withValues(alpha: 0.1), Colors.transparent], begin: Alignment.topLeft, end: Alignment.bottomRight),
              ),
            ),
          ),
          // Mock Tables
          const Positioned(left: 40, top: 40, child: _MiniTable(color: _Palette.success)),
          const Positioned(left: 120, top: 40, child: _MiniTable(color: _Palette.secondary)),
          const Positioned(left: 40, top: 120, child: _MiniTable(color: Colors.lightBlueAccent)),
          const Positioned(left: 120, top: 120, child: _MiniTable(color: _Palette.accent)),
          const Positioned(left: 200, top: 80, child: _MiniTable(color: _Palette.success, isLarge: true)),

          // Stats floating overlay
          Positioned(
            bottom: 16, left: 16, right: 16,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  color: Colors.white.withValues(alpha: 0.2),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _MiniStat(label: 'Total', count: '24'),
                      _MiniStat(label: 'Active', count: '8', color: Colors.lightBlueAccent),
                      _MiniStat(label: 'Open', count: '16', color: _Palette.success),
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}

class _MiniTable extends StatelessWidget {
  final Color color;
  final bool isLarge;
  const _MiniTable({required this.color, this.isLarge = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isLarge ? 60 : 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.5),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 8)],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String count;
  final Color color;
  const _MiniStat({required this.label, required this.count, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(count, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 18)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _SubtleGridPainter extends CustomPainter {
  const _SubtleGridPainter(); // Fixed: Added constant constructor to properly instantiate

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1.5;
    for (double i = 0; i < size.width; i += 80) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 80) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}