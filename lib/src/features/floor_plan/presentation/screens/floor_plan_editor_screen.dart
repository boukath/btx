import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:boitex_pos/src/features/floor_plan/models/table_model.dart';
import 'package:boitex_pos/src/features/floor_plan/providers/table_provider.dart';
import 'package:boitex_pos/src/features/floor_plan/presentation/widgets/table_card.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

// Global provider to hold the uploaded image in memory.
// Note: In a production environment, you would upload this Uint8List to your backend/database
// so that the waiter tablets can download the saved URL!
final floorPlanBackgroundProvider = StateProvider<Uint8List?>((ref) => null);

class FloorPlanEditorScreen extends ConsumerStatefulWidget {
  const FloorPlanEditorScreen({super.key});

  @override
  ConsumerState<FloorPlanEditorScreen> createState() => _FloorPlanEditorScreenState();
}

class _FloorPlanEditorScreenState extends ConsumerState<FloorPlanEditorScreen> {
  static const double canvasWidth = 2000;
  static const double canvasHeight = 1500;

  final TransformationController _transformationController = TransformationController();

  Future<void> _pickBackground() async {
    final ImagePicker picker = ImagePicker();
    // Opens the native file explorer on Windows/Mac or gallery on tablets
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final bytes = await image.readAsBytes();
      // Save the image bytes to our Riverpod state
      ref.read(floorPlanBackgroundProvider.notifier).state = bytes;
    }
  }

  void _showAddTableDialog(AppLocalizations l10n) {
    final formKey = GlobalKey<FormState>();
    String number = '';
    int seats = 2;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.addTable),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: InputDecoration(labelText: l10n.tableNumber),
                  validator: (value) => (value == null || value.isEmpty) ? l10n.fieldRequired : null,
                  onSaved: (value) => number = value!,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: InputDecoration(labelText: l10n.numberOfSeats),
                  keyboardType: TextInputType.number,
                  initialValue: '2',
                  onSaved: (value) => seats = int.parse(value!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  formKey.currentState!.save();
                  ref.read(tableProvider.notifier).addTable(number, seats, x: 500, y: 400);
                  Navigator.pop(context);
                }
              },
              child: Text(l10n.all), // Using all as placeholder for 'Add'
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tables = ref.watch(tableProvider);
    final bgBytes = ref.watch(floorPlanBackgroundProvider);

    return LayoutBuilder(
        builder: (context, constraints) {
          final isPhone = constraints.maxWidth < 600;

          if (isPhone) {
            return Scaffold(
              backgroundColor: AppTheme.backgroundLight,
              appBar: AppBar(title: Text(l10n.floorEditor), backgroundColor: Colors.white),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.desktop_windows_rounded, size: 80, color: Colors.black12),
                      const SizedBox(height: 24),
                      Text(
                        l10n.error,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.phoneEditorDisabled,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppTheme.textSecondary, height: 1.5),
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l10n.ok.toUpperCase()),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return Scaffold(
            backgroundColor: AppTheme.backgroundLight,
            appBar: AppBar(
              title: Text(l10n.floorEditor, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              backgroundColor: Colors.white,
              elevation: 0,
              actions: [
                // Premium Upload Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: TextButton.icon(
                    onPressed: _pickBackground,
                    icon: const Icon(Icons.add_photo_alternate_rounded, color: AppTheme.primaryBlue),
                    label: Text(l10n.save.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                    style: TextButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              ],
            ),
            body: InteractiveViewer(
              transformationController: _transformationController,
              constrained: false,
              boundaryMargin: const EdgeInsets.all(1000),
              minScale: 0.1,
              maxScale: 2.0,
              child: SizedBox(
                width: canvasWidth,
                height: canvasHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [

                    // --- DYNAMIC BACKGROUND ENGINE ---
                    Container(
                      width: canvasWidth,
                      height: canvasHeight,
                      decoration: BoxDecoration(
                        color: Colors.grey[200], // Fallback color
                        image: bgBytes != null
                            ? DecorationImage(
                          image: MemoryImage(bgBytes), // Loads the uploaded file from memory!
                          fit: BoxFit.cover,
                        )
                        // Fallback to the Unsplash image if nothing is uploaded yet
                            : const DecorationImage(
                          image: NetworkImage('https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?q=80&w=2070&auto=format&fit=crop'),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Container(
                        // Elegant dark glass overlay
                        color: Colors.black.withValues(alpha: 0.65),
                      ),
                    ),
                    // --------------------------------------

                    ...tables.map((table) => _DraggableTable(
                      table: table,
                      onDragEnd: (offset) {
                        ref.read(tableProvider.notifier).updateTablePosition(table.id, offset.dx, offset.dy);
                      },
                    )),
                  ],
                ),
              ),
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _showAddTableDialog(l10n),
              icon: const Icon(Icons.add),
              label: Text(l10n.addTable.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
              elevation: 8,
            ),
          );
        }
    );
  }
}

class _DraggableTable extends ConsumerStatefulWidget {
  final TableModel table;
  final Function(Offset) onDragEnd;

  const _DraggableTable({required this.table, required this.onDragEnd});

  @override
  ConsumerState<_DraggableTable> createState() => _DraggableTableState();
}

class _DraggableTableState extends ConsumerState<_DraggableTable> {
  late double _x;
  late double _y;

  @override
  void initState() {
    super.initState();
    _x = widget.table.x;
    _y = widget.table.y;
  }

  @override
  void didUpdateWidget(covariant _DraggableTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.table.x != widget.table.x || oldWidget.table.y != widget.table.y) {
      setState(() {
        _x = widget.table.x;
        _y = widget.table.y;
      });
    }
  }

  void _showDeleteDialog() {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteTable),
        content: Text('Are you sure you want to delete table ${widget.table.number}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.secondaryRed),
            onPressed: () {
              ref.read(tableProvider.notifier).deleteTable(widget.table.id);
              Navigator.pop(context);
            },
            child: Text(l10n.delete, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _x,
      top: _y,
      child: TableCard(
        table: widget.table,
        onTap: () {},
        onDoubleTap: () {},
        onLongPress: _showDeleteDialog,
        onPanUpdate: (delta) {
          setState(() {
            _x += delta.dx;
            _y += delta.dy;
          });
        },
        onPanEnd: () {
          widget.onDragEnd(Offset(_x, _y));
        },
      ),
    );
  }
}
