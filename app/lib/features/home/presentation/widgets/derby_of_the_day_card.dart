import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/home/data/derby_repository.dart';
import 'package:rivala/features/home/data/matches_repository.dart';
import 'package:rivala/features/predict/presentation/widgets/prediction_sheet.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

/// v18.3.1 — Derby of the Day combo card (flagship #1).
///
/// The daily ACTIVE skill habit anchor (Hamster-Kombat-style 24h
/// exclusivity, S89 §1.2). Surfaces the server-selected marquee match
/// and lets the user lock a 1X2 combo pick before kickoff for a bonus.
///
/// States:
///   - no derby today → hidden (SizedBox.shrink)
///   - window open, not entered → 1X2 picker
///   - window open, entered → "locked" confirmation + change hint
///   - window closed (kickoff passed), pending settle → "awaiting result"
///   - settled correct → celebration + bonus shown
///   - settled wrong → "next time" copy
class DerbyOfTheDayCard extends ConsumerWidget {
  const DerbyOfTheDayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comboAsync = ref.watch(myDerbyComboProvider);
    final combo = comboAsync.valueOrNull;

    if (combo == null || !combo.hasDerby) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: ArenaCard(
        level: ArenaCardLevel.heavy,
        glowColor: AppColors.warning.withValues(alpha: 0.14),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(combo: combo),
            const SizedBox(height: 12),
            if (combo.matchId != null) _MatchLine(matchId: combo.matchId!),
            const SizedBox(height: 14),
            _ComboBody(combo: combo),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 320.ms).slideY(
          begin: 0.05,
          end: 0,
          duration: 320.ms,
          curve: Curves.easeOutCubic,
        );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.combo});
  final DerbyCombo combo;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.local_fire_department,
            color: AppColors.warning, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'home.derby.title'.tr(),
            style: BrandTypography.mono(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: AppColors.warning,
              letterSpacing: 1.2,
            ),
          ),
        ),
        // v18.3.3 — streak escalator chip (consecutive correct combos).
        if (combo.currentStreak >= 2) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            margin: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              color: AppColors.profit.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'home.derby.streak_chip'.tr(
                namedArgs: {
                  'count': '${combo.currentStreak}',
                  'mult': combo.streakMultiplierLabel,
                },
              ),
              style: BrandTypography.mono(
                fontSize: 9,
                fontWeight: FontWeight.w900,
                color: AppColors.profit,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ],
        // 24h exclusivity chip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'home.derby.daily_chip'.tr(),
            style: BrandTypography.mono(
              fontSize: 9,
              fontWeight: FontWeight.w900,
              color: AppColors.warning,
              letterSpacing: 0.8,
            ),
          ),
        ),
      ],
    );
  }
}

class _MatchLine extends ConsumerWidget {
  const _MatchLine({required this.matchId});
  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchAsync = ref.watch(matchByIdProvider(matchId));
    final match = matchAsync.valueOrNull;
    if (match == null) {
      return Text(
        'home.derby.loading'.tr(),
        style: const TextStyle(
          color: AppColors.mutedForeground,
          fontSize: 13,
        ),
      );
    }
    final home = context.getLocalizedHomeTeamName(match);
    final away = context.getLocalizedAwayTeamName(match);
    return Row(
      children: [
        Expanded(
          child: Text(
            home.toUpperCase(),
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: BrandTypography.display(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: AppColors.foreground,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            'VS',
            style: BrandTypography.mono(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: AppColors.warning,
            ),
          ),
        ),
        Expanded(
          child: Text(
            away.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: BrandTypography.display(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: AppColors.foreground,
            ),
          ),
        ),
      ],
    );
  }
}

class _ComboBody extends ConsumerStatefulWidget {
  const _ComboBody({required this.combo});
  final DerbyCombo combo;

  @override
  ConsumerState<_ComboBody> createState() => _ComboBodyState();
}

class _ComboBodyState extends ConsumerState<_ComboBody> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final combo = widget.combo;

    // Settled states.
    if (combo.isSettled) {
      if (combo.isCorrect == true) {
        return _ResultBanner(
          icon: Icons.celebration,
          color: AppColors.profit,
          text: 'home.derby.won'.tr(
            namedArgs: {'coins': '${combo.bonusCoins}'},
          ),
        );
      }
      return _ResultBanner(
        icon: Icons.sentiment_dissatisfied,
        color: AppColors.mutedForeground,
        text: 'home.derby.lost'.tr(),
      );
    }

    // Window closed, awaiting result.
    if (!combo.windowOpen) {
      if (combo.entered) {
        return _ResultBanner(
          icon: Icons.hourglass_bottom,
          color: AppColors.primary,
          text: 'home.derby.awaiting'.tr(),
        );
      }
      return _ResultBanner(
        icon: Icons.lock_clock,
        color: AppColors.mutedForeground,
        text: 'home.derby.closed'.tr(),
      );
    }

    // Window open — 1X2 picker.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          combo.entered
              ? 'home.derby.locked_hint'.tr()
              : 'home.derby.pick_hint'.tr(),
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 12,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _PickButton(
              label: 'home.derby.pick_home'.tr(),
              pick: 'home',
              selected: combo.myPick == 'home',
              busy: _busy,
              onTap: () => _submit('home'),
            ),
            const SizedBox(width: 8),
            _PickButton(
              label: 'home.derby.pick_draw'.tr(),
              pick: 'draw',
              selected: combo.myPick == 'draw',
              busy: _busy,
              onTap: () => _submit('draw'),
            ),
            const SizedBox(width: 8),
            _PickButton(
              label: 'home.derby.pick_away'.tr(),
              pick: 'away',
              selected: combo.myPick == 'away',
              busy: _busy,
              onTap: () => _submit('away'),
            ),
          ],
        ),
        // v18.3.1 — "stake it for real" path: once a free combo pick is
        // locked, one tap escalates it into a real staked prediction via
        // the prediction sheet pre-filled with the same 1X2 side. Connects
        // the daily-habit flagship to the core monetized prediction loop.
        if (combo.entered && combo.myPick != null) ...[
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => _stakeForReal(combo.myPick!),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.bolt, size: 14, color: AppColors.primary),
                const SizedBox(width: 6),
                Text(
                  'home.derby.stake_cta'.tr(),
                  style: BrandTypography.mono(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
          // v18.3.8 — DOUBLE-DOWN sink (S91 fair-economy): spend coins to 2×
          // the reward on a correct pick. The cost is the sink; the 2× pays
          // only if correct. Armed → confirmation chip instead of the button.
          const SizedBox(height: 10),
          if (combo.doubledDown)
            const _DoubleDownChip()
          else
            _DoubleDownButton(
              cost: combo.doubleDownCost,
              busy: _busy,
              onTap: _doubleDown,
            ),
        ],
      ],
    );
  }

  Future<void> _stakeForReal(String side) async {
    final matchId = widget.combo.matchId;
    if (matchId == null) return;
    final match = ref.read(matchByIdProvider(matchId)).valueOrNull;
    if (match == null) {
      RivalaSnackbar.warning(context, 'home.derby.loading'.tr());
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    await showPredictionSheet(
      context,
      match: match,
      initialPickType: '1x2',
      initialSide: side,
    );
  }

  Future<void> _submit(String pick) async {
    if (_busy) return;
    setState(() => _busy = true);
    unawaited(HapticFeedback.selectionClick());

    final result = await ref.read(derbyRepositoryProvider).enterCombo(pick);
    if (!mounted) return;

    result.match(
      (failure) {
        unawaited(HapticFeedback.lightImpact());
        RivalaSnackbar.error(context, 'home.derby.error'.tr());
      },
      (_) {
        unawaited(HapticFeedback.mediumImpact());
        ref.invalidate(myDerbyComboProvider);
        RivalaSnackbar.success(context, 'home.derby.locked_toast'.tr());
      },
    );
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _doubleDown() async {
    if (_busy) return;
    final cost = widget.combo.doubleDownCost;
    // Spending coins → confirm to prevent fat-finger loss.
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface2,
        title: Text(
          'home.derby.dd_confirm_title'.tr(),
          style: const TextStyle(color: AppColors.warning),
        ),
        content: Text(
          'home.derby.dd_confirm_body'.tr(namedArgs: {'cost': '$cost'}),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('home.derby.dd_cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('home.derby.dd_confirm_cta'.tr()),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    unawaited(HapticFeedback.mediumImpact());
    final result = await ref.read(derbyRepositoryProvider).doubleDown();
    if (!mounted) return;
    result.match(
      (failure) {
        unawaited(HapticFeedback.lightImpact());
        RivalaSnackbar.error(context, 'home.derby.dd_error'.tr());
      },
      (_) {
        unawaited(HapticFeedback.heavyImpact());
        ref.invalidate(myDerbyComboProvider);
        RivalaSnackbar.success(context, 'home.derby.dd_success'.tr());
      },
    );
    if (mounted) setState(() => _busy = false);
  }
}

class _PickButton extends StatelessWidget {
  const _PickButton({
    required this.label,
    required this.pick,
    required this.selected,
    required this.busy,
    required this.onTap,
  });

  final String label;
  final String pick;
  final bool selected;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: busy ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.warning, AppColors.goldDeep],
                  )
                : null,
            color: selected ? null : AppColors.surface2.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? AppColors.warning
                  : AppColors.border.withValues(alpha: 0.4),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: BrandTypography.display(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: selected ? AppColors.background : AppColors.foreground,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}

/// v18.3.8 — "Double down" CTA: spend coins to 2× the Derby reward.
class _DoubleDownButton extends StatelessWidget {
  const _DoubleDownButton({
    required this.cost,
    required this.busy,
    required this.onTap,
  });

  final int cost;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: busy ? null : onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.warning.withValues(alpha: 0.22),
              AppColors.goldDeep.withValues(alpha: 0.18),
            ],
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.warning.withValues(alpha: 0.55)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.bolt, size: 15, color: AppColors.warning),
            const SizedBox(width: 6),
            Text(
              'home.derby.dd_button'.tr(namedArgs: {'cost': '$cost'}),
              style: BrandTypography.mono(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: AppColors.warning,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Armed state — the ×2 is locked in (reward doubles if correct).
class _DoubleDownChip extends StatelessWidget {
  const _DoubleDownChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.profit.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.profit.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.bolt, size: 15, color: AppColors.profit),
          const SizedBox(width: 6),
          Text(
            'home.derby.dd_armed'.tr(),
            style: BrandTypography.mono(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: AppColors.profit,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultBanner extends StatelessWidget {
  const _ResultBanner({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: BrandTypography.display(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: color,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
