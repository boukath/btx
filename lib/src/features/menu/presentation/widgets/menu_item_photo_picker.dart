import 'dart:io';
import 'package:flutter/material.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/src/core/utils/image_utils.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';

class MenuItemPhotoPicker extends ConsumerWidget {
  final int itemId;
  final String? imageUrl;
  final Function(String?) onImageSelected;

  const MenuItemPhotoPicker({
    super.key,
    required this.itemId,
    this.imageUrl,
    required this.onImageSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final connection = ref.watch(connectionProvider);
    final isMain = connection.mode == PosMode.main;

    return GestureDetector(
      onTap: isMain ? () => _showPicker(context) : null,
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey[300]!),
        ),
        clipBehavior: Clip.antiAlias,
        child: imageUrl != null
            ? _buildImage(connection)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.camera_alt_rounded, size: 48, color: AppTheme.primaryBlue.withValues(alpha: 0.5)),
                  const SizedBox(height: 8),
                  Text(l10n.photo, style: TextStyle(color: Colors.grey[600])),
                ],
              ),
      ),
    );
  }

  Widget _buildImage(PosConnectionState connection) {
    if (connection.mode == PosMode.main) {
       // On Main POS, images are local. But for simplicity and consistency, 
       // we can serve them via the local server too, or load directly from file.
       // Let's try to load from local file first.
       return FutureBuilder<String>(
         future: ImageUtils.getLocalImagesPath(),
         builder: (context, snapshot) {
           if (snapshot.hasData) {
             final fileName = imageUrl!.split('/').last;
             final file = File('${snapshot.data}/$fileName');
             if (file.existsSync()) {
               return Image.file(file, fit: BoxFit.cover);
             }
           }
           return const Center(child: CircularProgressIndicator());
         },
       );
    } else {
      final baseUrl = 'http://${connection.serverIp}:8081';
      return CachedNetworkImage(
        imageUrl: '$baseUrl/$imageUrl',
        fit: BoxFit.cover,
        placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
        errorWidget: (context, url, error) => const Icon(Icons.error),
      );
    }
  }

  void _showPicker(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(l10n.chooseFromGallery),
              onTap: () async {
                Navigator.pop(context);
                final path = await ImageUtils.pickAndSaveImage(itemId);
                if (path != null) onImageSelected(path);
              },
            ),
            if (imageUrl != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: Text(l10n.removePhoto, style: const TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  onImageSelected(null);
                },
              ),
          ],
        ),
      ),
    );
  }
}
