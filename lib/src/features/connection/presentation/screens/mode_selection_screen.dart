import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class ModeSelectionScreen extends ConsumerStatefulWidget {
  const ModeSelectionScreen({super.key});

  @override
  ConsumerState<ModeSelectionScreen> createState() => _ModeSelectionScreenState();
}

class _ModeSelectionScreenState extends ConsumerState<ModeSelectionScreen> {
  final _portController = TextEditingController(text: '8080');
  final _ipController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final conn = ref.watch(connectionProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: Center(
        // Added SingleChildScrollView here to prevent keyboard overflow
        child: SingleChildScrollView(
          child: Container(
            width: 450,
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 40)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.point_of_sale_rounded, size: 80, color: AppTheme.primaryBlue),
                const SizedBox(height: 24),
                Text(l10n.appName.toUpperCase(), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 2)),
                const Text('Unified Restaurant Management', style: TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 48),

                if (conn.mode == null) ...[
                  _buildModeButton(
                    title: l10n.mainPos.toUpperCase(),
                    subtitle: 'This terminal will host the database',
                    icon: Icons.storage_rounded,
                    color: AppTheme.primaryBlue,
                    onTap: () => _showStartServerDialog(l10n),
                  ),
                  const SizedBox(height: 16),
                  _buildModeButton(
                    title: l10n.commandePos.toUpperCase(),
                    subtitle: 'Connect to a Main POS terminal',
                    icon: Icons.tablet_android_rounded,
                    color: AppTheme.secondaryRed,
                    onTap: () => ref.read(connectionProvider.notifier).setClientMode(),
                  ),
                ] else if (conn.mode == PosMode.client) ...[
                  TextField(
                    controller: _ipController,
                    decoration: const InputDecoration(labelText: 'Server IP Address', hintText: '192.168.1.x'),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _portController,
                    decoration: const InputDecoration(labelText: 'Server Port'),
                  ),
                  const SizedBox(height: 24),
                  if (conn.connectionError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(l10n.connectionFailed, style: const TextStyle(color: Colors.red, fontSize: 12)),
                    ),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () async {
                        final success = await ref.read(connectionProvider.notifier).connectToServer(
                            _ipController.text,
                            int.parse(_portController.text)
                        );
                        if (success) context.go('/main');
                      },
                      child: Text(l10n.connect.toUpperCase()),
                    ),
                  ),
                  TextButton(
                    onPressed: () => ref.read(connectionProvider.notifier).disconnect(),
                    child: Text(l10n.cancel.toUpperCase()),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModeButton({required String title, required String subtitle, required IconData icon, required Color color, required VoidCallback onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: AppTheme.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  void _showStartServerDialog(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.startServer),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _portController,
              decoration: const InputDecoration(labelText: 'WebSocket Port (Default 8080)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            const Text(
              'Customer Web Server will start automatically on port 8081.',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel.toUpperCase())),
          FilledButton(
            onPressed: () {
              ref.read(connectionProvider.notifier).startServer(int.parse(_portController.text));
              Navigator.pop(context);
              context.go('/main');
            },
            child: Text(l10n.startServer.toUpperCase()),
          ),
        ],
      ),
    );
  }
}