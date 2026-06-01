import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/command_centre/providers/command_centre_providers.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/table_selection_overlay.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/table_action_button.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/send_action_button.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/receipt_action_button.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/cancel_action_button.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/transfer_action_button.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/more_action_button.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/widgets/settings_action_button.dart';

// ─── Design tokens ──────────────────────────────────────────────────────────
const _kBlue   = Color(0xFF1565C0);
const _kRed    = Color(0xFFD32F2F);
const _kBorder = Color(0xFFE0E0E0);
const _kIcon   = Color(0xFF616161);
const _kBg     = Color(0xFFFAFAFA);
const _kLabel  = Color(0xFF616161);
const _kDisabled = Color(0xFFBDBDBD);

// ─── Left Action Bar ─────────────────────────────────────────────────────────
class LeftActionBar extends ConsumerWidget {
  const LeftActionBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tableId  = ref.watch(currentTableIdProvider);
    final order    = tableId != null ? ref.watch(orderProvider)[tableId] : null;
    final hasTable = tableId != null;
    final hasPending = order?.hasPendingItems ?? false;
    final hasOrder   = order != null && order.items.isNotEmpty;

    return Container(
      width: 80,
      decoration: const BoxDecoration(
        color: _kBg,
        border: Border(right: BorderSide(color: _kBorder)),
      ),
      child: const Column(
        children: [
          SizedBox(height: 24),
          TableActionButton(),
          SendActionButton(),
          ReceiptActionButton(),
          CancelActionButton(),
          TransferActionButton(),
          MoreActionButton(),
          Spacer(),
          SettingsActionButton(),
          SizedBox(height: 16),
        ],
      ),
    );
  }
}
