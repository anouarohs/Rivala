import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/services/power_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/profile/data/mining_ledger_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/club_crest_premium.dart';
import 'package:rivala/shared/widgets/count_up.dart';
import 'package:rivala/shared/widgets/floating_reward_overlay.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

/// v18.2.4 — "TON CLUB" companion card (foot-social premium).
///
/// Hero home widget that replaces [HomePowerChip]. Aggregates the
/// foot-themed identity of the user:
///   • Header: "FC {username} · DIV. {division} · #rang"
///   • Stade visual: 3 horizontal bands (pelouse / tribune low / tribune
///     high) that fill based on lifetime mined blocks
///   • Next training countdown (consume PowerState, reuses 3-slot 8h)
///   • 3 stat tiles (Tribunes / Aujourd'hui / Coins lifetime)
///   • Ad-boost CTA "TRAINING INTENSIF (+100%)"
///   • Tap card → /profile/match-log
///
/// Reads:
///   • [currentProfileStreamProvider] for username + division
///   • [powerStateProvider] for next-slot countdown
///   • [myMiningStatsProvider] for tribunes / today / lifetime coins
///
/// Pure Flutter — no Rive/Lottie/SVG dependency. The "stade" is rendered
/// via stacked DecoratedBox layers with gradients. v18.2.4b will replace
/// the stade placeholder with a Rive asset once design ships.
class MyClubCard extends ConsumerStatefulWidget {
  const MyClubCard({super.key});

  @override
  ConsumerState<MyClubCard> createState() => _MyClubCardState();
}

class _MyClubCardState extends ConsumerState<MyClubCard> {
  Timer? _ticker;
  bool _claimBusy = false;
  int _tick = 0;

  @override
  void initState() {
    super.initState();
    // 1-second cadence so the countdown stays fresh; cheap setState on
    // a single widget (no list rebuild).
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _tick++);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(currentProfileStreamProvider);
    final powerAsync = ref.watch(powerStateProvider);
    final statsAsync = ref.watch(myMiningStatsProvider);
    final dashboardAsync = ref.watch(miningDashboardProvider);

    final profile = profileAsync.valueOrNull;
    final username = (profile?['username'] as String?) ?? 'CLUB';
    final division = (profile?['division'] as String?) ?? 'rookie';
    final divLabel = _divisionLabel(division);
    final dashboard = dashboardAsync.valueOrNull ?? MiningDashboard.empty;

    return GestureDetector(
      onTap: () => context.push('/profile/match-log'),
      child: ArenaCard(
        level: ArenaCardLevel.heavy,
        glowColor: AppColors.primary.withValues(alpha: 0.12),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ClubHeader(
              username: username,
              divisionLabel: divLabel,
              division: division,
              streakDays: powerAsync.valueOrNull?.streakDays ?? 0,
              networkBoost: dashboard,
            ),
            const SizedBox(height: 12),
            _MiningEpochRow(dashboard: dashboard),
            const SizedBox(height: 14),
            _StadePlaceholder(
              statsAsync: statsAsync,
            ),
            const SizedBox(height: 14),
            _NextTrainingRow(
              powerAsync: powerAsync,
              busy: _claimBusy,
              onClaim: _claim,
            ),
            const SizedBox(height: 12),
            _StatsRow(statsAsync: statsAsync),
            const SizedBox(height: 12),
            // v18.2.4c — Roster preview: 5 mini club crests (decorative,
            // suggests the user is connected to a worldwide community).
            // Will switch to real followers' favorite clubs in a follow-up
            // when the followers→club join exists.
            _RosterPreview(stats: statsAsync.valueOrNull ?? MiningStats.empty),
          ],
        ),
      ),
    );
  }

  Future<void> _claim() async {
    setState(() => _claimBusy = true);
    unawaited(HapticFeedback.mediumImpact());
    try {
      final claim = await ref.read(powerServiceProvider).claim();
      ref
        ..invalidate(coinBalanceProvider)
        ..invalidate(myMiningStatsProvider)
        // ignore: unused_result
        ..refresh(powerStateProvider);
      if (!mounted) return;
      // v18.3.33 §3 — claim burst: heavy haptic + floating +N R roll-up on
      // top of the block-mined receipt snackbar (web3 lexicon).
      unawaited(HapticFeedback.heavyImpact());
      final totalMinted =
          claim.cycleComplete ? claim.reward + claim.cycleBonus : claim.reward;
      FloatingRewardOverlay.show(
        context,
        amount: totalMinted,
        type: RewardType.coins,
      );
      if (claim.cycleComplete) {
        RivalaSnackbar.success(
          context,
          'power.triple_complete'.tr(
            namedArgs: {'amount': '$totalMinted'},
          ),
        );
      } else {
        RivalaSnackbar.success(
          context,
          'power.charged'.tr(namedArgs: {'amount': '${claim.reward}'}),
        );
      }
    } on PowerException catch (e) {
      if (!mounted) return;
      RivalaSnackbar.warning(context, 'power.error_${e.code}'.tr());
    } on Object catch (e) {
      if (!mounted) return;
      RivalaSnackbar.error(context, '$e');
    } finally {
      if (mounted) setState(() => _claimBusy = false);
    }
  }

  static String _divisionLabel(String division) {
    final key = switch (division) {
      'rookie' || 'starter' || 'ultra' || 'pro' || 'elite' || 'captain' ||
      'legend' || 'icon' =>
        division,
      _ => 'rookie',
    };
    return 'home.club.divisions.$key'.tr();
  }
}

class _ClubHeader extends StatelessWidget {
  const _ClubHeader({
    required this.username,
    required this.divisionLabel,
    required this.division,
    required this.streakDays,
    required this.networkBoost,
  });
  final String username;
  final String divisionLabel;
  final String division;
  final int streakDays;
  final MiningDashboard networkBoost;

  /// Maps the wire division string to its mascot asset. The assets are
  /// already shipped in app/assets/divisions/ from v18.0 — we just wire
  /// them in here instead of paying for a custom shield/crest.
  static String? _mascotPath(String division) => switch (division) {
        'rookie' => 'assets/divisions/division_artifact_rookie_hero.png',
        'starter' => 'assets/divisions/division_artifact_starter_hero.png',
        'ultra' => 'assets/divisions/division_mascot_ultra_panther.png',
        'pro' || 'elite' => 'assets/divisions/division_mascot_elite_lion.png',
        'captain' => 'assets/divisions/division_mascot_captain_falcon.png',
        'legend' => 'assets/divisions/division_mascot_legend_crown.png',
        'icon' => 'assets/divisions/division_mascot_icon_shield.png',
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final mascot = _mascotPath(division);
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary.withValues(alpha: 0.75),
                AppColors.primary.withValues(alpha: 0.35),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 12,
                spreadRadius: -2,
              ),
            ],
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.6),
              width: 1.5,
            ),
          ),
          child: ClipOval(
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: mascot != null
                  ? Image.asset(
                      mascot,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.shield_outlined,
                        size: 20,
                        color: AppColors.background,
                      ),
                    )
                  : const Icon(
                      Icons.shield_outlined,
                      size: 20,
                      color: AppColors.background,
                    ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'home.club.fc_format'.tr(
                  namedArgs: {'username': username.toUpperCase()},
                ),
                style: BrandTypography.display(
                  fontWeight: FontWeight.w900,
                  color: AppColors.foreground,
                  letterSpacing: 0.4,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                divisionLabel,
                style: BrandTypography.mono(
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary.withValues(alpha: 0.9),
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
        if (networkBoost.hasNetworkBoost) ...[
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(7),
              border: Border.all(
                color: AppColors.accent.withValues(alpha: 0.4),
                width: 0.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  'assets/badges/glyphs/rocket.svg',
                  width: 11,
                  height: 11,
                  colorFilter: const ColorFilter.mode(
                    AppColors.accent,
                    BlendMode.srcIn,
                  ),
                  placeholderBuilder: (_) => const SizedBox(width: 11),
                ),
                const SizedBox(width: 4),
                Text(
                  '+${networkBoost.boostPercent}%',
                  style: BrandTypography.mono(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: AppColors.accent,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
        ],
        if (streakDays > 0) ...[
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(7),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.4),
                width: 0.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  'assets/badges/glyphs/flame.svg',
                  width: 11,
                  height: 11,
                  colorFilter: const ColorFilter.mode(
                    AppColors.warning,
                    BlendMode.srcIn,
                  ),
                  placeholderBuilder: (_) => const SizedBox(width: 11),
                ),
                const SizedBox(width: 4),
                Text(
                  '$streakDays',
                  style: BrandTypography.mono(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: AppColors.warning,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(
            'home.club.live_chip'.tr(),
            style: BrandTypography.mono(
              fontSize: 9,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
              letterSpacing: 0.9,
            ),
          ),
        ),
      ],
    );
  }
}

/// v18.2.10 P0.3 — Halving row: epoch chip + sessions-to-halving copy +
/// teal progress bar + current/next rate. Pure read-only consumer of
/// [miningDashboardProvider]. Hidden when dashboard is at zero-state
/// (no blocks mined yet anywhere) to avoid noise for brand-new users.
class _MiningEpochRow extends StatelessWidget {
  const _MiningEpochRow({required this.dashboard});
  final MiningDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    // Hide pre-genesis (zero blocks mined globally).
    if (dashboard.totalBlocksMined <= 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface2.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Epoch chip
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  'home.club.epoch_chip'.tr(
                    namedArgs: {'epoch': '${dashboard.currentEpoch}'},
                  ),
                  style: BrandTypography.mono(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'home.club.epoch_to_halving'.tr(
                    namedArgs: {
                      'count': _formatLargeNumber(
                        dashboard.blocksToNextHalving,
                      ),
                    },
                  ),
                  style: BrandTypography.mono(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.mutedForeground,
                    letterSpacing: 0.4,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: dashboard.halvingProgress),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (context, t, _) {
                return LinearProgressIndicator(
                  value: t,
                  minHeight: 4,
                  backgroundColor: AppColors.surface3,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          // Rate copy
          Row(
            children: [
              Expanded(
                child: Text(
                  'home.club.rate_current'.tr(
                    namedArgs: {
                      'rate': '${dashboard.currentGenesisReward}',
                    },
                  ),
                  style: BrandTypography.mono(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: AppColors.foreground,
                  ),
                ),
              ),
              Text(
                'home.club.rate_after'.tr(
                  namedArgs: {'rate': '${dashboard.nextGenesisReward}'},
                ),
                style: BrandTypography.mono(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedForeground.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Compact number formatting: 1023456 → "1M", 84523 → "85k".
  static String _formatLargeNumber(int n) {
    if (n < 1000) return '$n';
    if (n < 1000000) return '${(n / 1000).toStringAsFixed(0)}k';
    return '${(n / 1000000).toStringAsFixed(1)}M';
  }
}

/// 3 horizontal bands — pelouse / tribune low / tribune high — that fill
/// based on lifetime mined blocks. Placeholder for the Rive stadium asset
/// shipping in v18.2.4b.
class _StadePlaceholder extends StatelessWidget {
  const _StadePlaceholder({required this.statsAsync});
  final AsyncValue<MiningStats> statsAsync;

  @override
  Widget build(BuildContext context) {
    final stats = statsAsync.valueOrNull ?? MiningStats.empty;
    final lifetime = stats.totalBlocksMined;
    final milestoneTarget = _nextMilestone(lifetime);
    final progress =
        milestoneTarget == 0 ? 0.0 : (lifetime / milestoneTarget).clamp(0.0, 1.0);

    return Container(
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF0A1A14), // ciel nuit stadium
            AppColors.surface2.withValues(alpha: 0.95),
            const Color(0xFF1E3A2A), // pelouse
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.15),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Stack(
          children: [
            // Tribune low fill (bottom 35% of card height)
            Positioned(
              left: 0,
              right: 0,
              bottom: 22,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, t, _) {
                  return FractionallySizedBox(
                    widthFactor: t,
                    alignment: Alignment.centerLeft,
                    child: Container(
                      height: 18,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary.withValues(alpha: 0.55),
                            AppColors.primary.withValues(alpha: 0.85),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Pelouse line (always full)
            Positioned(
              left: 8,
              right: 8,
              bottom: 8,
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: const Color(0xFF2A5240).withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            // Overlay copy
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(
                      Icons.stadium_outlined,
                      size: 20,
                      color: AppColors.foreground.withValues(alpha: 0.85),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'home.club.tribunes'.tr(),
                            style: BrandTypography.mono(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              color:
                                  AppColors.mutedForeground.withValues(alpha: 0.8),
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              CountUp(
                                value: lifetime,
                                style: BrandTypography.display(
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.foreground,
                                ),
                              ),
                              Text(
                                ' / $milestoneTarget',
                                style: BrandTypography.mono(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.mutedForeground,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (progress >= 1.0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'home.club.tribunes_full'.tr(),
                          style: BrandTypography.mono(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: AppColors.warning,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 280.ms);
  }

  /// Next milestone tier: 50 / 250 / 1000 / 5000 / 25000.
  static int _nextMilestone(int blocks) {
    if (blocks < 50) return 50;
    if (blocks < 250) return 250;
    if (blocks < 1000) return 1000;
    if (blocks < 5000) return 5000;
    if (blocks < 25000) return 25000;
    return 100000;
  }
}

class _NextTrainingRow extends StatelessWidget {
  const _NextTrainingRow({
    required this.powerAsync,
    required this.busy,
    required this.onClaim,
  });

  final AsyncValue<PowerState> powerAsync;
  final bool busy;
  final Future<void> Function() onClaim;

  @override
  Widget build(BuildContext context) {
    return powerAsync.when(
      loading: () => const SizedBox(
        height: 38,
        child: Center(
          child: SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (state) {
        final ready = state.kind == PowerStateKind.ready;
        final cycleComplete = state.kind == PowerStateKind.cycleComplete;
        if (cycleComplete) {
          return Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.celebration,
                  color: AppColors.warning,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'home.club.triple_complete'.tr(),
                    style: BrandTypography.mono(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: AppColors.warning,
                      letterSpacing: 0.9,
                    ),
                  ),
                ),
                Text(
                  'home.club.triple_complete_next'.tr(),
                  style: BrandTypography.mono(
                    fontSize: 10,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          );
        }
        if (ready) {
          return _ClaimButton(busy: busy, onClaim: onClaim, reward: state.nextReward);
        }
        // Cooldown: breathing mining ring + countdown (TOKENOMICS_V1 §3).
        final remaining = state.nextSlotAt
            .difference(DateTime.now())
            .inSeconds
            .clamp(0, 86400);
        // 8h POWER cycle → ring fills as the next block approaches.
        final ringProgress = (1 - remaining / 28800).clamp(0.0, 1.0);
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface2.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              _MiningRingMini(progress: ringProgress),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'home.club.next_training'.tr(),
                      style: BrandTypography.mono(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        color: AppColors.mutedForeground,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _fmtCountdown(remaining),
                      style: BrandTypography.mono(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: AppColors.foreground,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'home.club.slot_count'.tr(
                  namedArgs: {
                    'current': '${state.slotIndex + 1}',
                    'total': '${state.slotsTotal}',
                  },
                ),
                style: BrandTypography.mono(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedForeground,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static String _fmtCountdown(int seconds) {
    final h = (seconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((seconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}

class _ClaimButton extends StatelessWidget {
  const _ClaimButton({
    required this.busy,
    required this.onClaim,
    required this.reward,
  });
  final bool busy;
  final Future<void> Function() onClaim;
  final int reward;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.40),
            blurRadius: 18,
            spreadRadius: -4,
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: busy ? null : onClaim,
          icon: busy
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.background,
                  ),
                )
              : const Icon(Icons.token_outlined, size: 18),
          label: Text(
            busy
                ? 'home.club.training_cta_loading'.tr()
                : 'home.club.training_cta'.tr(
                    namedArgs: {'reward': '$reward'},
                  ),
            style: BrandTypography.display(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: AppColors.background,
              letterSpacing: 0.8,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.background,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
    )
        // v18.3.33 §3 — ready-state pulse: the block is mineable NOW.
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scaleXY(begin: 1.0, end: 1.015, duration: 1200.ms)
        .shimmer(duration: 2400.ms, color: Colors.white24);
  }
}

/// v18.3.33 — TOKENOMICS_V1 §3: mini mining ring. Circular progress of the
/// 8h POWER cycle with a breathing teal glow (4s cycle, BRAND canon). The
/// ring fills as the next block approaches; direction-neutral (RTL-safe).
class _MiningRingMini extends StatelessWidget {
  const _MiningRingMini({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Breathing glow layer.
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.45),
                  blurRadius: 14,
                  spreadRadius: -2,
                ),
              ],
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .fade(begin: 0.35, end: 1.0, duration: 2000.ms),
          // Progress ring.
          CustomPaint(
            size: const Size(40, 40),
            painter: _RingPainter(progress: progress),
          ),
          // Center glyph.
          const Icon(
            Icons.token_outlined,
            size: 15,
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 3;

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = AppColors.surface3;
    canvas.drawCircle(center, radius, track);

    if (progress <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = AppColors.primary;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5707963267948966, // start at 12 o'clock
      6.283185307179586 * progress.clamp(0.0, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.statsAsync});
  final AsyncValue<MiningStats> statsAsync;

  @override
  Widget build(BuildContext context) {
    final stats = statsAsync.valueOrNull ?? MiningStats.empty;
    return Row(
      children: [
        Expanded(
          child: _MiniStat(
            label: 'home.club.stat_24h'.tr(),
            value: stats.blocksLast24h,
            accent: AppColors.warning,
          ),
        ),
        Container(
          width: 1,
          height: 28,
          color: AppColors.border.withValues(alpha: 0.4),
        ),
        Expanded(
          child: _MiniStat(
            label: 'home.club.stat_7d'.tr(),
            value: stats.blocksLast7d,
            accent: AppColors.accent,
          ),
        ),
        Container(
          width: 1,
          height: 28,
          color: AppColors.border.withValues(alpha: 0.4),
        ),
        Expanded(
          child: _MiniStat(
            label: 'home.club.stat_coins'.tr(),
            value: stats.totalCoinsMined,
            accent: AppColors.profit,
            compact: true,
          ),
        ),
      ],
    );
  }
}

/// v18.2.4c — Decorative roster preview. 5 club crests from the bundled
/// 366-SVG library, suggesting the global Rivala community. Will pull
/// real follower-club affinity later via a `myFollowersTopClubsProvider`.
class _RosterPreview extends StatelessWidget {
  const _RosterPreview({required this.stats});
  final MiningStats stats;

  /// Representative selection across confederations:
  /// UEFA / CONMEBOL / AFC / CAF / CONCACAF.
  static const _crests = <String>[
    'assets/clubs/svg/barcelona.svg',
    'assets/clubs/svg/al_hilal.svg',
    'assets/clubs/svg/atletico_madrid.svg',
    'assets/clubs/svg/ajax.svg',
    'assets/clubs/svg/al_ahly.svg',
  ];

  @override
  Widget build(BuildContext context) {
    // Display-only "+N" hint based on lifetime blocks → roughly maps to
    // "you'd have ~N supporters" without needing a real follower count
    // yet. Scales gracefully from 0 → big numbers.
    final supportersHint =
        12 + (stats.totalBlocksMined ~/ 5).clamp(0, 999988);
    return Row(
      children: [
        Text(
          'home.club.roster'.tr(),
          style: BrandTypography.mono(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            color: AppColors.mutedForeground,
            letterSpacing: 0.9,
          ),
        ),
        const SizedBox(width: 10),
        for (var i = 0; i < _crests.length; i++)
          // v18.2.11 P1.8 — Premium frame replacement. ClubCrestPremium
          // adds the chrome ring + halo around the existing generic SVG
          // (cf. docs/RIVALA_S88_ASSET_STRATEGY_PREMIUM.md §1).
          Transform.translate(
            offset: Offset(-6.0 * i, 0),
            child: ClubCrestPremium(
              asset: _crests[i],
              size: ClubCrestSize.xs,
              enableHalo: false,
            ),
          ),
        // Spacer for the cumulative -6 offsets so the "+N" text doesn't
        // collide with the last crest.
        const SizedBox(width: 8),
        Text(
          'home.club.supporters'.tr(
            namedArgs: {'count': '$supportersHint'},
          ),
          style: BrandTypography.mono(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: AppColors.foreground,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

// v18.2.11 P1.8 — _CrestChip removed (replaced inline above by
// ClubCrestPremium wrapped in Transform.translate). Rollback path =
// git revert of this commit, which restores the previous _CrestChip
// class verbatim.

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.accent,
    this.compact = false,
  });
  final String label;
  final int value;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: BrandTypography.mono(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            color: AppColors.mutedForeground,
            letterSpacing: 0.9,
          ),
        ),
        const SizedBox(height: 2),
        CountUp(
          value: value,
          formatter: (v) {
            if (!compact || v < 1000) return '$v';
            if (v < 1000000) return '${(v / 1000).toStringAsFixed(1)}k';
            return '${(v / 1000000).toStringAsFixed(1)}M';
          },
          style: BrandTypography.display(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: accent,
          ),
        ),
      ],
    );
  }
}
