import 'dart:ui';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/presentation/widgets/table_card.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';
import 'package:boitex_pos/src/features/floor_plan/presentation/widgets/qr_code_dialog.dart';
import 'package:boitex_pos/src/features/floor_plan/presentation/screens/floor_plan_editor_screen.dart';
import 'package:boitex_pos/src/features/menu/presentation/screens/menu_display_screen.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class FloorPlanScreen extends ConsumerStatefulWidget {
  const FloorPlanScreen({super.key});

  @override
  ConsumerState<FloorPlanScreen> createState() => _FloorPlanScreenState();
}

class _FloorPlanScreenState extends ConsumerState<FloorPlanScreen> {
  String? _selectedFilter;
  String _searchQuery = '';
  final _searchController = TextEditingController();
  final TransformationController _transformationController = TransformationController();

  int? _draggingTableId;
  double _dragX = 0;
  double _dragY = 0;

  @override
  void dispose() {
    _searchController.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _transformationController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tables = ref.watch(tableProvider);
    final isMain = ref.watch(connectionProvider).mode == PosMode.main;
    final bgBytes = ref.watch(floorPlanBackgroundProvider);

    _selectedFilter ??= l10n.all;

    final filteredTables = tables.where((table) {
      if (_selectedFilter != l10n.all) {
        final statusMap = {
          l10n.available: TableStatus.available,
          l10n.occupied: TableStatus.occupied,
          l10n.dirty: TableStatus.dirty,
          l10n.reserved: TableStatus.reserved,
          l10n.paying: TableStatus.paying,
        };
        if (statusMap[_selectedFilter] != table.status) return false;
      }
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!table.number.toLowerCase().contains(query) && !(table.guestName?.toLowerCase().contains(query) ?? false)) return false;
      }
      return true;
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isPhone = constraints.maxWidth < 600;

        return Scaffold(
          backgroundColor: AppTheme.backgroundLight,
          body: Column(
            children: [
              _buildTopBar(isPhone, l10n),
              Expanded(
                child: isPhone
                    ? _buildPhoneGrid(filteredTables)
                    : _buildTabletCanvas(filteredTables, isMain, bgBytes),
              ),
            ],
          ),
          floatingActionButton: isMain ? _buildFAB(l10n) : null,
        );
      }
    );
  }

  Widget _buildTopBar(bool isPhone, AppLocalizations l10n) {
    final filters = [l10n.all, l10n.available, l10n.occupied, l10n.dirty, l10n.reserved, l10n.paying];
    
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppTheme.neutral200)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.neutral100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: l10n.searchTables,
                      prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textSecondary),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _buildIconButton(Icons.grid_view_rounded, () {}),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: filters.map((filter) => _buildFilterChip(filter)).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) setState(() => _selectedFilter = label);
        },
        backgroundColor: Colors.white,
        selectedColor: AppTheme.primaryBlue,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppTheme.textSecondary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          fontSize: 13,
        ),
        shape: StadiumBorder(
          side: BorderSide(
            color: isSelected ? AppTheme.primaryBlue : AppTheme.neutral200,
          ),
        ),
        showCheckmark: isSelected,
        checkmarkColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onTap) {
    return Container(
      height: 48,
      width: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.neutral200),
      ),
      child: IconButton(
        icon: Icon(icon, color: AppTheme.textPrimary, size: 20),
        onPressed: onTap,
      ),
    );
  }

  Widget _buildPhoneGrid(List<TableModel> filteredTables) {
    if (filteredTables.isEmpty) return _buildEmptyState(AppLocalizations.of(context));

    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        mainAxisExtent: 120,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: filteredTables.length,
      itemBuilder: (context, index) {
        final table = filteredTables[index];
        return TableCard(
          table: table,
          compact: true,
          onTap: () => context.push('/order/${table.id}'),
          onDoubleTap: () => context.push('/order/${table.id}'),
          onLongPress: () => _showTableMenu(context, table),
          onPanUpdate: (_) {},
          onPanEnd: () {},
        );
      },
    );
  }

  Widget _buildTabletCanvas(List<TableModel> filteredTables, bool isMain, Uint8List? bgBytes) {
    return Stack(
      children: [
        InteractiveViewer(
          transformationController: _transformationController,
          constrained: false,
          boundaryMargin: const EdgeInsets.all(1000),
          minScale: 0.1,
          maxScale: 2.0,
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
                ...filteredTables.map((table) {
                  final isDraggingThis = _draggingTableId == table.id;
                  final x = isDraggingThis ? _dragX : table.x;
                  final y = isDraggingThis ? _dragY : table.y;

                  return Positioned(
                    left: x,
                    top: y,
                    child: TableCard(
                      table: table,
                      onTap: () => context.push('/order/${table.id}'),
                      onDoubleTap: () => context.push('/order/${table.id}'),
                      onLongPress: () => _showTableMenu(context, table),
                      onPanUpdate: (delta) {
                        if (!isMain) return;
                        setState(() {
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
                        if (_draggingTableId != null) {
                          ref.read(tableProvider.notifier).updateTablePosition(table.id, _dragX, _dragY);
                          setState(() => _draggingTableId = null);
                        }
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        Positioned(
          right: 24,
          bottom: 24,
          child: FloatingActionButton(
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

  Widget _buildFAB(AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.only(bottom: 80), // Avoid overlap with floating nav
      child: FloatingActionButton.extended(
        onPressed: () => context.push('/floor-plan-editor'),
        backgroundColor: AppTheme.primaryBlue,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(l10n.addTable.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        elevation: 8,
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.table_bar_rounded, size: 80, color: AppTheme.neutral200),
          const SizedBox(height: 16),
          Text(
            l10n.noOrders,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => setState(() => _selectedFilter = l10n.all),
            child: const Text("Clear Filters"),
          ),
        ],
      ),
    );
  }

  // --- Actions ---

  void _showTableMenu(BuildContext context, TableModel table) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => _TableActionSheet(table: table),
    );

    if (result != null) {
      _handleMenuAction(result, table);
    }
  }

  void _handleMenuAction(String action, TableModel table) {
    final l10n = AppLocalizations.of(context);
     switch (action) {
      case 'open':
        context.push('/order/${table.id}');
        break;
      case 'menu':
        Navigator.push(context, MaterialPageRoute(builder: (context) => MenuDisplayScreen()));
        break;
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
      case 'reserve':
        _showReserveDialog(table, l10n);
        break;
      case 'transfer':
        _showTransferDialog(table, l10n);
        break;
      case 'delete':
        _showDeleteConfirmation(table, l10n);
        break;
    }
  }

  void _showReserveDialog(TableModel table, AppLocalizations l10n) {
    String name = '';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.reserveTable),
        content: TextField(
          decoration: InputDecoration(labelText: l10n.fullName, hintText: 'Enter name...'),
          onChanged: (v) => name = v,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () {
              SyncService.updateTableStatus(ref, table.id, TableStatus.reserved, guestName: name);
              Navigator.pop(context);
            },
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
  }

  void _showTransferDialog(TableModel table, AppLocalizations l10n) {
    final allTables = ref.read(tableProvider);
    final availableTables = allTables.where((t) => t.id != table.id && t.status == TableStatus.available).toList();

    if (availableTables.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.connectionFailed))); // Using connectionFailed as placeholder for 'no available tables'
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
          _buildActionItem(context, Icons.open_in_new_rounded, l10n.openTable, "open"),
          _buildActionItem(context, Icons.menu_book_rounded, l10n.showMenu, "menu"),
          _buildActionItem(context, Icons.qr_code_2_rounded, l10n.qrCode, "qr"),
          _buildActionItem(context, Icons.check_circle_outline_rounded, l10n.markOccupied, "occupied", color: AppTheme.primaryBlue),
          _buildActionItem(context, Icons.cleaning_services_rounded, l10n.markDirty, "dirty", color: Colors.orange),
          _buildActionItem(context, Icons.event_available_rounded, l10n.markAvailable, "available", color: AppTheme.successGreen),
          _buildActionItem(context, Icons.event_note_rounded, l10n.reserveTable, "reserve"),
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
