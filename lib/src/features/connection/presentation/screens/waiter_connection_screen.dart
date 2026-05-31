import 'dart:io'; // Added for Platform checks
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class WaiterConnectionScreen extends ConsumerStatefulWidget {
  const WaiterConnectionScreen({super.key});

  @override
  ConsumerState<WaiterConnectionScreen> createState() => _WaiterConnectionScreenState();
}

class _WaiterConnectionScreenState extends ConsumerState<WaiterConnectionScreen> with SingleTickerProviderStateMixin {
  final _ipController = TextEditingController();
  final _portController = TextEditingController(text: '8080');
  bool _isConnecting = false;
  late AnimationController _loadingController;

  @override
  void initState() {
    super.initState();
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ipController.dispose();
    _portController.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final connection = ref.watch(connectionProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
            builder: (context, constraints) {
              final isPhone = constraints.maxWidth < 600;
              final padding = isPhone ? 24.0 : 40.0;

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: padding, vertical: isPhone ? 40 : 60),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          height: isPhone ? 80 : 100,
                          width: isPhone ? 80 : 100,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.restaurant_menu_rounded, size: isPhone ? 40 : 50, color: AppTheme.primaryBlue),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          l10n.connectionTitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: isPhone ? 24 : 28, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Enter the server details to start taking orders.',
                          style: TextStyle(fontSize: isPhone ? 14 : 16, color: AppTheme.textSecondary),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 48),

                        if (connection.connectionError != null)
                          Container(
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.only(bottom: 32),
                            decoration: BoxDecoration(
                              color: AppTheme.secondaryRed.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppTheme.secondaryRed.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline_rounded, color: AppTheme.secondaryRed),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    l10n.connectionFailed,
                                    style: const TextStyle(color: AppTheme.secondaryRed, fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        TextField(
                          controller: _ipController,
                          style: TextStyle(fontSize: isPhone ? 16 : 18),
                          decoration: InputDecoration(
                            labelText: 'Server IP Address',
                            hintText: 'e.g. 192.168.1.10',
                            prefixIcon: const Icon(Icons.lan_rounded),
                            contentPadding: const EdgeInsets.all(20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          controller: _portController,
                          style: TextStyle(fontSize: isPhone ? 16 : 18),
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Port',
                            prefixIcon: const Icon(Icons.settings_input_component_rounded),
                            contentPadding: const EdgeInsets.all(20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                        const SizedBox(height: 48),

                        SizedBox(
                          width: double.infinity,
                          height: 64,
                          child: ElevatedButton(
                            onPressed: _isConnecting ? null : _handleConnect,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryBlue,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              elevation: 0,
                            ),
                            child: _isConnecting
                                ? FadeTransition(
                              opacity: _loadingController,
                              child: Text(l10n.connecting.toUpperCase(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                            )
                                : Text(l10n.connect.toUpperCase(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextButton(
                              onPressed: () => _showHelpDialog(l10n),
                              child: Text(l10n.help, style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 16),
                            TextButton(
                              onPressed: () {},
                              child: Text(l10n.demoMode, style: const TextStyle(color: AppTheme.textSecondary)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
        ),
      ),
    );
  }

  void _showHelpDialog(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.help),
        content: Text(l10n.connectionHelp),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.ok.toUpperCase())),
        ],
      ),
    );
  }

  void _handleConnect() async {
    setState(() => _isConnecting = true);

    final ip = _ipController.text;
    final port = int.tryParse(_portController.text) ?? 8080;

    final success = await ref.read(connectionProvider.notifier).connectToServer(
      ip,
      port,
    );

    if (mounted) {
      setState(() => _isConnecting = false);

      if (success) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('server_ip', ip);
        await prefs.setInt('server_port', port);

        // ONLY start the background service if running on a mobile device
        if (Platform.isAndroid || Platform.isIOS) {
          FlutterBackgroundService().startService();
        }

        context.go('/waiter-main');
      }
    }
  }
}