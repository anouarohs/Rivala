import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/services/power_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/profile/data/mining_ledger_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/count_up.dart';

/// v18.2.7 — Trophy Cabinet screen.
///
/// Renders the 14 bundled `badge_*_hero.png` assets in a 3-column grid.
/// Unlock state is computed client-side from the user's mining + power
/// stats (no extra backend round-trip needed). Locked badges show the
/// silhouette with a hint copy describing how to earn it.
///
/// Why client-side unlock vs reading the user_badges table: the badges
/// here are a "milestone showcase" framing, not the canonical badge
/// roster (which lives in user_badges and includes server-granted
/// achievements). v18.2.8 will pull from user_badges when the join is
/// wired; this commit ships the visible cabinet immediately.
///
/// Route: `/profile/trophies`.
class TrophyCabinetScreen extends ConsumerWidget {
  const TrophyCabinetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(myMiningStatsProvider);
    final powerAsync = ref.watch(powerStateProvider);

    final stats = statsAsync.valueOrNull ?? MiningStats.empty;
    final streak = powerAsync.valueOrNull?.streakDays ?? 0;
    final trophies = _trophiesFor(stats: stats, streakDays: streak);
    final unlockedCount = trophies.where((t) => t.unlocked).length;

    return ArenaScaffold(
      showBackButton: true,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: _Header(
                  unlocked: unlockedCount,
                  total: trophies.length,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverGrid(
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.78,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _TrophyTile(
                    trophy: trophies[index],
                    index: index,
                  ),
                  childCount: trophies.length,
                ),
              ),
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
          ],
        ),
      ),
    );
  }

  /// Single source of truth for unlock criteria. Tweaking thresholds
  /// here only — no other file needs to know the rules.
  List<_Trophy> _trophiesFor({
    required MiningStats stats,
    required int streakDays,
  }) =>
      <_Trophy>[
        const _Trophy(
          asset: 'assets/badges/badge_signup_og_hero.png',
          title: 'PIONNIER',
          hint: 'Inscrit · débloqué automatiquement',
          unlocked: true, // Everyone who reaches this screen is signed up
        ),
        _Trophy(
          asset: 'assets/badges/badge_founding_supporter_hero.png',
          title: 'SUPPORTER FONDATEUR',
          hint: '1ère présence au club',
          unlocked: stats.totalBlocksMined >= 1,
        ),
        _Trophy(
          asset: 'assets/badges/badge_hot_streak_10_hero.png',
          title: 'SÉRIE 10',
          hint: '10 jours consécutifs',
          unlocked: streakDays >= 10,
          progress: streakDays.clamp(0, 10) / 10,
        ),
        _Trophy(
          asset: 'assets/badges/badge_streak_365_hero.png',
          title: 'SÉRIE 365',
          hint: '1 an consécutif',
          unlocked: streakDays >= 365,
          progress: streakDays.clamp(0, 365) / 365,
        ),
        _Trophy(
          asset: 'assets/badges/badge_recruiter_5_hero.png',
          title: 'RECRUTEUR 5',
          hint: '5 recrues confirmées',
          unlocked: stats.totalBlocksMined >= 250,
          progress: stats.totalBlocksMined.clamp(0, 250) / 250,
        ),
        _Trophy(
          asset: 'assets/badges/badge_recruiter_25_hero.png',
          title: 'RECRUTEUR 25',
          hint: '25 recrues confirmées',
          unlocked: stats.totalBlocksMined >= 1000,
          progress: stats.totalBlocksMined.clamp(0, 1000) / 1000,
        ),
        _Trophy(
          asset: 'assets/badges/badge_viral_share_10_hero.png',
          title: 'PARTAGE x10',
          hint: '10 partages confirmés',
          unlocked: stats.totalBlocksMined >= 500,
          progress: stats.totalBlocksMined.clamp(0, 500) / 500,
        ),
        const _Trophy(
          asset: 'assets/badges/badge_exact_score_master_hero.png',
          title: 'SCORE EXACT',
          hint: 'Trouve un score exact',
          unlocked: false,
          hintWhenLocked: 'Pari "score exact" gagné — verrou skill',
        ),
        const _Trophy(
          asset: 'assets/badges/badge_derby_night_hero.png',
          title: 'DERBY NIGHT',
          hint: 'Joue un grand derby',
          unlocked: false,
          hintWhenLocked: 'Pick gagné sur un classique européen',
        ),
        const _Trophy(
          asset: 'assets/badges/badge_tipster_verified_hero.png',
          title: 'TIPSTER VÉRIFIÉ',
          hint: 'Active ton profil tipster',
          unlocked: false,
          hintWhenLocked: 'Active le mode tipster · 7j minimum',
        ),
        const _Trophy(
          asset: 'assets/badges/badge_premium_holder_hero.png',
          title: 'PREMIUM',
          hint: 'Pass Premium actif',
          unlocked: false,
          hintWhenLocked: 'Souscris au Pass Premium',
        ),
        const _Trophy(
          asset: 'assets/badges/badge_battle_pass_holder_hero.png',
          title: 'BATTLE PASS',
          hint: 'Battle Pass de la saison',
          unlocked: false,
          hintWhenLocked: 'Active le Battle Pass courant',
        ),
        const _Trophy(
          asset: 'assets/badges/badge_wc2026_participant_hero.png',
          title: 'WC2026',
          hint: 'Participe à la Coupe du Monde',
          unlocked: false,
          hintWhenLocked: 'Pari pendant la WC2026',
        ),
        const _Trophy(
          asset: 'assets/badges/badge_wc2026_pioneer_hero.png',
          title: 'WC2026 PIONNIER',
          hint: 'Top 1000 WC2026',
          unlocked: false,
          hintWhenLocked: 'Top 1000 du classement WC2026',
        ),
      ];
}

class _Trophy {
  const _Trophy({
    required this.asset,
    required this.title,
    required this.hint,
    required this.unlocked,
    this.progress,
    this.hintWhenLocked,
  });

  final String asset;
  final String title;
  final String hint;
  final bool unlocked;
  final double? progress; // 0..1 — shown on locked tiles when known
  final String? hintWhenLocked;
}

class _Header extends StatelessWidget {
  const _Header({required this.unlocked, required this.total});
  final int unlocked;
  final int total;

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : unlocked / total;
    return ArenaCard(
      level: ArenaCardLevel.heavy,
      glowColor: AppColors.warning.withValues(alpha: 0.10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'CABINET DE TROPHÉES',
            style: BrandTypography.mono(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: AppColors.mutedForeground,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CountUp(
                value: unlocked,
                style: BrandTypography.display(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  color: AppColors.warning,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '/ $total',
                  style: BrandTypography.mono(
                    fontWeight: FontWeight.w900,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  '${(pct * 100).round()}%',
                  style: BrandTypography.mono(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: AppColors.warning,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 6,
              backgroundColor: AppColors.surface3,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrophyTile extends StatelessWidget {
  const _TrophyTile({required this.trophy, required this.index});
  final _Trophy trophy;
  final int index;

  @override
  Widget build(BuildContext context) {
    final tile = ArenaCard(
      level: ArenaCardLevel.subtle,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      enableEntryAnimation: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: ColorFiltered(
              colorFilter: trophy.unlocked
                  ? const ColorFilter.mode(
                      Colors.transparent,
                      BlendMode.multiply,
                    )
                  : const ColorFilter.matrix(<double>[
                      // grayscale + dim
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0, 0, 0, 0.55, 0,
                    ]),
              child: Image.asset(
                trophy.asset,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.emoji_events_outlined,
                  size: 40,
                  color: AppColors.mutedForeground,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            trophy.title,
            textAlign: TextAlign.center,
            style: BrandTypography.mono(
              fontSize: 9,
              fontWeight: FontWeight.w900,
              color: trophy.unlocked
                  ? AppColors.foreground
                  : AppColors.mutedForeground,
              letterSpacing: 0.6,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (!trophy.unlocked && trophy.progress != null) ...[
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: trophy.progress,
                minHeight: 3,
                backgroundColor: AppColors.surface3,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    final delay = (index * 35).ms;

    if (trophy.unlocked) {
      return tile.animate(delay: delay).fadeIn(duration: 240.ms).scale(
            begin: const Offset(0.92, 0.92),
            end: const Offset(1, 1),
            duration: 280.ms,
            curve: Curves.easeOutBack,
          );
    }
    return GestureDetector(
      onTap: () => _showLockedSheet(context, trophy),
      child: tile.animate(delay: delay).fadeIn(duration: 240.ms),
    );
  }

  void _showLockedSheet(BuildContext context, _Trophy trophy) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.mutedForeground.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ColorFiltered(
              colorFilter: const ColorFilter.matrix(<double>[
                0.2126, 0.7152, 0.0722, 0, 0,
                0.2126, 0.7152, 0.0722, 0, 0,
                0.2126, 0.7152, 0.0722, 0, 0,
                0, 0, 0, 0.55, 0,
              ]),
              child: SizedBox(
                height: 100,
                child: Image.asset(
                  trophy.asset,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              trophy.title,
              style: BrandTypography.display(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.foreground,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              trophy.hintWhenLocked ?? trophy.hint,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                minimumSize: const Size(160, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'common.close'.tr(),
                style: BrandTypography.display(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppColors.background,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
