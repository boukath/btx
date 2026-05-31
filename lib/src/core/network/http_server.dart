import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class CustomerWebServer {
  HttpServer? _server;
  final String webBuildPath;

  CustomerWebServer({required this.webBuildPath});

  Future<void> start(int port) async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final menuImagesPath = p.join(appDocDir.path, 'menu_images');

    try {
      _server = await HttpServer.bind(InternetAddress.anyIPv4, port);
      debugPrint('Customer Web Server started on port $port');

      _server!.listen((HttpRequest request) async {
        // Add CORS headers
        request.response.headers.add('Access-Control-Allow-Origin', '*');
        request.response.headers.add('Access-Control-Allow-Methods', 'GET, OPTIONS');
        request.response.headers.add('Access-Control-Allow-Headers', 'Origin, X-Requested-With, Content-Type, Accept');

        if (request.method == 'OPTIONS') {
          request.response.statusCode = HttpStatus.ok;
          await request.response.close();
          return;
        }

        String path = request.uri.path;
        
        // Handle static images
        if (path.startsWith('/images/')) {
          final fileName = path.replaceFirst('/images/', '');
          final File imageFile = File(p.join(menuImagesPath, fileName));
          
          if (await imageFile.exists()) {
            request.response.headers.contentType = _getContentType(path);
            await imageFile.openRead().pipe(request.response);
            return;
          }
        }

        if (path == '/') {
          path = '/index.html';
        }

        final File file = File(p.join(webBuildPath, path.startsWith('/') ? path.substring(1) : path));

        if (await file.exists()) {
          final contentType = _getContentType(path);
          request.response.headers.contentType = contentType;
          await file.openRead().pipe(request.response);
        } else {
          // Fallback to index.html for Flutter Web routing
          final File indexFile = File(p.join(webBuildPath, 'index.html'));
          if (await indexFile.exists()) {
            request.response.headers.contentType = ContentType.html;
            await indexFile.openRead().pipe(request.response);
          } else {
            request.response.statusCode = HttpStatus.notFound;
            request.response.write('Not Found');
            await request.response.close();
          }
        }
      });
    } catch (e) {
      debugPrint('Error starting customer web server: $e');
    }
  }

  ContentType _getContentType(String path) {
    if (path.endsWith('.html')) return ContentType.html;
    if (path.endsWith('.js')) return ContentType('application', 'javascript');
    if (path.endsWith('.css')) return ContentType('text', 'css');
    if (path.endsWith('.png')) return ContentType('image', 'png');
    if (path.endsWith('.jpg') || path.endsWith('.jpeg')) return ContentType('image', 'jpeg');
    if (path.endsWith('.json')) return ContentType.json;
    if (path.endsWith('.wasm')) return ContentType('application', 'wasm');
    return ContentType.binary;
  }

  Future<void> stop() async {
    await _server?.close();
    _server = null;
  }
}
