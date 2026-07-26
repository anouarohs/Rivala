import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/marketplace/data/marketplace_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';

class TradingHistoryScreen extends ConsumerWidget {
  const TradingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(tradeHistoryProvider);

    return ArenaScaffold(
      showBackButton: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          'TRADING HISTORY',
          style: BrandTypography.display(
            fontWeight: FontWeight.w900,
            fontSize: 16,
            letterSpacing: 2,
          ),
        ),
      ),
      body: historyAsync.when(
        data: (history) => history.isEmpty
            ? EmptyStateWidget(
                icon: Icons.swap_horiz_rounded,
                title: 'marketplace.history_empty_title'.tr(),
                subtitle: 'marketplace.history_empty_subtitle'.tr(),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(24),
                itemCount: history.length,
                itemBuilder: (context, index) {
                  final trade = history[index];
                  return _TradeHistoryItem(trade: trade)
                      .animate()
                      .fadeIn(delay: (index * 50).ms)
                      .slideY(begin: 0.1, end: 0);
                },
              ),
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (err, _) => Center(
            child: Text('Error: $err',
                style: const TextStyle(color: Colors.white))),
      ),
    );
  }
}

class _TradeHistoryItem extends StatelessWidget {
  const _TradeHistoryItem({required this.trade});
  final Map<String, dynamic> trade;

  @override
  Widget build(BuildContext context) {
    final match = (trade['matches'] as Map<String, dynamic>?) ?? {};
    final buyPrice =
        double.tryParse(trade['avg_buy_price']?.toString() ?? '0') ?? 0;
    final sellPrice =
        double.tryParse(trade['closing_price']?.toString() ?? '0') ?? 0;
    final shares =
        double.tryParse(trade['shares_count']?.toString() ?? '0') ?? 0;

    final pnl = (sellPrice - buyPrice) * shares;
    final isProfit = pnl >= 0;
    final date = DateTime.tryParse(trade['closed_at']?.toString() ?? '') ??
        DateTime.now();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: ArenaCard(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      // S118 (F8) — was reading only the base column, which is
                      // whatever locale the ETL happened to write first. Both
                      // helpers fall back to that base when localized columns
                      // are absent.
                      '${context.getLocalizedName(match, 'home_team_name')} '
                          'vs '
                          '${context.getLocalizedName(match, 'away_team_name')}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${trade['outcome']?.toString().toUpperCase() ?? 'N/A'} • ${DateFormat('dd MMM HH:mm').format(date)}',
                      style: const TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 8,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: (isProfit ? Colors.green : Colors.red)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: (isProfit ? Colors.green : Colors.red)
                            .withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    '${isProfit ? "+" : ""}${pnl.toStringAsFixed(0)} Ҝ',
                    style: BrandTypography.mono(
                      color: isProfit ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24, color: Colors.white10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _HistoryStat(label: 'trade.shares'.tr(), value: shares.toStringAsFixed(1)),
                _HistoryStat(label: 'trade.buy'.tr(), value: buyPrice.toStringAsFixed(1)),
                _HistoryStat(
                    label: 'trade.sell'.tr(), value: sellPrice.toStringAsFixed(1)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryStat extends StatelessWidget {
  const _HistoryStat({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style:
                const TextStyle(color: AppColors.mutedForeground, fontSize: 8)),
        Text(value,
            style: BrandTypography.mono(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            )),
      ],
    );
  }
}
