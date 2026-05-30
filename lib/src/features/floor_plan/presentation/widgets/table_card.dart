import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/presentation/widgets/qr_code_dialog.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class TableCard extends ConsumerStatefulWidget {
  final TableModel table;
  final VoidCallback onTap;
  final VoidCallback onDoubleTap;
  final VoidCallback onLongPress;
  final Function(Offset delta) onPanUpdate;
  final VoidCallback onPanEnd;
  final bool compact;

  const TableCard({
    super.key,
    required this.table,
    required this.onTap,
    required this.onDoubleTap,
    required this.onLongPress,
    required this.onPanUpdate,
    required this.onPanEnd,
    this.compact = false,
  });

  @override
  ConsumerState<TableCard> createState() => _TableCardState();
}

class _TableCardState extends ConsumerState<TableCard> {
  bool _isDragging = false;

  Color _getStatusColor() {
    switch (widget.table.status) {
      case TableStatus.available:
        return const Color(0xFF10B981); // Green
      case TableStatus.occupied:
        return const Color(0xFF1E40AF); // Blue
      case TableStatus.dirty:
        return const Color(0xFFF59E0B); // Amber
      case TableStatus.reserved:
        return const Color(0xFF8B5CF6); // Purple
      case TableStatus.paying:
        return const Color(0xFFDC2626); // Red
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();
    final conn = ref.watch(connectionProvider);
    final isMain = conn.mode == PosMode.main;

    final order = ref.watch(orderProvider)[widget.table.id];
    final itemCount = order?.items.fold<int>(0, (sum, item) => sum + item.quantity) ?? 0;

    return GestureDetector(
      onTapDown: (_) => HapticFeedback.selectionClick(),
      onTap: widget.onTap,
      onDoubleTap: widget.onDoubleTap,
      onLongPress: () {
        HapticFeedback.mediumImpact();
        widget.onLongPress();
      },
      onPanStart: (_) {
        if (!isMain || widget.compact) return;
        setState(() => _isDragging = true);
        HapticFeedback.lightImpact();
      },
      onPanUpdate: (details) {
        if (!isMain || widget.compact) return;
        widget.onPanUpdate(details.delta);
      },
      onPanEnd: (_) {
        if (!isMain || widget.compact) return;
        setState(() => _isDragging = false);
        widget.onPanEnd();
      },
      child: AnimatedScale(
        scale: _isDragging ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: Container(
          width: widget.compact ? double.infinity : 160,
          height: widget.compact ? 120 : 120,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            boxShadow: _isDragging 
              ? [
                  BoxShadow(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.2),
                    blurRadius: 20,
                    spreadRadius: 4,
                  )
                ]
              : AppTheme.luxuryShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                // Status Accent Bar
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 6,
                    color: statusColor,
                  ),
                ),
                
                // Content
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              "T-${widget.table.number}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          _buildSeatBadge(),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (widget.table.guestName != null)
                        Text(
                          widget.table.guestName!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            color: AppTheme.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (widget.table.status == TableStatus.occupied || widget.table.status == TableStatus.paying)
                            _ElapsedTimeWidget(seatedAt: widget.table.seatedAt, color: statusColor),
                          const Spacer(),
                          if (itemCount > 0) _buildItemCountBadge(itemCount),
                          if (widget.table.hasPendingCustomerOrder)
                             const Padding(
                               padding: EdgeInsets.only(left: 4.0),
                               child: Icon(Icons.notifications_active_rounded, color: Color(0xFFD97706), size: 18),
                             ),
                        ],
                      ),
                    ],
                  ),
                ),

                // QR Code Button (Top Right)
                if (isMain && !widget.compact)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => _showQrDialog(context, conn),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Icon(Icons.qr_code_rounded, 
                            color: const Color(0xFF94A3B8).withValues(alpha: 0.6), 
                            size: 18
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSeatBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppTheme.neutral100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.person_outline_rounded, size: 12, color: AppTheme.textSecondary),
          const SizedBox(width: 2),
          Text(
            "${widget.table.seats}",
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCountBadge(int count) {
    return Container(
      width: 18,
      height: 18,
      decoration: const BoxDecoration(
        color: AppTheme.primaryBlue,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          "DZDcount",
          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _showQrDialog(BuildContext context, PosConnectionState conn) {
    showDialog(
      context: context,
      builder: (context) => QrCodeDialog(
        tableId: widget.table.id,
        serverIp: conn.deviceIp ?? '0.0.0.0',
        port: conn.customerWebPort,
      ),
    );
  }
}

class _ElapsedTimeWidget extends StatelessWidget {
  final DateTime? seatedAt;
  final Color color;

  const _ElapsedTimeWidget({this.seatedAt, required this.color});

  @override
  Widget build(BuildContext context) {
    if (seatedAt == null) return const SizedBox.shrink();

    return StreamBuilder(
      stream: Stream.periodic(const Duration(seconds: 10)),
      builder: (context, snapshot) {
        final diff = DateTime.now().difference(seatedAt!);
        final icon = Icons.access_time_rounded;
        final minutes = diff.inMinutes;
        
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              AppLocalizations.of(context).minutesShort(minutes.toString()),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        );
      },
    );
  }
}
