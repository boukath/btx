import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:image_picker/image_picker.dart';

class ImageUtils {
  static Future<String?> pickAndSaveImage(int itemId) async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );

    if (image == null) return null;

    final bytes = await image.readAsBytes();
    img.Image? decodedImage = img.decodeImage(bytes);
    
    if (decodedImage == null) return null;

    // Resize if too large
    if (decodedImage.width > 800) {
      decodedImage = img.copyResize(decodedImage, width: 800);
    }

    final appDocDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory(p.join(appDocDir.path, 'menu_images'));
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final fileName = 'item_$itemId.jpg';
    final filePath = p.join(imagesDir.path, fileName);
    
    final encodedImage = img.encodeJpg(decodedImage, quality: 85);
    await File(filePath).writeAsBytes(encodedImage);

    return 'images/$fileName';
  }

  static Future<String> getLocalImagesPath() async {
    final appDocDir = await getApplicationDocumentsDirectory();
    return p.join(appDocDir.path, 'menu_images');
  }
}
