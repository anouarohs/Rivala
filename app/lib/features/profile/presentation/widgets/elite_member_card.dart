import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/count_up.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';

/// v18.0.5 — Profile hero card.
///
/// Replaces the previous 3D tilt + holographic shimmer card. Linear /
/// Things3 / Stripe-grade minimalism: one glass tile, one avatar, one
/// wordmark, one division ribbon, three KPI tiles. No effects competing
/// for attention.
///
/// Reads consume balance / xp / division off the profile dynamic so the
/// card doubles as the "stats at a glance" surface — no need for a
/// secondary stats grid below.
class EliteMemberCardWidget extends ConsumerWidget {
  const EliteMemberCardWidget({
    required this.profile,
    super.key,
  });

  final dynamic profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final displayName = (profile?.displayName as String?) ?? 'RIVAL';
    final username = (profile?.username as String?) ?? '';
    final division = ((profile?.division as String?) ?? 'rookie').toLowerCase();
    final xp = (profile?.xp as num?)?.toInt() ?? 0;
    final globalRank = (profile?.globalRank as num?)?.toInt();
    final divisionColor = AppColors.divisionColor(division);

    final balanceAsync = ref.watch(watchCoinBalanceProvider);
    final coins = balanceAsync.valueOrNull ?? 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.surface3.withValues(alpha: 0.85),
            AppColors.surface2.withValues(alpha: 0.95),
          ],
        ),
        border: Border.all(
          color: divisionColor.withValues(alpha: 0.18),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: divisionColor.withValues(alpha: 0.08),
            blurRadius: 32,
            spreadRadius: -8,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RivalaAvatar(
                size: 56,
                avatarId: profile?.avatarId as String?,
                avatarUrl: profile?.avatarUrl as String?,
                division: division,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      displayName.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BrandTypography.display(
                        color: AppColors.foreground,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                        height: 1.05,
                      ),
                    ),
                    if (username.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        '@$username',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BrandTypography.mono(
                          color: AppColors.foregroundSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              _DivisionRibbon(division: division, color: divisionColor),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  label: 'profile.stats.coins'.tr(),
                  value: _compactNumber(coins),
                  accent: AppColors.warning,
                  numericValue: coins.toInt(),
                  numericFormatter: _compactNumber,
                ),
              ),
              _Divider(),
              Expanded(
                child: _MiniStat(
                  label: 'profile.stats.xp'.tr(),
                  value: _compactNumber(xp),
                  accent: AppColors.primary,
                  numericValue: xp,
                  numericFormatter: _compactNumber,
                ),
              ),
              _Divider(),
              Expanded(
                child: _MiniStat(
                  label: 'profile.stats.rank'.tr(),
                  value: globalRank == null ? '—' : '#$globalRank',
                  accent: divisionColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _compactNumber(num n) {
    if (n >= 1000000) {
      return '${(n / 1000000).toStringAsFixed(1)}M';
    }
    if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(1)}K';
    }
    return n.toInt().toString();
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: Colors.white.withValues(alpha: 0.06),
    );
  }
}

class _DivisionRibbon extends StatelessWidget {
  const _DivisionRibbon({required this.division, required this.color});
  final String division;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.34), width: 1),
      ),
      child: Text(
        'profile.division_names.$division'.tr().toUpperCase(),
        style: BrandTypography.mono(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.accent,
    this.numericValue,
    this.numericFormatter,
  });

  final String label;
  final String value;
  final Color accent;

  /// When provided, the value renders via [CountUp] (animated count-up)
  /// instead of a static [Text]. The string [value] is still used as the
  /// initial frame fallback and as the rendering reference for layout
  /// measuring during the first paint.
  final int? numericValue;
  final String Function(int)? numericFormatter;

  @override
  Widget build(BuildContext context) {
    final displayStyle = BrandTypography.display(
      color: AppColors.foreground,
      fontSize: 22,
      fontWeight: FontWeight.w900,
      letterSpacing: -0.5,
      height: 1.05,
    );

    final valueWidget = numericValue != null
        ? CountUp(
            value: numericValue!,
            style: displayStyle,
            formatter: numericFormatter,
          )
        : Text(value, style: displayStyle);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        valueWidget,
        const SizedBox(height: 4),
        Text(
          label.toUpperCase(),
          style: BrandTypography.mono(
            color: accent.withValues(alpha: 0.8),
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
      ],
    );
  }
}
