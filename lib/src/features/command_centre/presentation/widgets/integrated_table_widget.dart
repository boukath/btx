import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/command_centre/providers/command_centre_providers.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';

class IntegratedTableWidget extends ConsumerStatefulWidget {
  final TableModel table;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final Function(Offset delta) onPanUpdate;
  final VoidCallback onPanEnd;
  final Function(Offset delta)? onResizeUpdate;
  final VoidCallback? onResizeEnd;

  const IntegratedTableWidget({
    super.key,
    required this.table,
    required this.onTap,
    required this.onLongPress,
    required this.onPanUpdate,
    required this.onPanEnd,
    this.onResizeUpdate,
    this.onResizeEnd,
  });

  @override
  ConsumerState<IntegratedTableWidget> createState() => _IntegratedTableWidgetState();
}

class _IntegratedTableWidgetState extends ConsumerState<IntegratedTableWidget> with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _badgeController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat(reverse: true);
    _badgeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    _badgeController.dispose();
    super.dispose();
  }

  Color _getStatusColor() {
    switch (widget.table.status) {
      case TableStatus.available:
        return const Color(0xFF4CAF50);
      case TableStatus.occupied:
        return const Color(0xFFE53935);
      case TableStatus.dirty:
        return const Color(0xFF8D6E63);
      case TableStatus.reserved:
        return const Color(0xFF1E88E5);
      case TableStatus.paying:
        return const Color(0xFFFFB300);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditorMode = ref.watch(editorModeProvider);
    final isSelected = ref.watch(currentTableIdProvider) == widget.table.id;
    final order = ref.watch(orderProvider)[widget.table.id];
    final hasReadyItems = order?.items.any((item) => item.status == OrderItemStatus.ready) ?? false;

    return Positioned(
      left: widget.table.x,
      top: widget.table.y,
      child: GestureDetector(
        onTapDown: (_) {
          if (!isEditorMode) HapticFeedback.selectionClick();
        },
        onTap: widget.onTap,
        onLongPress: () {
          if (!isEditorMode) {
            HapticFeedback.mediumImpact();
            widget.onLongPress();
          }
        },
        onPanUpdate: (details) {
          if (isEditorMode) widget.onPanUpdate(details.delta);
        },
        onPanEnd: (_) {
          if (isEditorMode) widget.onPanEnd();
        },
        child: AnimatedBuilder(
          animation: Listenable.merge([_glowController, _badgeController]),
          builder: (context, child) {
            final glowOpacity = hasReadyItems ? 0.3 + (_glowController.value * 0.5) : 0.0;
            
            return Container(
              width: widget.table.width,
              height: widget.table.height,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFF8FAFC) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: isEditorMode
                    ? Border.all(color: Colors.grey, width: 2, style: BorderStyle.solid) // Flutter doesn't support dashed border out of the box, solid for now
                    : Border.all(color: isSelected ? const Color(0xFF3B82F6) : const Color(0xFFE2E8F0), width: isSelected ? 2 : 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                  if (hasReadyItems)
                    BoxShadow(
                      color: const Color(0xFFFFB300).withValues(alpha: glowOpacity),
                      blurRadius: 15,
                      spreadRadius: 5,
                    )
                ],
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Status Dot
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            _getStatusColor().withValues(alpha: 0.5),
                            _getStatusColor(),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _getStatusColor().withValues(alpha: 0.4),
                            blurRadius: 4,
                          )
                        ],
                      ),
                    ),
                  ),

                  // Table Number
                  Center(
                    child: Text(
                      widget.table.number,
                      style: const TextStyle(
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ),

                  // Pulsing Red Badge
                  if (widget.table.hasPendingCustomerOrder)
                    Positioned(
                      top: -6,
                      right: -6,
                      child: Transform.scale(
                        scale: 1.0 + (_badgeController.value * 0.2),
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: const BoxDecoration(
                            color: Color(0xFFEF4444),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),

                  // Editor Drag Handle
                  if (isEditorMode)
                    const Center(
                      child: Icon(Icons.open_with, color: Colors.grey, size: 24),
                    ),

                  // Editor Resize Handle
                  if (isEditorMode)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: GestureDetector(
                        onPanUpdate: (details) {
                           if (widget.onResizeUpdate != null) widget.onResizeUpdate!(details.delta);
                        },
                        onPanEnd: (_) {
                           if (widget.onResizeEnd != null) widget.onResizeEnd!();
                        },
                        child: Container(
                          width: 24,
                          height: 24,
                          color: Colors.transparent,
                          child: const Center(
                            child: Icon(Icons.aspect_ratio_rounded, size: 16, color: Colors.blue),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
