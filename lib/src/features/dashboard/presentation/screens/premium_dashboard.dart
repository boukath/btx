import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/reporting/providers/transaction_provider.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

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

class PremiumDashboard extends ConsumerStatefulWidget {
  final Function(int) onTabChange;

  const PremiumDashboard({
    super.key,
    required this.onTabChange,
  });

  @override
  ConsumerState<PremiumDashboard> createState() => _PremiumDashboardState();
}

class _PremiumDashboardState extends ConsumerState<PremiumDashboard> with SingleTickerProviderStateMixin {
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
    final l10n = AppLocalizations.of(context);
    // Read providers
    final tables = ref.watch(tableProvider);
    final activeOrders = ref.watch(orderProvider);
    final todayRevenue = ref.watch(transactionProvider.notifier).getTotalSalesToday();
    
    // Calculations
    final activeOrdersCount = activeOrders.values.where((o) => o.items.isNotEmpty).length;
    final totalTables = tables.length;
    final occupiedTables = tables.where((t) => t.status == TableStatus.occupied).length;
    final occupancyRate = totalTables > 0 ? (occupiedTables / totalTables * 100).toInt() : 0;
    final pendingPaymentsCount = tables.where((t) => t.status == TableStatus.paying).length;

    return LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 900;
          final padding = isMobile ? 16.0 : 32.0;

          return RefreshIndicator(
            onRefresh: () async {
              HapticFeedback.mediumImpact();
              // In a real app, you might trigger provider refreshes here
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
                  _buildSectionTitle(l10n.overview),
                  const SizedBox(height: 16),
                  _buildKpiGrid(isMobile, todayRevenue, activeOrdersCount, occupancyRate, pendingPaymentsCount, l10n),
                  const SizedBox(height: 32),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionTitle(l10n.quickActions),
                            const SizedBox(height: 16),
                            _buildActionsGrid(isMobile, l10n),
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
                              _buildSectionTitle(l10n.liveFloorStatus),
                              const SizedBox(height: 16),
                              _MiniFloorPlanPreview(onTap: () => widget.onTabChange(1)),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  _buildSectionTitle(l10n.activeOrdersFeed),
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

  Widget _buildKpiGrid(bool isMobile, double revenue, int activeOrders, int occupancy, int pendingPayments, AppLocalizations l10n) {
    return GridView.count(
      crossAxisCount: isMobile ? 2 : 4,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: isMobile ? 1.4 : 1.8,
      children: [
        _AnimatedEntrance(controller: _entranceController, index: 0, child: _KpiCard(title: l10n.todayRevenue, value: revenue, isCurrency: true, icon: Icons.payments_rounded, color: _Palette.success)),
        _AnimatedEntrance(controller: _entranceController, index: 1, child: _KpiCard(title: l10n.activeOrders, value: activeOrders.toDouble(), icon: Icons.receipt_long_rounded, color: _Palette.primary)),
        _AnimatedEntrance(controller: _entranceController, index: 2, child: _KpiCard(title: l10n.occupancyRate, value: occupancy.toDouble(), suffix: '%', icon: Icons.people_alt_rounded, color: _Palette.accent)),
        _AnimatedEntrance(controller: _entranceController, index: 3, child: _KpiCard(title: l10n.pendingPayments, value: pendingPayments.toDouble(), icon: Icons.pending_actions_rounded, color: _Palette.secondary)),
      ],
    );
  }

  Widget _buildActionsGrid(bool isMobile, AppLocalizations l10n) {
    return GridView.count(
      crossAxisCount: isMobile ? 2 : 3,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.2,
      children: [
        _AnimatedEntrance(controller: _entranceController, index: 2, child: _ActionCard(icon: Icons.add_circle_outline_rounded, label: l10n.newOrder, onTap: () => widget.onTabChange(1))),
        _AnimatedEntrance(controller: _entranceController, index: 3, child: _ActionCard(icon: Icons.table_restaurant_rounded, label: l10n.manageTables, onTap: () => context.push('/settings/floor-editor'))),
        _AnimatedEntrance(controller: _entranceController, index: 4, child: _ActionCard(icon: Icons.credit_card_rounded, label: l10n.takePayment, onTap: () => widget.onTabChange(3))),
        _AnimatedEntrance(controller: _entranceController, index: 5, child: _ActionCard(icon: Icons.calendar_month_rounded, label: l10n.reservations, onTap: () => context.push('/reservations'))),
        _AnimatedEntrance(controller: _entranceController, index: 6, child: _ActionCard(icon: Icons.print_rounded, label: l10n.printReports, onTap: () => _printDailyReport(context))),
        _AnimatedEntrance(controller: _entranceController, index: 7, child: _ActionCard(icon: Icons.settings_rounded, label: l10n.settings, onTap: () => widget.onTabChange(5))),
      ],
    );
  }

  void _printDailyReport(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Daily Report sent to printer...'),
        backgroundColor: _Palette.success,
        behavior: SnackBarBehavior.floating,
      ),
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
  final bool isCurrency;
  final IconData icon;
  final Color color;

  const _KpiCard({required this.title, required this.value, this.prefix = '', this.suffix = '', this.isCurrency = false, required this.icon, required this.color});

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
                  tween: Tween<double>(begin: 0.0, end: value),
                  duration: const Duration(seconds: 1, milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (context, val, _) {
                    if (isCurrency) {
                      return Text(CurrencyFormatter.format(val), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: _Palette.textPrimary, letterSpacing: -1));
                    }
                    final isInt = value % 1 == 0;
                    final displayVal = isInt ? val.toInt().toString() : val.toStringAsFixed(2);
                    return Text('${prefix}${displayVal}${suffix}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: _Palette.textPrimary, letterSpacing: -1));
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
  final VoidCallback onTap;

  const _ActionCard({required this.icon, required this.label, required this.onTap});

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
      onTap: widget.onTap,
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

class _LiveOrderFeed extends ConsumerWidget {
  const _LiveOrderFeed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeOrders = ref.watch(orderProvider);
    final tables = ref.watch(tableProvider);

    // Filter tables that have an active order
    final liveTables = tables.where((t) => activeOrders.containsKey(t.id) && activeOrders[t.id]!.items.isNotEmpty).toList();

    if (liveTables.isEmpty) {
      return Container(
        height: 110,
        width: double.infinity,
        decoration: BoxDecoration(
          color: _Palette.bgGrey,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _Palette.cardBorder, style: BorderStyle.none),
        ),
        child: Center(
          child: Text(AppLocalizations.of(context).noOrders, style: const TextStyle(color: _Palette.textSecondary, fontWeight: FontWeight.w500)),
        ),
      );
    }

    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: liveTables.length,
        clipBehavior: Clip.none,
        itemBuilder: (context, index) {
          final table = liveTables[index];
          final order = activeOrders[table.id]!;
          
          final color = _getStatusColor(table.status);
          final elapsed = table.seatedAt != null ? DateTime.now().difference(table.seatedAt!) : null;
          final timeStr = elapsed != null ? _formatDuration(elapsed) : '0m';

          return GestureDetector(
            onTap: () => context.push('/order/${table.id}'),
            child: Container(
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
                  Container(width: 6, decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)))),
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
                              Text(table.number, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: _Palette.textPrimary)),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                                child: Text(_getLocalizedStatus(table.status, AppLocalizations.of(context)), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(table.guestName ?? table.serverName ?? 'Guest', style: const TextStyle(fontSize: 13, color: _Palette.textSecondary, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 2),
                                  Row(children: [const Icon(Icons.timer_outlined, size: 12, color: _Palette.textSecondary), const SizedBox(width: 4), Text(timeStr, style: const TextStyle(fontSize: 12, color: _Palette.textSecondary))]),
                                ],
                              ),
                              Text(CurrencyFormatter.format(order.total), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: _Palette.primary)),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _getLocalizedStatus(TableStatus status, AppLocalizations l10n) {
    switch (status) {
      case TableStatus.occupied: return l10n.occupied.toUpperCase();
      case TableStatus.paying: return l10n.paying.toUpperCase();
      case TableStatus.reserved: return l10n.reserved.toUpperCase();
      case TableStatus.dirty: return l10n.dirty.toUpperCase();
      default: return l10n.available.toUpperCase();
    }
  }

  Color _getStatusColor(TableStatus status) {
    switch (status) {
      case TableStatus.occupied: return _Palette.primary;
      case TableStatus.paying: return _Palette.secondary;
      case TableStatus.reserved: return _Palette.accent;
      case TableStatus.dirty: return Colors.brown;
      default: return _Palette.success;
    }
  }

  String _formatDuration(Duration duration) {
    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    }
    return '${duration.inMinutes}m';
  }
}

class _MiniFloorPlanPreview extends ConsumerWidget {
  final VoidCallback onTap;
  const _MiniFloorPlanPreview({required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tables = ref.watch(tableProvider);
    
    // Bounds for scaling
    double minX = double.infinity, minY = double.infinity, maxX = -double.infinity, maxY = -double.infinity;
    if (tables.isEmpty) {
      maxX = 800; maxY = 600; minX = 0; minY = 0;
    } else {
      for (var t in tables) {
        if (t.x < minX) minX = t.x;
        if (t.y < minY) minY = t.y;
        if (t.x > maxX) maxX = t.x;
        if (t.y > maxY) maxY = t.y;
      }
      // Add padding
      minX -= 100; minY -= 100; maxX += 100; maxY += 100;
    }

    final occupiedCount = tables.where((t) => t.status == TableStatus.occupied).length;
    final availableCount = tables.where((t) => t.status == TableStatus.available).length;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 250,
        width: double.infinity,
        decoration: BoxDecoration(
          color: _Palette.primary,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: _Palette.primary.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // Background grid
              Positioned.fill(child: CustomPaint(painter: const _SubtleGridPainter())),
              
              // Tables
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final scaleX = constraints.maxWidth / (maxX - minX);
                    final scaleY = constraints.maxHeight / (maxY - minY);
                    final scale = scaleX < scaleY ? scaleX : scaleY;

                    return Stack(
                      children: tables.map((t) {
                        return Positioned(
                          left: (t.x - minX) * scale,
                          top: (t.y - minY) * scale,
                          child: _MiniTable(
                            color: _getStatusColor(t.status),
                            isLarge: t.seats > 4,
                            scale: scale,
                          ),
                        );
                      }).toList(),
                    );
                  }
                ),
              ),

              // Glass overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [Colors.white.withValues(alpha: 0.05), Colors.transparent], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  ),
                ),
              ),

              // Stats floating overlay
              Positioned(
                bottom: 12, left: 12, right: 12,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                      color: Colors.white.withValues(alpha: 0.15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _MiniStat(label: l10n.all, count: '${tables.length}'),
                          _MiniStat(label: l10n.occupied, count: 'DZDoccupiedCount', color: Colors.lightBlueAccent),
                          _MiniStat(label: l10n.available, count: 'DZDavailableCount', color: _Palette.success),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  String _getLocalizedStatus(TableStatus status, AppLocalizations l10n) {
    switch (status) {
      case TableStatus.occupied: return l10n.occupied.toUpperCase();
      case TableStatus.paying: return l10n.paying.toUpperCase();
      case TableStatus.reserved: return l10n.reserved.toUpperCase();
      case TableStatus.dirty: return l10n.dirty.toUpperCase();
      default: return l10n.available.toUpperCase();
    }
  }

  Color _getStatusColor(TableStatus status) {
    switch (status) {
      case TableStatus.occupied: return Colors.lightBlueAccent;
      case TableStatus.paying: return _Palette.secondary;
      case TableStatus.reserved: return _Palette.accent;
      case TableStatus.dirty: return Colors.brown;
      case TableStatus.available: return _Palette.success;
      default: return Colors.grey;
    }
  }
}

class _MiniTable extends StatelessWidget {
  final Color color;
  final bool isLarge;
  final double scale;
  const _MiniTable({required this.color, this.isLarge = false, required this.scale});

  @override
  Widget build(BuildContext context) {
    final size = (isLarge ? 50.0 : 35.0) * scale;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(size * 0.2),
        border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.0),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 4)],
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
        Text(count, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 16)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _SubtleGridPainter extends CustomPainter {
  const _SubtleGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1.0;
    for (double i = 0; i < size.width; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 40) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
