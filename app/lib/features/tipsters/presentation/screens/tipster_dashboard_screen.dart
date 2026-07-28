import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/tipsters/presentation/widgets/tipster_roi_panel.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';

/// S80.2 — Tipster ROI Dashboard.
///
/// Shows the tipster their monthly earnings breakdown:
/// - Kickback from followers (Notify + Priority)
/// - Daily/missions earnings
/// - Spend on amplification/stands
/// - Net monthly coins
///
/// This is the "proof" that being a tipster pays off.
class TipsterDashboardScreen extends ConsumerWidget {
  const TipsterDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(_tipsterDashboardProvider);

    return ArenaScaffold(
      showBackButton: true,
      body: SafeArea(
        child: dashboardAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (_, __) => Center(
            child: Text(
              'common.error_generic'.tr(),
              style: const TextStyle(color: AppColors.mutedForeground),
            ),
          ),
          data: (data) => _buildDashboard(context, data),
        ),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context, _DashboardData data) {
    final netMonthly = data.totalEarn - data.totalSpend;
    final netColor = netMonthly >= 0 ? AppColors.profit : AppColors.loss;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          // Header
          Text(
            'TIPSTER DASHBOARD',
            style: BrandTypography.display(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Ton ROI des 30 derniers jours',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.mutedForeground,
            ),
          ),
          const SizedBox(height: 24),

          // Net monthly card (hero)
          ArenaCard(
            level: ArenaCardLevel.heavy,
            glowColor: netColor.withValues(alpha: 0.15),
            borderColor: netColor.withValues(alpha: 0.3),
            child: Column(
              children: [
                Text(
                  'NET MENSUEL',
                  style: BrandTypography.mono(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.mutedForeground,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${netMonthly >= 0 ? '+' : ''}$netMonthly',
                  // S100 Scoreboard Numerals — hero net-monthly number.
                  style: BrandTypography.speed(
                    fontSize: 36,
                    color: netColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'coins (~\$${(netMonthly.abs() / 500).toStringAsFixed(1)} valeur)',
                  style: BrandTypography.mono(
                    fontSize: 11,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // v18.1.8 — ROI line chart panel (last 30 days winrate + ROI +
          // followers delta). Renders shimmer while loading, "no data yet"
          // copy when the daily snapshot cron hasn't fired for this tipster.
          const TipsterRoiPanel(),

          const SizedBox(height: 20),

          // EARN section
          Text(
            'REVENUS',
            style: BrandTypography.mono(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.profit,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          _EarnRow(
            label: 'Kickback Notify',
            detail: '${data.notifyFollowers} followers × 450',
            amount: data.kickbackNotify,
          ),
          _EarnRow(
            label: 'Kickback Priority',
            detail: '${data.priorityFollowers} followers × 1350',
            amount: data.kickbackPriority,
          ),
          _EarnRow(
            label: 'Daily + Missions',
            detail: '30 jours',
            amount: data.dailyMissions,
          ),
          const Divider(color: AppColors.border, height: 24),
          _EarnRow(
            label: 'TOTAL EARN',
            detail: '',
            amount: data.totalEarn,
            isBold: true,
          ),
          const SizedBox(height: 24),

          // SPEND section
          Text(
            'tipsters.dashboard.spend'.tr(),
            style: BrandTypography.mono(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.loss,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          _SpendRow(
            label: 'Amplifications',
            detail: '${data.amplifyCount} picks',
            amount: data.amplifySpend,
          ),
          _SpendRow(
            label: 'Stands',
            detail: '${data.standCount} bookings',
            amount: data.standSpend,
          ),
          _SpendRow(
            label: 'Pins chat',
            detail: '',
            amount: data.pinSpend,
          ),
          const Divider(color: AppColors.border, height: 24),
          _SpendRow(
            label: 'TOTAL SPEND',
            detail: '',
            amount: data.totalSpend,
            isBold: true,
          ),
          const SizedBox(height: 32),

          // Followers summary
          ArenaCard(
            level: ArenaCardLevel.subtle,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _StatBlock(
                  value: '${data.totalFollowers}',
                  label: 'tipsters.followers_label'.tr(),
                ),
                _StatBlock(
                  value: '${data.notifyFollowers}',
                  label: 'NOTIFY',
                  color: AppColors.primary,
                ),
                _StatBlock(
                  value: '${data.priorityFollowers}',
                  label: 'PRIORITY',
                  color: AppColors.warning,
                ),
              ],
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _EarnRow extends StatelessWidget {
  const _EarnRow({
    required this.label,
    required this.detail,
    required this.amount,
    this.isBold = false,
  });
  final String label;
  final String detail;
  final int amount;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: BrandTypography.display(
                    fontSize: 13,
                    fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                if (detail.isNotEmpty)
                  Text(
                    detail,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.mutedForeground,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            '+$amount',
            style: BrandTypography.mono(
              fontSize: isBold ? 16 : 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: AppColors.profit,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpendRow extends StatelessWidget {
  const _SpendRow({
    required this.label,
    required this.detail,
    required this.amount,
    this.isBold = false,
  });
  final String label;
  final String detail;
  final int amount;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: BrandTypography.display(
                    fontSize: 13,
                    fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                if (detail.isNotEmpty)
                  Text(
                    detail,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.mutedForeground,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            '-$amount',
            style: BrandTypography.mono(
              fontSize: isBold ? 16 : 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: AppColors.loss,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.value,
    required this.label,
    this.color = Colors.white,
  });
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          // S100 Scoreboard Numerals — follower-count KPIs.
          style: BrandTypography.speed(
            fontSize: 20,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: BrandTypography.mono(
            fontSize: 9,
            color: AppColors.mutedForeground,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

// ─── Data model + Provider ───────────────────────────────────────────────────

class _DashboardData {
  const _DashboardData({
    required this.totalFollowers,
    required this.notifyFollowers,
    required this.priorityFollowers,
    required this.kickbackNotify,
    required this.kickbackPriority,
    required this.dailyMissions,
    required this.totalEarn,
    required this.amplifyCount,
    required this.amplifySpend,
    required this.standCount,
    required this.standSpend,
    required this.pinSpend,
    required this.totalSpend,
  });

  final int totalFollowers;
  final int notifyFollowers;
  final int priorityFollowers;
  final int kickbackNotify;
  final int kickbackPriority;
  final int dailyMissions;
  final int totalEarn;
  final int amplifyCount;
  final int amplifySpend;
  final int standCount;
  final int standSpend;
  final int pinSpend;
  final int totalSpend;
}

final _tipsterDashboardProvider =
    FutureProvider.autoDispose<_DashboardData>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  final userId = supabase.auth.currentUser?.id;
  if (userId == null) {
    return const _DashboardData(
      totalFollowers: 0,
      notifyFollowers: 0,
      priorityFollowers: 0,
      kickbackNotify: 0,
      kickbackPriority: 0,
      dailyMissions: 0,
      totalEarn: 0,
      amplifyCount: 0,
      amplifySpend: 0,
      standCount: 0,
      standSpend: 0,
      pinSpend: 0,
      totalSpend: 0,
    );
  }

  // Fetch coin_transactions for last 30 days
  final thirtyDaysAgo =
      DateTime.now().subtract(const Duration(days: 30)).toIso8601String();

  final transactions = await supabase
      .from('coin_transactions')
      .select('amount, reason, metadata')
      .eq('user_id', userId)
      .gte('created_at', thirtyDaysAgo);

  final txList = (transactions as List<dynamic>)
      .map((r) => r as Map<String, dynamic>)
      .toList();

  // Compute earn/spend breakdown
  int kickbackNotify = 0;
  int kickbackPriority = 0;
  int dailyMissions = 0;
  int amplifySpend = 0;
  int amplifyCount = 0;
  int standSpend = 0;
  int standCount = 0;
  int pinSpend = 0;

  for (final tx in txList) {
    final amount = (tx['amount'] as num?)?.toInt() ?? 0;
    final reason = tx['reason'] as String? ?? '';
    final metadata = tx['metadata'] as Map<String, dynamic>?;

    if (amount > 0) {
      // Earn
      if (reason == 'follow_kickback') {
        final tier = metadata?['tier'] as String?;
        if (tier == 'priority') {
          kickbackPriority += amount;
        } else {
          kickbackNotify += amount;
        }
      } else {
        dailyMissions += amount;
      }
    } else {
      // Spend
      final absAmount = amount.abs();
      if (reason == 'cosmetic_purchase') {
        final type = metadata?['type'] as String?;
        if (type == 'amplification') {
          amplifySpend += absAmount;
          amplifyCount++;
        } else if (type == 'stand_booking') {
          standSpend += absAmount;
          standCount++;
        } else if (type == 'pin') {
          pinSpend += absAmount;
        }
      }
    }
  }

  // Estimate followers from kickback amounts
  final notifyFollowers =
      kickbackNotify > 0 ? (kickbackNotify / 450).round() : 0;
  final priorityFollowers =
      kickbackPriority > 0 ? (kickbackPriority / 1350).round() : 0;
  final totalFollowers = notifyFollowers + priorityFollowers;

  final totalEarn = kickbackNotify + kickbackPriority + dailyMissions;
  final totalSpend = amplifySpend + standSpend + pinSpend;

  return _DashboardData(
    totalFollowers: totalFollowers,
    notifyFollowers: notifyFollowers,
    priorityFollowers: priorityFollowers,
    kickbackNotify: kickbackNotify,
    kickbackPriority: kickbackPriority,
    dailyMissions: dailyMissions,
    totalEarn: totalEarn,
    amplifyCount: amplifyCount,
    amplifySpend: amplifySpend,
    standCount: standCount,
    standSpend: standSpend,
    pinSpend: pinSpend,
    totalSpend: totalSpend,
  );
});
