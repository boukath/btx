import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:boitex_pos/src/features/floor_plan/presentation/screens/waiter_floor_plan_screen.dart';
import 'package:boitex_pos/src/features/order/presentation/screens/waiter_my_orders_screen.dart';
import 'package:boitex_pos/src/features/kitchen/presentation/screens/waiter_kitchen_screen.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class WaiterShell extends ConsumerStatefulWidget {
  const WaiterShell({super.key});

  @override
  ConsumerState<WaiterShell> createState() => _WaiterShellState();
}

class _WaiterShellState extends ConsumerState<WaiterShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const WaiterFloorPlanScreen(),
    const WaiterMyOrdersScreen(),
    const WaiterKitchenScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final navItems = [
      _NavItemData(Icons.table_bar_rounded, l10n.floorPlan),
      _NavItemData(Icons.list_alt_rounded, l10n.myOrders),
      _NavItemData(Icons.soup_kitchen_rounded, l10n.kitchen),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isPhone = constraints.maxWidth < 600;

        return Scaffold(
          backgroundColor: AppTheme.backgroundLight,
          extendBody: true,
          appBar: _CustomOdooAppBar(
            title: navItems[_currentIndex].label.toUpperCase(),
            isPhone: isPhone,
          ),
          body: IndexedStack(
            index: _currentIndex,
            children: _screens,
          ),
          bottomNavigationBar: _OdooFloatingNavBar(
            items: navItems,
            currentIndex: _currentIndex,
            isPhone: isPhone,
            onTap: (index) {
              HapticFeedback.lightImpact();
              setState(() => _currentIndex = index);
            },
          ),
        );
      }
    );
  }
}

class _CustomOdooAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool isPhone;

  const _CustomOdooAppBar({
    required this.title,
    required this.isPhone,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppTheme.neutral200, width: 1),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isPhone ? 16 : 24, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: isPhone ? 18 : 22,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                if (!isPhone) _buildTimeCapsule(),
              ],
            ),
          ),
          Container(
            height: 2,
            width: double.infinity,
            color: AppTheme.secondaryRed,
          ),
        ],
      ),
    );
  }

  Widget _buildTimeCapsule() {
    return StreamBuilder(
      stream: Stream.periodic(const Duration(seconds: 1)),
      builder: (context, snapshot) {
        final now = DateTime.now();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.neutral100,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.access_time_rounded, size: 16, color: AppTheme.textSecondary),
              const SizedBox(width: 8),
              Text(
                DateFormat('EEE, MMM d • HH:mm').format(now),
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(isPhone ? 64 : 76);
}

class _OdooFloatingNavBar extends StatelessWidget {
  final List<_NavItemData> items;
  final int currentIndex;
  final bool isPhone;
  final Function(int) onTap;

  const _OdooFloatingNavBar({
    required this.items,
    required this.currentIndex,
    required this.isPhone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: isPhone ? 0 : 24, 
        vertical: isPhone ? 0 : 16
      ),
      height: isPhone ? 72 : 80,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: isPhone ? null : BorderRadius.circular(40),
        boxShadow: isPhone ? null : AppTheme.floatingShadow,
        border: isPhone ? const Border(top: BorderSide(color: AppTheme.neutral200)) : null,
      ),
      child: ClipRRect(
        borderRadius: isPhone ? BorderRadius.zero : BorderRadius.circular(40),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isSelected = currentIndex == index;

            return Expanded(
              child: GestureDetector(
                onTap: () => onTap(index),
                behavior: HitTestBehavior.opaque,
                child: _NavBarItem(
                  icon: item.icon,
                  label: item.label,
                  isSelected: isSelected,
                  isPhone: isPhone,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final bool isPhone;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.isPhone,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: isPhone ? 16 : 20, 
            vertical: isSelected ? 8 : 4
          ),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryBlue.withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: AnimatedScale(
            scale: isSelected ? 1.1 : 1.0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.elasticOut,
            child: Icon(
              icon,
              color: isSelected ? AppTheme.primaryBlue : const Color(0xFF94A3B8),
              size: 24,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? AppTheme.primaryBlue : const Color(0xFF94A3B8),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _NavItemData {
  final IconData icon;
  final String label;
  _NavItemData(this.icon, this.label);
}
