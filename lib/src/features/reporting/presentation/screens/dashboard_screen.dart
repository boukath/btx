import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/reporting/providers/transaction_provider.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todaySales = ref.watch(transactionProvider.notifier).getTotalSalesToday();
    final todayTrans = ref.watch(transactionProvider.notifier).getTodayTransactions();
    final topItems = ref.watch(transactionProvider.notifier).getTopSellingItems();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isPhone = constraints.maxWidth < 600;

        return SingleChildScrollView(
          padding: EdgeInsets.all(isPhone ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Performance Overview", 
                  style: TextStyle(
                    fontSize: isPhone ? 24 : 28, 
                    fontWeight: FontWeight.bold, 
                    color: AppTheme.textPrimary
                  )),
              SizedBox(height: isPhone ? 24 : 32),
              
              if (isPhone)
                Column(
                  children: [
                    _SummaryCard(title: 'DAILY SALES', value: '\\$${todaySales.toStringAsFixed(2)}', icon: Icons.insights_rounded, color: AppTheme.primaryBlue, isPhone: true),
                    const SizedBox(height: 12),
                    _SummaryCard(title: 'AVG TICKET', value: '\\$${(todayTrans.isEmpty ? 0 : todaySales / todayTrans.length).toStringAsFixed(2)}', icon: Icons.analytics_rounded, color: AppTheme.tertiaryGold, isPhone: true),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(child: _SummaryCard(title: 'DAILY SALES', value: '\\$${todaySales.toStringAsFixed(2)}', icon: Icons.insights_rounded, color: AppTheme.primaryBlue, isPhone: false)),
                    const SizedBox(width: 16),
                    Expanded(child: _SummaryCard(title: 'AVG TICKET', value: '\\$${(todayTrans.isEmpty ? 0 : todaySales / todayTrans.length).toStringAsFixed(2)}', icon: Icons.analytics_rounded, color: AppTheme.tertiaryGold, isPhone: false)),
                  ],
                ),
              
              SizedBox(height: isPhone ? 32 : 48),
              
              Text("Top Sellers", 
                  style: TextStyle(
                    fontSize: isPhone ? 18 : 20, 
                    fontWeight: FontWeight.bold, 
                    color: AppTheme.textPrimary
                  )),
              SizedBox(height: isPhone ? 16 : 20),
              
              _TopItemsWidget(topItems: topItems, isPhone: isPhone),
            ],
          ),
        );
      }
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool isPhone;

  const _SummaryCard({
    required this.title, 
    required this.value, 
    required this.icon, 
    required this.color,
    required this.isPhone,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isPhone ? 20 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isPhone ? 20 : 24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: isPhone ? 20 : 24),
          ),
          SizedBox(height: isPhone ? 16 : 24),
          Text(value, 
              style: TextStyle(
                fontSize: isPhone ? 24 : 28, 
                fontWeight: FontWeight.bold, 
                color: AppTheme.textPrimary
              )),
          Text(title, 
              style: TextStyle(
                fontSize: isPhone ? 10 : 11, 
                letterSpacing: 1, 
                fontWeight: FontWeight.bold, 
                color: AppTheme.textSecondary
              )),
        ],
      ),
    );
  }
}

class _TopItemsWidget extends StatelessWidget {
  final Map<String, int> topItems;
  final bool isPhone;
  const _TopItemsWidget({required this.topItems, required this.isPhone});

  @override
  Widget build(BuildContext context) {
    final sorted = topItems.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final max = sorted.isEmpty ? 1 : sorted.first.value;

    return Container(
      padding: EdgeInsets.all(isPhone ? 20 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isPhone ? 20 : 24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20)],
      ),
      child: Column(
        children: sorted.take(5).map((e) {
          final pct = e.value / max;
          return Padding(
            padding: const EdgeInsets.only(bottom: 20.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(e.key, style: TextStyle(fontWeight: FontWeight.bold, fontSize: isPhone ? 13 : 14)),
                    Text('${e.value}', style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                Stack(
                  children: [
                    Container(height: 8, decoration: BoxDecoration(color: AppTheme.backgroundLight, borderRadius: BorderRadius.circular(4))),
                    FractionallySizedBox(
                      widthFactor: pct,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [AppTheme.primaryBlue, AppTheme.primaryLight]),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
