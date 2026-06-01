import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';

// ─── Design tokens ──────────────────────────────────────────────────────────
const _kButtonColor = Color(0xFF1565C0);

/// A floating circular button (40×40dp, blue, white icon) that toggles
/// full‑screen immersive mode on the current platform.
///
/// - **Android**: Uses `SystemChrome.setEnabledSystemUIMode` with
///   `immersiveSticky` / `edgeToEdge`.
/// - **Windows**: Uses `window_manager` to toggle the window's full-screen
///   state (hides title bar and window chrome).
/// - **Web / other**: No-op (logged to console).
///
/// The button icon switches between `Icons.fullscreen` (normal) and
/// `Icons.fullscreen_exit` (full-screen).  State is ephemeral – it does
/// **not** survive app restarts.
class FullscreenToggleButton extends StatefulWidget {
  const FullscreenToggleButton({super.key});

  @override
  State<FullscreenToggleButton> createState() => _FullscreenToggleButtonState();
}

class _FullscreenToggleButtonState extends State<FullscreenToggleButton> {
  bool _isFullscreen = false;

  Future<void> _toggleFullscreen() async {
    final entering = !_isFullscreen;

    try {
      if (kIsWeb) {
        // Web platform – no native fullscreen API available.
        debugPrint('[FullscreenToggle] Web platform – fullscreen not supported');
        return;
      }

      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        // ── Desktop: use window_manager ────────────────────────────────
        await windowManager.ensureInitialized();
        await windowManager.setFullScreen(entering);
      } else {
        // ── Mobile (Android / iOS): use SystemChrome ──────────────────
        if (entering) {
          await SystemChrome.setEnabledSystemUIMode(
            SystemUiMode.immersiveSticky,
            overlays: [],
          );
        } else {
          await SystemChrome.setEnabledSystemUIMode(
            SystemUiMode.edgeToEdge,
            overlays: SystemUiOverlay.values,
          );
        }
      }

      setState(() => _isFullscreen = entering);
    } catch (e, st) {
      debugPrint('[FullscreenToggle] Error toggling fullscreen: $e\n$st');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: FloatingActionButton(
        heroTag: 'fullscreen_toggle', // avoid Hero conflicts
        mini: true,
        backgroundColor: _kButtonColor,
        elevation: 4,
        onPressed: _toggleFullscreen,
        child: Icon(
          _isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen,
          color: Colors.white,
          size: 22,
        ),
      ),
    );
  }
}
