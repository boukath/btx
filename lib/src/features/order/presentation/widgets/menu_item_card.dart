import 'package:flutter/material.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/order/providers/order_provider.dart';
import 'package:boitex_pos/src/features/order/presentation/widgets/modifier_dialog.dart';
import 'package:boitex_pos/src/features/order/models/order.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/src/core/network/sync_service.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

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
    return LayoutBuilder(
      builder: (context, constraints) {
        final isPhone = MediaQuery.of(context).size.width < 600;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(isPhone ? 20 : 24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: Colors.black12),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(isPhone ? 20 : 24),
              onTap: () {
                if (item.modifierGroups.isEmpty) {
                  SyncService.addItemToOrder(
                    ref, tableId, item, Course.main
                  );
                  ScaffoldMessenger.of(context).clearSnackBars();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.success),
                      backgroundColor: AppTheme.primaryBlue,
                      duration: const Duration(seconds: 1),
                    ),
                  );
                } else {
                  ModifierDialog.show(context, item, (choices, course, notes) {
                    SyncService.addItemToOrder(
                      ref, tableId, item, course, choices: choices, notes: notes
                    );
                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.success),
                        backgroundColor: AppTheme.primaryBlue,
                      ),
                    );
                  });
                }
              },
              child: Padding(
                padding: EdgeInsets.all(isPhone ? 12.0 : 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        height: isPhone ? 40 : 50,
                        width: isPhone ? 40 : 50,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryBlue.withValues(alpha: 0.05),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.restaurant_rounded, 
                          color: AppTheme.primaryBlue, 
                          size: isPhone ? 20 : 24
                        ),
                      ),
                    ),
                    SizedBox(height: isPhone ? 8 : 12),
                    Expanded(
                      child: Text(
                        item.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold, 
                          fontSize: isPhone ? 13 : 14, 
                          color: AppTheme.textPrimary
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          CurrencyFormatter.format(item.price),
                          style: TextStyle(
                            color: AppTheme.primaryBlue, 
                            fontWeight: FontWeight.bold,
                            fontSize: isPhone ? 12 : 14
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: AppTheme.primaryBlue, shape: BoxShape.circle),
                          child: Icon(
                            Icons.add_rounded, 
                            color: Colors.white, 
                            size: isPhone ? 16 : 18
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }
    );
  }
}
