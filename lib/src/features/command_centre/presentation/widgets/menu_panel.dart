import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:confetti/confetti.dart';
import 'package:boitex_pos/src/features/menu/providers/menu_provider.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/command_centre/providers/command_centre_providers.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/table_selection_overlay.dart';
import 'package:boitex_pos/src/features/order/presentation/widgets/modifier_sheet.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';

// ─── Design tokens ───────────────────────────────────────────────────────────
const _kBlue     = Color(0xFF1565C0);
const _kRed      = Color(0xFFD32F2F);
const _kBg       = Color(0xFFF9F9F9);
const _kCard     = Color(0xFFFFFFFF);
const _kBorder   = Color(0xFFE0E0E0);
const _kTextPrim = Color(0xFF212121);
const _kTextSec  = Color(0xFF757575);
const _kChipBg   = Color(0xFFEEEEEE);
const _kSearchBg = Color(0xFFF5F5F5);

// ─── MenuPanel ───────────────────────────────────────────────────────────────
class MenuPanel extends ConsumerWidget {
  const MenuPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuItems   = ref.watch(menuProvider);
    final selCat      = ref.watch(selectedCategoryProvider);
    final query       = ref.watch(searchQueryProvider);

    final cats = [null, ...menuItems.map((e) => e.category).toSet().toList()..sort()];

    final filtered = menuItems.where((item) {
      final mc = selCat == null || item.category == selCat;
      final mq = query.isEmpty || item.name.toLowerCase().contains(query.toLowerCase());
      return mc && mq;
    }).toList();

    return Container(
      color: _kBg,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _SearchBar()),
          SliverToBoxAdapter(child: _CategoryChips(cats: cats, selected: selCat)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            sliver: filtered.isEmpty
                ? const SliverFillRemaining(child: _EmptyMenu())
                : SliverGrid(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
                      mainAxisExtent: 268,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => MenuCard(item: filtered[i]),
                      childCount: filtered.length,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── Empty state ─────────────────────────────────────────────────────────────
class _EmptyMenu extends StatelessWidget {
  const _EmptyMenu();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.search_off_rounded, size: 64, color: _kTextSec.withValues(alpha: 0.3)),
        const SizedBox(height: 12),
        const Text("Aucun plat trouvé",
            style: TextStyle(fontFamily: 'Outfit', fontSize: 18, fontWeight: FontWeight.w500, color: _kTextSec)),
      ]),
    );
  }
}

// ─── Search Bar ──────────────────────────────────────────────────────────────
class _SearchBar extends ConsumerStatefulWidget {
  @override
  ConsumerState<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends ConsumerState<_SearchBar> {
  final _ctrl = TextEditingController();

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final q = ref.watch(searchQueryProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: _kSearchBg,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: _kBorder),
        ),
        child: Row(children: [
          const Padding(
            padding: EdgeInsets.only(left: 18, right: 10),
            child: Icon(Icons.search_rounded, color: _kTextSec, size: 22),
          ),
          Expanded(
            child: TextField(
              controller: _ctrl,
              onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
              style: const TextStyle(color: _kTextPrim, fontFamily: 'Outfit', fontSize: 16),
              decoration: const InputDecoration(
                hintText: "Rechercher un plat…",
                hintStyle: TextStyle(color: _kTextSec, fontFamily: 'Outfit', fontSize: 16),
                border: InputBorder.none, isDense: true,
              ),
            ),
          ),
          if (q.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close_rounded, color: _kTextSec, size: 20),
              onPressed: () {
                _ctrl.clear();
                ref.read(searchQueryProvider.notifier).state = '';
              },
            ),
        ]),
      ),
    );
  }
}

// ─── Category Chips ──────────────────────────────────────────────────────────
class _CategoryChips extends ConsumerWidget {
  final List<String?> cats;
  final String?       selected;
  const _CategoryChips({required this.cats, required this.selected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: cats.length,
        itemBuilder: (ctx, i) {
          final cat   = cats[i];
          final label = cat ?? "Tous";
          final isSel = cat == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                color: isSel ? _kBlue : _kChipBg,
                borderRadius: BorderRadius.circular(24),
                boxShadow: isSel
                    ? [BoxShadow(color: _kBlue.withValues(alpha: 0.28), blurRadius: 6, offset: const Offset(0, 2))]
                    : [],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => ref.read(selectedCategoryProvider.notifier).state = cat,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontFamily: 'Outfit', fontWeight: FontWeight.w500, fontSize: 14,
                        color: isSel ? Colors.white : const Color(0xFF616161),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── MenuCard ────────────────────────────────────────────────────────────────
class MenuCard extends ConsumerStatefulWidget {
  final MenuItem item;
  const MenuCard({super.key, required this.item});

  @override
  ConsumerState<MenuCard> createState() => _MenuCardState();
}

class _MenuCardState extends ConsumerState<MenuCard> with SingleTickerProviderStateMixin {
  late final ConfettiController _confetti;
  late final AnimationController _scale;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _confetti  = ConfettiController(duration: const Duration(milliseconds: 800));
    _scale     = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.25).chain(CurveTween(curve: Curves.easeOutBack)), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.25, end: 1.0).chain(CurveTween(curve: Curves.easeInBack)), weight: 50),
    ]).animate(_scale);
  }

  @override
  void dispose() {
    _confetti.dispose();
    _scale.dispose();
    super.dispose();
  }

  void _onAdd(BuildContext ctx) {
    if (!widget.item.isAvailable) return;
    HapticFeedback.lightImpact();
    _scale.forward(from: 0.0);
    _confetti.play();

    final tableId = ref.read(currentTableIdProvider);
    if (tableId == null) {
      TableSelectionOverlay.show(ctx, ref, onSelected: (id) {
        ref.read(currentTableIdProvider.notifier).state = id;
        _doAdd(id);
      });
      return;
    }
    _doAdd(tableId);
  }

  void _doAdd(int tableId) {
    if (widget.item.modifierGroups.isEmpty) {
      SyncService.addItemToOrder(ref, tableId, widget.item);
    } else {
      ModifierSheet.show(context, widget.item, (choices, notes) {
        SyncService.addItemToOrder(ref, tableId, widget.item, choices: choices, notes: notes);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final conn    = ref.watch(connectionProvider);
    final baseUrl = conn.mode == PosMode.main
        ? 'http://127.0.0.1:${conn.customerWebPort}'
        : 'http://${conn.serverIp ?? 'localhost'}:${conn.customerWebPort}';
    final imgUrl  = widget.item.imageUrl != null ? '$baseUrl/${widget.item.imageUrl}' : null;

    return Opacity(
      opacity: widget.item.isAvailable ? 1.0 : 0.5,
      child: Container(
        decoration: BoxDecoration(
          color: _kCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _kBorder),
          boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 8, offset: Offset(0, 4))],
        ),
        child: Stack(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // ─ Image ──────────────────────────────────────────────────────
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: imgUrl != null
                    ? CachedNetworkImage(
                        imageUrl: imgUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: const Color(0xFFF0F0F0)),
                        errorWidget: (_, __, ___) => Container(
                          color: const Color(0xFFF0F0F0),
                          child: const Icon(Icons.fastfood_rounded, color: Color(0xFFBBBBBB), size: 44),
                        ),
                      )
                    : Container(
                        color: const Color(0xFFF0F0F0),
                        child: const Icon(Icons.fastfood_rounded, color: Color(0xFFBBBBBB), size: 44),
                      ),
              ),
            ),
            // ─ Info ───────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(children: [
                Text(
                  widget.item.name,
                  style: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w600, fontSize: 16, color: _kTextPrim),
                  maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  "${widget.item.price.toStringAsFixed(0)} DA",
                  style: const TextStyle(fontFamily: 'Outfit', fontSize: 14, color: _kRed),
                ),
              ]),
            ),
          ]),

          // ─ Unavailable badge ────────────────────────────────────────────
          if (!widget.item.isAvailable)
            Positioned(
              top: 10, left: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: const BoxDecoration(
                  color: _kRed,
                  borderRadius: BorderRadius.horizontal(right: Radius.circular(4)),
                ),
                child: const Text("Indisponible",
                    style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'Outfit')),
              ),
            ),

          // ─ Add button + confetti ─────────────────────────────────────────
          Positioned(
            bottom: 64, right: 10,
            child: Stack(alignment: Alignment.center, children: [
              ConfettiWidget(
                confettiController: _confetti,
                blastDirection: -pi / 2,
                emissionFrequency: 0.05,
                numberOfParticles: 14,
                maxBlastForce: 20,
                minBlastForce: 8,
                gravity: 0.22,
                colors: const [_kBlue, _kRed, Colors.green, Colors.orange, Colors.purple, Colors.teal],
              ),
              if (widget.item.isAvailable)
                ScaleTransition(
                  scale: _scaleAnim,
                  child: GestureDetector(
                    onTap: () => _onAdd(context),
                    child: Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: _kBlue, shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: _kBlue.withValues(alpha: 0.38), blurRadius: 8, offset: const Offset(0, 3))],
                      ),
                      child: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
                    ),
                  ),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}
