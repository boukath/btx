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
import 'package:boitex_pos/src/core/network/sync_service.dart';
import 'package:boitex_pos/src/features/floor_plan/presentation/screens/floor_plan_editor_screen.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class WaiterFloorPlanScreen extends ConsumerStatefulWidget {
  const WaiterFloorPlanScreen({super.key});

  @override
  ConsumerState<WaiterFloorPlanScreen> createState() => _WaiterFloorPlanScreenState();
}

class _WaiterFloorPlanScreenState extends ConsumerState<WaiterFloorPlanScreen> {
  final TransformationController _transformationController = TransformationController();
  String _searchQuery = '';
  String? _selectedFilter;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tables = ref.watch(tableProvider);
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
        if (!table.number.toLowerCase().contains(query)) return false;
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
                    : _buildTabletCanvas(filteredTables, bgBytes),
              ),
            ],
          ),
          floatingActionButton: isPhone ? null : FloatingActionButton(
            onPressed: () => _transformationController.value = Matrix4.identity(),
            backgroundColor: Colors.white,
            foregroundColor: AppTheme.primaryBlue,
            elevation: 4,
            child: const Icon(Icons.center_focus_strong_rounded),
          ),
        );
      }
    );
  }

  Widget _buildTopBar(bool isPhone, AppLocalizations l10n) {
    final filters = [l10n.all, l10n.available, l10n.occupied, l10n.dirty, l10n.reserved];
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppTheme.neutral200)),
      ),
      child: Column(
        children: [
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.neutral100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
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
          onTap: () => context.push('/waiter-order/${table.id}'),
          onDoubleTap: () => context.push('/waiter-order/${table.id}'),
          onLongPress: () => _showStatusMenu(context, table),
          onPanUpdate: (_) {},
          onPanEnd: () {},
        );
      },
    );
  }

  Widget _buildTabletCanvas(List<TableModel> filteredTables, Uint8List? bgBytes) {
    if (filteredTables.isEmpty) return _buildEmptyState(AppLocalizations.of(context));

    return InteractiveViewer(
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
              return Positioned(
                left: table.x,
                top: table.y,
                child: TableCard(
                  table: table,
                  onTap: () => context.push('/waiter-order/${table.id}'),
                  onDoubleTap: () => context.push('/waiter-order/${table.id}'),
                  onLongPress: () => _showStatusMenu(context, table),
                  onPanUpdate: (_) {},
                  onPanEnd: () {},
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.sync_problem_rounded, size: 80, color: AppTheme.neutral200),
          const SizedBox(height: 16),
          Text(
            l10n.noOrders,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.connectionFailed,
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  void _showStatusMenu(BuildContext context, TableModel table) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => _WaiterActionSheet(table: table),
    );

    if (result != null) {
      _handleAction(result, table);
    }
  }

  void _handleAction(String action, TableModel table) {
    switch (action) {
      case 'order': context.push('/waiter-order/${table.id}'); break;
      case 'available': SyncService.updateTableStatus(ref, table.id, TableStatus.available); break;
      case 'dirty': SyncService.updateTableStatus(ref, table.id, TableStatus.dirty); break;
      case 'transfer': _showTransferDialog(table, AppLocalizations.of(context)); break;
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
}

class _WaiterActionSheet extends StatelessWidget {
  final TableModel table;
  const _WaiterActionSheet({required this.table});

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
          _buildActionItem(context, Icons.add_shopping_cart_rounded, l10n.addToOrder, "order"),
          _buildActionItem(context, Icons.event_available_rounded, l10n.markAvailable, "available", color: AppTheme.successGreen),
          _buildActionItem(context, Icons.cleaning_services_rounded, l10n.markDirty, "dirty", color: Colors.orange),
          _buildActionItem(context, Icons.swap_horiz_rounded, l10n.transferTable, "transfer"),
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
