import 'package:easy_localization/easy_localization.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/services/sound_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/chat/data/chat_repository.dart';
import 'package:rivala/features/marketplace/data/marketplace_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/floating_reward_overlay.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

class MatchTradeDetailScreen extends ConsumerStatefulWidget {
  const MatchTradeDetailScreen({required this.match, super.key});
  final RivalaMatch match;

  @override
  ConsumerState<MatchTradeDetailScreen> createState() =>
      _MatchTradeDetailScreenState();
}

class _MatchTradeDetailScreenState
    extends ConsumerState<MatchTradeDetailScreen> {
  int _coinsToInvest = 100;
  String _targetOutcome = 'home';
  bool _isTrading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(analyticsServiceProvider).track(
        AnalyticsEvents.marketplaceTradeViewed,
        props: {'match_id': widget.match.id},
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final odds = widget.match.metadata?['odds'] as Map<String, dynamic>?;
    final currentPrice = _calculatePrice(odds?[_targetOutcome]);
    final balance = ref.watch(watchCoinBalanceProvider).valueOrNull ?? 0;
    final positionAsync = ref.watch(userPositionProvider(widget.match.id));

    return ArenaScaffold(
      showBackButton: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          'TRADER: ${context.getLocalizedHomeTeamName(widget.match).toUpperCase()}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: BrandTypography.display(
            fontWeight: FontWeight.w900,
            fontSize: 13,
            letterSpacing: 1,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // 1. Position Card (if exists)
            positionAsync.when(
              data: (pos) => pos != null
                  ? _ActivePositionCard(
                      position: pos, currentPrice: currentPrice)
                  : const SizedBox.shrink(),
              loading: () => const ShimmerCard(
                height: 100,
                margin: EdgeInsets.zero,
                borderRadius: 16,
              ),
              error: (_, __) => const SizedBox.shrink(),
            ),

            const SizedBox(height: 16),

            // 2. Chart / Price Visual
            _TradingChart(price: currentPrice, outcome: _targetOutcome),

            const SizedBox(height: 24),

            // 3. Selection
            Row(
              children: [
                _OutcomeTab(
                    label: 'match.side_home'.tr(),
                    outcome: 'home',
                    active: _targetOutcome == 'home',
                    onTap: () => setState(() => _targetOutcome = 'home')),
                _OutcomeTab(
                    label: 'match.side_draw'.tr(),
                    outcome: 'draw',
                    active: _targetOutcome == 'draw',
                    onTap: () => setState(() => _targetOutcome = 'draw')),
                _OutcomeTab(
                    label: 'match.side_away'.tr(),
                    outcome: 'away',
                    active: _targetOutcome == 'away',
                    onTap: () => setState(() => _targetOutcome = 'away')),
              ],
            ),

            const SizedBox(height: 24),

            // 4. Order Book (Social Depth)
            _OrderBook(matchId: widget.match.id),

            const SizedBox(height: 32),

            // 5. Order Form / Actions
            positionAsync.when(
              data: (pos) => pos != null
                  ? _SellActionBox(position: pos, onSell: _executeSell)
                  : _BuyActionBox(
                      balance: balance,
                      isTrading: _isTrading,
                      coinsToInvest: _coinsToInvest,
                      onInvestChanged: (v) =>
                          setState(() => _coinsToInvest = v),
                      onExecute: _executeTrade,
                    ),
              loading: () => const ShimmerCard(
                height: 200,
                margin: EdgeInsets.zero,
                borderRadius: 20,
              ),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  double _calculatePrice(dynamic odd) {
    if (odd == null) return 0;
    final val = double.tryParse(odd.toString()) ?? 1.0;
    return val == 0 ? 0.0 : 100 / val;
  }

  Future<void> _executeTrade() async {
    setState(() => _isTrading = true);
    try {
      final result = await ref.read(marketplaceRepositoryProvider).buyShares(
            matchId: widget.match.id,
            outcome: _targetOutcome,
            coins: _coinsToInvest,
          );

      if (mounted && result['success'] == true) {
        unawaited(ref.read(soundServiceProvider).playSuccess());
        FloatingRewardOverlay.show(context,
            amount: _coinsToInvest, type: RewardType.xp);
        ref.invalidate(userPositionProvider(widget.match.id));
        ref.invalidate(marketDepthProvider(widget.match.id));
        RivalaSnackbar.success(context, 'POSITION OPENED SUCCESSFULLY');
      }
    } on Exception catch (e) {
      if (mounted) RivalaSnackbar.error(context, 'Error: $e');
    } finally {
      if (mounted) setState(() => _isTrading = false);
    }
  }

  Future<void> _executeSell(String positionId) async {
    setState(() => _isTrading = true);
    try {
      final result = await ref
          .read(marketplaceRepositoryProvider)
          .sellShares(positionId: positionId);
      if (mounted && result['success'] == true) {
        unawaited(ref.read(soundServiceProvider).playSuccess());
        ref.invalidate(userPositionProvider(widget.match.id));
        ref.invalidate(marketDepthProvider(widget.match.id));
        ref.invalidate(tradeHistoryProvider);
        RivalaSnackbar.success(context, 'POSITION CLOSED • PROFIT BOOKED');
      }
    } on Exception catch (e) {
      if (mounted) RivalaSnackbar.error(context, 'Error: $e');
    } finally {
      if (mounted) setState(() => _isTrading = false);
    }
  }

  Future<void> _shareToChat(Map<String, dynamic> position) async {
    try {
      final repo = ref.read(chatRepositoryProvider);
      // Try to find match chat room, fallback to general
      var room = await repo.getRoomByScope('match:${widget.match.id}');
      room ??= await repo.getRoomByScope('general_fr');

      if (room == null) return;

      await ref.read(chatRoomNotifierProvider(room.id).notifier).sendMessage(
        'I am long on ${position['outcome'].toString().toUpperCase()} ! 🚀',
        type: 'shared_trade',
        metadata: {
          'match_id': widget.match.id,
          'match_title':
              '${context.getLocalizedHomeTeamName(widget.match)} vs '
              '${context.getLocalizedAwayTeamName(widget.match)}',
          'outcome': position['outcome'],
          'shares': position['shares_count'],
          'avg_price': position['avg_buy_price'],
        },
      );

      if (mounted) {
        RivalaSnackbar.success(
          context,
          'POSITION SHARED TO ${(room.nameFr ?? "ROOM").toUpperCase()}',
        );
      }
    } on Exception catch (e) {
      if (mounted) RivalaSnackbar.error(context, 'Share failed: $e');
    }
  }
}

class _BuyActionBox extends StatelessWidget {
  const _BuyActionBox(
      {required this.balance,
      required this.isTrading,
      required this.coinsToInvest,
      required this.onInvestChanged,
      required this.onExecute});
  final int balance;
  final bool isTrading;
  final int coinsToInvest;
  final ValueChanged<int> onInvestChanged;
  final VoidCallback onExecute;

  @override
  Widget build(BuildContext context) {
    return ArenaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('INVESTISSEMENT',
                  style: TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1)),
              Text('$coinsToInvest Ҝ',
                  style: BrandTypography.mono(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  )),
            ],
          ),
          Slider(
            value: coinsToInvest.toDouble(),
            min: 50,
            max: 5000,
            divisions: 100,
            activeColor: AppColors.primary,
            onChanged: (v) => onInvestChanged(v.toInt()),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed:
                  isTrading || balance < coinsToInvest ? null : onExecute,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: isTrading
                  ? const CircularProgressIndicator(color: Colors.black)
                  : const Text('OPEN LONG POSITION',
                      style: TextStyle(
                          fontWeight: FontWeight.w900, letterSpacing: 1)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SellActionBox extends StatelessWidget {
  const _SellActionBox({required this.position, required this.onSell});
  final Map<String, dynamic> position;
  final ValueChanged<String> onSell;

  @override
  Widget build(BuildContext context) {
    return ArenaCard(
      padding: const EdgeInsets.all(24),
      borderColor: Colors.red.withValues(alpha: 0.3),
      child: Column(
        children: [
          const Text('CLOSE POSITION TO REALIZE PnL',
              style: TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () => onSell(position['id'] as String),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('SELL & CLOSE POSITION',
                  style:
                      TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderBook extends ConsumerWidget {
  const _OrderBook({required this.matchId});
  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final depthAsync = ref.watch(marketDepthProvider(matchId));

    return ArenaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('ARENA MARKET DEPTH (SOCIAL)',
              style: TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 8,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1)),
          const SizedBox(height: 16),
          depthAsync.when(
            data: _depthBars,
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => const Text('Depth unavailable'),
          ),
        ],
      ),
    );
  }

  Widget _depthBars(List<Map<String, dynamic>> depth) {
    double totalShares = 0;
    for (final d in depth) {
      totalShares += double.tryParse(d['total_shares'].toString()) ?? 0;
    }

    if (totalShares == 0)
      return const Text('NO ACTIVE TRADES ON THIS MARKET',
          style: TextStyle(fontSize: 10, color: Colors.white24));

    return Column(
      children: depth.map((d) {
        final shares = double.tryParse(d['total_shares'].toString()) ?? 0;
        final pct = shares / totalShares;
        final outcome = d['outcome'].toString().toUpperCase();

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(outcome,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                  Text('${(pct * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: pct,
                backgroundColor: Colors.white10,
                color: AppColors.primary.withValues(alpha: 0.6),
                minHeight: 4,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _ActivePositionCard extends StatelessWidget {
  const _ActivePositionCard(
      {required this.position, required this.currentPrice});
  final Map<String, dynamic> position;
  final double currentPrice;

  @override
  Widget build(BuildContext context) {
    final avgPrice =
        double.tryParse(position['avg_buy_price'].toString()) ?? 1.0;
    final shares = double.tryParse(position['shares_count'].toString()) ?? 0.0;
    final currentValue = shares * currentPrice;
    final buyValue = shares * avgPrice;
    final pnl = currentValue - buyValue;
    final isProfit = pnl >= 0;

    return Column(
      children: [
        ArenaCard(
          borderColor: isProfit
              ? Colors.green.withValues(alpha: 0.5)
              : Colors.red.withValues(alpha: 0.5),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                      '${position['outcome'].toString().toUpperCase()} POSITION',
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, fontSize: 10)),
                  Text(
                    '${isProfit ? "+" : ""}${pnl.toStringAsFixed(0)} Ҝ',
                    style: BrandTypography.mono(
                      color: isProfit ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const Divider(height: 16, color: Colors.white10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _MiniStat(label: 'SHARES', value: shares.toStringAsFixed(2)),
                  _MiniStat(
                      label: 'BUY PRICE', value: avgPrice.toStringAsFixed(2)),
                  _MiniStat(
                      label: 'MARKET', value: currentPrice.toStringAsFixed(2)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => context
              .findAncestorStateOfType<_MatchTradeDetailScreenState>()
              ?._shareToChat(position),
          icon: const Icon(Icons.share, size: 14, color: AppColors.primary),
          label: const Text('SHARE TO ARENA CHAT',
              style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1)),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                const TextStyle(color: AppColors.mutedForeground, fontSize: 8)),
        Text(value,
            style: BrandTypography.mono(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            )),
      ],
    );
  }
}

class _OutcomeTab extends StatelessWidget {
  const _OutcomeTab(
      {required this.label,
      required this.outcome,
      required this.active,
      required this.onTap});
  final String label;
  final String outcome;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
                bottom: BorderSide(
                    color: active ? AppColors.primary : Colors.transparent,
                    width: 2)),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
                color: active ? Colors.white : Colors.white24,
                fontWeight: FontWeight.w900,
                fontSize: 11),
          ),
        ),
      ),
    );
  }
}

class _TradingChart extends StatelessWidget {
  const _TradingChart({required this.price, required this.outcome});
  final double price;
  final String outcome;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface2.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Stack(
        children: [
          // Simulated Wave using Animate (cinematic feel)
          Positioned.fill(
            child: Opacity(
              opacity: 0.1,
              child: const Icon(Icons.show_chart,
                      size: 200, color: AppColors.primary)
                  .animate(onPlay: (c) => c.repeat())
                  .shimmer(duration: 3.seconds),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'MARKET PRICE ($outcome)',
                  style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2),
                ),
                const SizedBox(height: 8),
                Text(
                  price.toStringAsFixed(2),
                  style: BrandTypography.mono(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -2,
                  ),
                ).animate(target: price).scale(
                    begin: const Offset(0.95, 0.95),
                    end: const Offset(1, 1),
                    duration: 200.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

extension StringExtension on String {
  String truncate(int length) {
    return (this.length <= length) ? this : '${substring(0, length)}...';
  }
}
