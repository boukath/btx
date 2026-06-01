import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:confetti/confetti.dart';
import 'package:boitex_pos/src/features/menu/providers/menu_provider.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/command_centre/providers/command_centre_providers.dart';
import 'package:boitex_pos/src/features/order/presentation/widgets/modifier_sheet.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class MenuSelectionPanel extends ConsumerWidget {
  const MenuSelectionPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final menuItems = ref.watch(menuProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider) ?? l10n.all;
    final searchQuery = ref.watch(searchQueryProvider);
    
    final categories = [l10n.all, ...menuItems.map((e) => e.category).toSet().toList()..sort()];

    final filteredMenu = menuItems.where((item) {
      final matchesCat = selectedCategory == l10n.all || item.category == selectedCategory;
      final matchesSearch = item.name.toLowerCase().contains(searchQuery.toLowerCase());
      return matchesCat && matchesSearch;
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _buildSearchBar(context, ref, searchQuery, l10n),
        ),
        SliverToBoxAdapter(
          child: _buildCategoryChips(categories, selectedCategory, ref),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(24.0),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisExtent: 260,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = filteredMenu[index];
                return _MenuCard(item: item);
              },
              childCount: filteredMenu.length,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context, WidgetRef ref, String query, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 4),
              blurStyle: BlurStyle.inner,
            ),
          ],
        ),
        child: Row(
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 20, right: 12),
              child: Icon(Icons.search_rounded, color: Color(0xFFB0B0B0)),
            ),
            Expanded(
              child: TextField(
                onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
                style: const TextStyle(color: Colors.white, fontFamily: 'Outfit', fontSize: 16),
                decoration: InputDecoration(
                  hintText: "Rechercher un plat...", // TODO: Use l10n
                  hintStyle: const TextStyle(color: Color(0xFFB0B0B0), fontFamily: 'Outfit'),
                  border: InputBorder.none,
                ),
              ),
            ),
            if (query.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.close_rounded, color: Color(0xFFB0B0B0)),
                onPressed: () {
                  ref.read(searchQueryProvider.notifier).state = '';
                  // Also clear the textfield, but standard state binding is fine for this demo
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChips(List<String> categories, String selected, WidgetRef ref) {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = cat == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFFFB300) : const Color(0xFF2C2C2C),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: isSelected ? Colors.transparent : const Color(0xFF404040)),
                boxShadow: isSelected
                    ? [BoxShadow(color: const Color(0xFFFFB300).withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 2))]
                    : [],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(25),
                  onTap: () => ref.read(selectedCategoryProvider.notifier).state = cat,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Center(
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                          color: isSelected ? Colors.black : Colors.white,
                        ),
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

class _MenuCard extends ConsumerStatefulWidget {
  final MenuItem item;
  const _MenuCard({required this.item});

  @override
  ConsumerState<_MenuCard> createState() => _MenuCardState();
}

class _MenuCardState extends ConsumerState<_MenuCard> with SingleTickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(milliseconds: 800));
    _scaleController = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3).chain(CurveTween(curve: Curves.easeOutCubic)), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0).chain(CurveTween(curve: Curves.easeInCubic)), weight: 50),
    ]).animate(_scaleController);
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  void _onAdd() {
    if (!widget.item.isAvailable) return;
    HapticFeedback.lightImpact();
    _scaleController.forward(from: 0.0);
    _confettiController.play();

    final tableId = ref.read(currentTableIdProvider);
    if (tableId == null) return;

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
    final conn = ref.watch(connectionProvider);
    final baseUrl = 'http://${conn.deviceIp ?? 'localhost'}:${conn.customerWebPort}';
    final imageUrl = widget.item.imageUrl?.replaceAll('http://localhost:8080', baseUrl);

    return Opacity(
      opacity: widget.item.isAvailable ? 1.0 : 0.5,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF3A3A3A)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: imageUrl != null
                        ? CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(color: const Color(0xFF333333)), // shimmer could go here
                            errorWidget: (context, url, error) => const Icon(Icons.broken_image, color: Colors.grey),
                          )
                        : Container(
                            color: const Color(0xFF333333),
                            child: const Icon(Icons.fastfood_rounded, color: Colors.grey, size: 48),
                          ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.name,
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${widget.item.price.toStringAsFixed(2)} DA",
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w400,
                          fontSize: 14,
                          color: Color(0xFFFFB300),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            if (!widget.item.isAvailable)
              Positioned(
                top: 12,
                left: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.horizontal(right: Radius.circular(4)),
                  ),
                  child: const Text("Indisponible", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),

            Positioned(
              bottom: 8,
              right: 8,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ConfettiWidget(
                    confettiController: _confettiController,
                    blastDirection: -pi / 2, // straight up
                    emissionFrequency: 0.05,
                    numberOfParticles: 10,
                    maxBlastForce: 20,
                    minBlastForce: 10,
                    gravity: 0.2,
                    colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
                  ),
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: GestureDetector(
                      onTap: _onAdd,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB300),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFFB300).withValues(alpha: 0.4),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            )
                          ],
                        ),
                        child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
