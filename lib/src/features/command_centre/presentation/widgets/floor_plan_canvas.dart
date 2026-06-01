import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/presentation/widgets/qr_code_dialog.dart';
import 'package:boitex_pos/src/features/command_centre/providers/command_centre_providers.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/integrated_table_widget.dart';
import 'package:boitex_pos/src/features/floor_plan/presentation/screens/floor_plan_editor_screen.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class FloorPlanCanvas extends ConsumerStatefulWidget {
  final bool isSelectionMode;
  final Function(int)? onTableSelected;

  const FloorPlanCanvas({
    super.key, 
    this.isSelectionMode = false,
    this.onTableSelected,
  });

  @override
  ConsumerState<FloorPlanCanvas> createState() => _FloorPlanCanvasState();
}

class _FloorPlanCanvasState extends ConsumerState<FloorPlanCanvas> {
  final TransformationController _transformationController = TransformationController();
  
  int? _draggingTableId;
  double _dragX = 0;
  double _dragY = 0;
  
  int? _resizingTableId;
  double _resizeW = 0;
  double _resizeH = 0;
  
  bool _isInteractingWithTable = false;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _transformationController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    final tables = ref.watch(tableProvider);
    final isEditorMode = ref.watch(editorModeProvider);
    final bgBytes = ref.watch(floorPlanBackgroundProvider);
    final isMain = ref.watch(connectionProvider).mode == PosMode.main;

    return Stack(
      children: [
        InteractiveViewer(
          transformationController: _transformationController,
          constrained: false,
          boundaryMargin: const EdgeInsets.all(1000),
          minScale: 0.5,
          maxScale: 3.0,
          panEnabled: !_isInteractingWithTable,
          scaleEnabled: !_isInteractingWithTable,
          child: Container(
            width: 2500,
            height: 1800,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              image: bgBytes != null
                  ? DecorationImage(image: MemoryImage(bgBytes), fit: BoxFit.cover)
                  : null,
            ),
            child: Stack(
              children: [
                if (bgBytes == null) CustomPaint(
                  size: const Size(2500, 1800),
                  painter: _OdooGridPainter(),
                ),
                ...tables.map((table) {
                  final isDraggingThis = _draggingTableId == table.id;
                  final isResizingThis = _resizingTableId == table.id;
                  
                  final t = table.copyWith(
                    x: isDraggingThis ? _dragX : table.x,
                    y: isDraggingThis ? _dragY : table.y,
                    width: isResizingThis ? _resizeW : table.width,
                    height: isResizingThis ? _resizeH : table.height,
                  );

                  return IntegratedTableWidget(
                    table: t,
                    onTap: () {
                      if (widget.isSelectionMode) {
                        if (widget.onTableSelected != null) {
                          widget.onTableSelected!(table.id);
                        } else {
                          context.pop(table.id);
                        }
                      } else if (!isEditorMode) {
                        ref.read(currentTableIdProvider.notifier).state = table.id;
                      }
                    },
                    onLongPress: () {
                      if (!isEditorMode) {
                        _showTableMenu(context, table);
                      }
                    },
                    onPanUpdate: (delta) {
                      if (!isEditorMode || !isMain) return;
                      setState(() {
                        _isInteractingWithTable = true;
                        if (_draggingTableId != table.id) {
                          _draggingTableId = table.id;
                          _dragX = table.x;
                          _dragY = table.y;
                        }
                        _dragX += delta.dx;
                        _dragY += delta.dy;
                      });
                    },
                    onPanEnd: () {
                      if (!isEditorMode || !isMain) return;
                      if (_draggingTableId != null) {
                        ref.read(tableProvider.notifier).updateTablePosition(table.id, _dragX, _dragY);
                        setState(() {
                          _draggingTableId = null;
                          _isInteractingWithTable = false;
                        });
                      }
                    },
                    onResizeUpdate: (delta) {
                      if (!isEditorMode || !isMain) return;
                      setState(() {
                        _isInteractingWithTable = true;
                        if (_resizingTableId != table.id) {
                          _resizingTableId = table.id;
                          _resizeW = table.width;
                          _resizeH = table.height;
                        }
                        _resizeW = (_resizeW + delta.dx).clamp(60.0, 500.0);
                        _resizeH = (_resizeH + delta.dy).clamp(40.0, 500.0);
                      });
                    },
                    onResizeEnd: () {
                      if (!isEditorMode || !isMain) return;
                      if (_resizingTableId != null) {
                        ref.read(tableProvider.notifier).updateTableSize(table.id, _resizeW, _resizeH);
                        setState(() {
                          _resizingTableId = null;
                          _isInteractingWithTable = false;
                        });
                      }
                    },
                  );
                }),
              ],
            ),
          ),
        ),
        
        // Background Upload Button (Editor Mode)
        if (isEditorMode)
          Positioned(
            top: 24,
            left: 24,
            child: FloatingActionButton.extended(
              heroTag: 'upload_bg',
              onPressed: () {
                // Background upload logic
              },
              icon: const Icon(Icons.image),
              label: const Text('Background'),
              backgroundColor: Colors.white,
              foregroundColor: Colors.blue,
            ),
          ),

        // Zoom Reset FAB
        Positioned(
          right: 24,
          bottom: 24,
          child: FloatingActionButton(
            heroTag: 'reset_zoom',
            onPressed: _resetZoom,
            backgroundColor: Colors.white,
            foregroundColor: AppTheme.primaryBlue,
            elevation: 4,
            child: const Icon(Icons.center_focus_strong_rounded),
          ),
        ),
      ],
    );
  }

  void _showTableMenu(BuildContext context, TableModel table) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => _TableActionSheet(table: table),
    );

    if (result != null && mounted) {
      _handleMenuAction(result, table);
    }
  }

  void _handleMenuAction(String action, TableModel table) {
    final l10n = AppLocalizations.of(context);
    switch (action) {
      case 'qr':
        final conn = ref.read(connectionProvider);
        showDialog(
          context: context,
          builder: (context) => QrCodeDialog(
            tableId: table.id,
            serverIp: conn.deviceIp ?? '0.0.0.0',
            port: conn.customerWebPort,
          ),
        );
        break;
      case 'occupied':
        SyncService.updateTableStatus(ref, table.id, TableStatus.occupied);
        break;
      case 'dirty':
        SyncService.updateTableStatus(ref, table.id, TableStatus.dirty);
        break;
      case 'available':
        SyncService.updateTableStatus(ref, table.id, TableStatus.available);
        break;
      case 'transfer':
        _showTransferDialog(table, l10n);
        break;
      case 'delete':
        _showDeleteConfirmation(table, l10n);
        break;
    }
  }

  void _showTransferDialog(TableModel table, AppLocalizations l10n) {
    final allTables = ref.read(tableProvider);
    final availableTables = allTables.where((t) => t.id != table.id && t.status == TableStatus.available).toList();

    if (availableTables.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.connectionFailed)));
      return;
    }

    int? targetId;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.transferTable),
        content: DropdownButtonFormField<int>(
          items: availableTables.map((t) => DropdownMenuItem(value: t.id, child: Text(t.number))).toList(),
          onChanged: (v) => targetId = v,
          decoration: InputDecoration(labelText: l10n.table),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () {
              if (targetId != null) {
                ref.read(tableProvider.notifier).transferOrder(table.id, targetId!);
              }
              Navigator.pop(context);
            },
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(TableModel table, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteTable),
        content: Text('Are you sure you want to delete table ${table.number}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.secondaryRed),
            onPressed: () {
              ref.read(tableProvider.notifier).deleteTable(table.id);
              Navigator.pop(context);
            },
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }
}

class _TableActionSheet extends StatelessWidget {
  final TableModel table;
  const _TableActionSheet({required this.table});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.neutral200, borderRadius: BorderRadius.circular(2))),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text("${l10n.table} ${table.number}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          const Divider(),
          _buildActionItem(context, Icons.qr_code_2_rounded, l10n.qrCode, "qr"),
          _buildActionItem(context, Icons.check_circle_outline_rounded, l10n.markOccupied, "occupied", color: AppTheme.primaryBlue),
          _buildActionItem(context, Icons.cleaning_services_rounded, l10n.markDirty, "dirty", color: Colors.orange),
          _buildActionItem(context, Icons.event_available_rounded, l10n.markAvailable, "available", color: AppTheme.successGreen),
          _buildActionItem(context, Icons.swap_horiz_rounded, l10n.transferTable, "transfer"),
          _buildActionItem(context, Icons.delete_outline_rounded, l10n.delete, "delete", color: AppTheme.secondaryRed),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildActionItem(BuildContext context, IconData icon, String label, String action, {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppTheme.textSecondary),
      title: Text(label, style: TextStyle(color: color ?? AppTheme.textPrimary, fontWeight: FontWeight.w600)),
      onTap: () => Navigator.pop(context, action),
    );
  }
}

class _OdooGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE2E8F0).withValues(alpha: 0.5)
      ..strokeWidth = 0.5;

    const spacing = 40.0;
    for (double i = 0; i <= size.width; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i <= size.height; i += spacing) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
