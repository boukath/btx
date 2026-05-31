import 'package:flutter/material.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/order/presentation/widgets/modifier_dialog.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MenuItemCard extends ConsumerWidget {
  final int tableId;
  final MenuItem item;

  const MenuItemCard({
    super.key,
    required this.tableId,
    required this.item,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final connection = ref.watch(connectionProvider);

    return Container(
      width: 160,
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: item.isAvailable ? () => _handleTap(context, ref, l10n) : null,
          child: Opacity(
            opacity: item.isAvailable ? 1.0 : 0.6,
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 5,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                        child: item.imageUrl != null
                            ? _buildImage(connection)
                            : Container(
                                color: AppTheme.primaryBlue.withValues(alpha: 0.05),
                                child: const Icon(Icons.restaurant_rounded, color: AppTheme.primaryBlue, size: 40),
                              ),
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const Spacer(),
                            if (item.dietaryTags.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4.0),
                                child: Row(
                                  children: item.dietaryTags.take(3).map((tag) => _buildDietaryIcon(tag)).toList(),
                                ),
                              ),
                            Text(
                              CurrencyFormatter.format(item.price),
                              style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      CurrencyFormatter.format(item.price),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                  ),
                ),
                if (!item.isAvailable)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('86', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleTap(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    if (item.modifierGroups.isEmpty) {
      SyncService.addItemToOrder(ref, tableId, item);
      _showSuccess(context, l10n);
    } else {
      ModifierDialog.show(context, item, (choices, notes) {
        SyncService.addItemToOrder(ref, tableId, item, choices: choices, notes: notes);
        _showSuccess(context, l10n);
      });
    }
  }

  void _showSuccess(BuildContext context, AppLocalizations l10n) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.success),
        backgroundColor: AppTheme.primaryBlue,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Widget _buildImage(PosConnectionState connection) {
    final baseUrl = connection.mode == PosMode.main 
        ? 'http://127.0.0.1:8081' 
        : 'http://${connection.serverIp}:8081';

    return CachedNetworkImage(
      imageUrl: '$baseUrl/${item.imageUrl}',
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(color: Colors.grey[100]),
      errorWidget: (context, url, error) => const Icon(Icons.error),
    );
  }

  Widget _buildDietaryIcon(String tag) {
    IconData icon;
    Color color;
    switch (tag.toLowerCase()) {
      case 'vegetarian': icon = Icons.eco; color = Colors.green; break;
      case 'spicy': icon = Icons.whatshot_rounded; color = Colors.red; break;
      case 'vegan': icon = Icons.eco_rounded; color = Colors.lightGreen; break;
      default: icon = Icons.info_outline_rounded; color = Colors.blue;
    }
    return Padding(
      padding: const EdgeInsets.only(right: 4.0),
      child: Icon(icon, size: 14, color: color),
    );
  }
}
