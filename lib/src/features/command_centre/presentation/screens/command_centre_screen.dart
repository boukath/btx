import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/command_centre/providers/command_centre_providers.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/left_action_bar.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/menu_panel.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/ticket_panel.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/fullscreen_toggle_button.dart';

class CommandCentreScreen extends ConsumerStatefulWidget {
  final int? initialTableId;

  const CommandCentreScreen({super.key, this.initialTableId});

  @override
  ConsumerState<CommandCentreScreen> createState() => _CommandCentreScreenState();
}

class _CommandCentreScreenState extends ConsumerState<CommandCentreScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.initialTableId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(currentTableIdProvider.notifier).state = widget.initialTableId;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOffline = !ref.watch(connectionProvider).isConnected;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(children: [
          LayoutBuilder(builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 1000;

            if (isWide) {
              // ── Three-zone layout (primary target: 4K landscape) ──────────
              return Row(children: [
                // Zone 1 – Left Action Bar (fixed 80px)
                const LeftActionBar(),
                // Zone 2 – Center Menu (flex)
                Expanded(
                  child: Stack(
                    children: [
                      const MenuPanel(),
                      const Positioned(
                        top: 16,
                        right: 16,
                        child: FullscreenToggleButton(),
                      ),
                    ],
                  ),
                ),
                // Zone 3 – Right Ticket Panel (fixed 380px, capped at 400px)
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 340, maxWidth: 400),
                  child: const TicketPanel(),
                ),
              ]);
            } else {
              // ── Narrow layout (fallback) ───────────────────────────────────
              return Column(children: [
                Expanded(
                  child: Stack(
                    children: [
                      const MenuPanel(),
                      const Positioned(
                        top: 16,
                        right: 16,
                        child: FullscreenToggleButton(),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: constraints.maxHeight * 0.42,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 16, offset: Offset(0, -4))],
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    child: const TicketPanel(),
                  ),
                ),
              ]);
            }
          }),

          // ── Offline banner ─────────────────────────────────────────────────
          if (isOffline)
            Positioned(
              top: 0, left: 80, right: 0, // start after the left bar
              child: Container(
                color: Colors.amber,
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: const Center(
                  child: Text(
                    "Mode hors-ligne – les actions seront synchronisées dès la reconnexion",
                    style: TextStyle(
                      color: Colors.black87, fontSize: 12,
                      fontWeight: FontWeight.bold, fontFamily: 'Outfit',
                    ),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}
