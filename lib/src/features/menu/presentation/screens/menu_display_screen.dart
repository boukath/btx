import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/menu/providers/menu_provider.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';

class MenuDisplayScreen extends ConsumerWidget {
  const MenuDisplayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuItems = ref.watch(menuProvider);
    final categories = menuItems.map((e) => e.category).toSet().toList()..sort();
    final connection = ref.watch(connectionProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Menu'),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 24),
        itemCount: categories.length,
        itemBuilder: (context, catIdx) {
          final category = categories[catIdx];
          final items = menuItems.where((e) => e.category == category).toList()
            ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Text(
                  category.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ),
              ...items.map((item) => _buildMenuTile(context, item, connection)).toList(),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMenuTile(BuildContext context, MenuItem item, PosConnectionState connection) {
    final baseUrl = connection.mode == PosMode.main 
        ? 'http://127.0.0.1:8081' 
        : 'http://${connection.serverIp}:8081';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (item.description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.description!,
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  CurrencyFormatter.format(item.price),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryBlue,
                    fontSize: 16,
                  ),
                ),
                if (item.dietaryTags.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: item.dietaryTags.map((tag) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold),
                      ),
                    )).toList(),
                  ),
                ],
              ],
            ),
          ),
          if (item.imageUrl != null) ...[
            const SizedBox(width: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: '$baseUrl/${item.imageUrl}',
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(color: Colors.grey[100]),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
