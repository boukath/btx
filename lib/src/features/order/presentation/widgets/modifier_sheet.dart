import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_group.dart';
import 'package:boitex_pos/src/features/menu/models/modifier_option.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';

const _kBlue   = Color(0xFF1565C0);
const _kRed    = Color(0xFFD32F2F);
const _kBorder = Color(0xFFE0E0E0);
const _kTextP  = Color(0xFF212121);
const _kTextS  = Color(0xFF757575);

class ModifierSheet extends ConsumerStatefulWidget {
  final MenuItem item;
  final Function(List<ModifierChoice> choices, String? notes) onAdd;

  const ModifierSheet({super.key, required this.item, required this.onAdd});

  static Future<void> show(
    BuildContext context,
    MenuItem item,
    Function(List<ModifierChoice>, String?) onAdd,
  ) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ModifierSheet(item: item, onAdd: onAdd),
    );
  }

  @override
  ConsumerState<ModifierSheet> createState() => _ModifierSheetState();
}

class _ModifierSheetState extends ConsumerState<ModifierSheet> {
  final Map<int, List<ModifierOption>> _selections = {};
  final TextEditingController _notes = TextEditingController();

  void _toggle(ModifierGroup group, ModifierOption option) {
    HapticFeedback.lightImpact();
    setState(() {
      final cur = _selections[group.id] ?? [];
      if (cur.contains(option)) {
        cur.remove(option);
      } else if (group.maxSelection == 1) {
        _selections[group.id] = [option];
      } else if (cur.length < group.maxSelection) {
        cur.add(option);
        _selections[group.id] = cur;
      }
    });
  }

  bool get _isValid {
    for (final g in widget.item.modifierGroups) {
      if (g.minSelection > 0 && (_selections[g.id] ?? []).length < g.minSelection) {
        return false;
      }
    }
    return true;
  }

  @override
  void dispose() { _notes.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final conn   = ref.watch(connectionProvider);
    final isPhone = MediaQuery.of(context).size.width < 600;
    final baseUrl = conn.mode == PosMode.main
        ? 'http://127.0.0.1:${conn.customerWebPort}'
        : 'http://${conn.serverIp ?? 'localhost'}:${conn.customerWebPort}';

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        height: MediaQuery.of(context).size.height * (isPhone ? 0.92 : 0.62),
        decoration: BoxDecoration(
          // Light glassmorphism: white with high opacity + blur behind
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: const Border(top: BorderSide(color: _kBorder)),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 24, offset: Offset(0, -6))],
        ),
        child: Column(children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 4),
            width: 44, height: 4,
            decoration: BoxDecoration(color: _kBorder, borderRadius: BorderRadius.circular(2)),
          ),
          // Image header
          _buildHeader(baseUrl),
          const Divider(color: _kBorder, height: 1),
          // Content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                if (widget.item.description != null) ...[
                  Text(widget.item.description!,
                      style: const TextStyle(color: _kTextS, fontSize: 15, fontFamily: 'Outfit')),
                  const SizedBox(height: 20),
                ],
                ...widget.item.modifierGroups.map(_buildGroup),
                // Notes
                TextField(
                  controller: _notes,
                  style: const TextStyle(color: _kTextP, fontFamily: 'Outfit'),
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context).specialInstructions,
                    labelStyle: const TextStyle(color: _kTextS, fontFamily: 'Outfit'),
                    filled: true,
                    fillColor: const Color(0xFFF5F5F5),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _kBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _kBorder),
                    ),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
          // Footer button
          _buildFooter(),
        ]),
      ),
    );
  }

  Widget _buildHeader(String baseUrl) {
    return Stack(children: [
      // image
      Container(
        height: 180, width: double.infinity,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          child: widget.item.imageUrl != null
              ? CachedNetworkImage(
                  imageUrl: '$baseUrl/${widget.item.imageUrl}',
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(color: const Color(0xFFF0F0F0)),
                  errorWidget: (_, __, ___) => Container(
                    color: const Color(0xFFF0F0F0),
                    child: const Icon(Icons.fastfood_rounded, color: Color(0xFFBBBBBB), size: 56),
                  ),
                )
              : Container(
                  color: const Color(0xFFF0F0F0),
                  child: const Icon(Icons.fastfood_rounded, color: Color(0xFFBBBBBB), size: 56),
                ),
        ),
      ),
      // Gradient overlay
      Positioned.fill(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black.withValues(alpha: 0.5)],
            ),
          ),
        ),
      ),
      // Name + price
      Positioned(
        bottom: 16, left: 20, right: 20,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.item.name,
              style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, fontFamily: 'Outfit')),
          Text(CurrencyFormatter.format(widget.item.price),
              style: const TextStyle(color: Color(0xFFFFB300), fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Outfit')),
        ]),
      ),
      // Close button
      Positioned(
        top: 14, right: 14,
        child: CircleAvatar(
          backgroundColor: Colors.black.withValues(alpha: 0.3),
          child: IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
    ]);
  }

  Widget _buildGroup(ModifierGroup group) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(group.name.toUpperCase(),
            style: const TextStyle(fontWeight: FontWeight.bold, color: _kTextP, letterSpacing: 0.8, fontSize: 15, fontFamily: 'Outfit')),
        if (group.minSelection > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: _kRed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: const Text("Obligatoire",
                style: TextStyle(color: _kRed, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'Outfit')),
          ),
      ]),
      const SizedBox(height: 12),
      Wrap(
        spacing: 10, runSpacing: 10,
        children: group.options.map((opt) {
          final isSel   = (_selections[group.id] ?? []).contains(opt);
          final extra   = opt.priceAdjustment > 0 ? ' +${CurrencyFormatter.format(opt.priceAdjustment)}' : '';
          return FilterChip(
            label: Text('${opt.name}$extra'),
            selected: isSel,
            onSelected: (_) => _toggle(group, opt),
            backgroundColor: const Color(0xFFF5F5F5),
            selectedColor: _kBlue,
            labelStyle: TextStyle(
              color: isSel ? Colors.white : _kTextP,
              fontWeight: isSel ? FontWeight.bold : FontWeight.w500,
              fontFamily: 'Outfit',
            ),
            shape: StadiumBorder(side: BorderSide(color: isSel ? Colors.transparent : _kBorder)),
            showCheckmark: false,
            elevation: isSel ? 3 : 0,
            shadowColor: _kBlue.withValues(alpha: 0.3),
          );
        }).toList(),
      ),
      const SizedBox(height: 24),
    ]);
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _kBorder)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity, height: 58,
          child: ElevatedButton(
            onPressed: _isValid
                ? () {
                    final choices = _selections.entries.map((e) {
                      final g = widget.item.modifierGroups.firstWhere((g) => g.id == e.key);
                      return ModifierChoice(group: g, selectedOptions: e.value);
                    }).toList();
                    widget.onAdd(choices, _notes.text.isEmpty ? null : _notes.text);
                    Navigator.pop(context);
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _kBlue,
              disabledBackgroundColor: const Color(0xFFBBBBBB),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 2,
            ),
            child: const Text(
              "Ajouter à la commande",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, fontFamily: 'Outfit'),
            ),
          ),
        ),
      ),
    );
  }
}
