import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/config/local_view.dart';
import 'package:rivala/core/demo/demo_fixtures.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

// Provider for Activity Events
final activityFeedProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final supabase = ref.watch(supabaseClientProvider);

  // S119 — sans session, le stream Realtime ne rend jamais rien et le fil
  // d'activité disparaissait : encore un blanc sur l'accueil en LOCAL_VIEW.
  // `demoData` est asynchrone et ne convient pas à un StreamProvider ; ici
  // on émet la fixture puis on laisse la place au flux réel s'il arrive.
  if (kLocalView && supabase.auth.currentSession == null) {
    return Stream<List<Map<String, dynamic>>>.value(DemoFixtures.activityFeed);
  }

  return supabase
      .from('activity_events')
      .stream(primaryKey: ['id'])
      .order('created_at')
      .limit(10);
});

class ActivityFeed extends ConsumerWidget {
  const ActivityFeed({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedAsync = ref.watch(activityFeedProvider);

    return feedAsync.when(
      data: (events) {
        if (events.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                        color: AppColors.primary, shape: BoxShape.circle),
                  )
                      .animate(onPlay: (c) => c.repeat())
                      .shimmer(duration: 1.seconds, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    'ARENA PULSE — LIVE'.toUpperCase(),
                    style: BrandTypography.mono(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 110,
              margin: const EdgeInsets.only(bottom: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: events.length,
                itemBuilder: (context, index) {
                  final e = events[index];
                  return _ActivityItem(event: e, index: index);
                },
              ),
            ),
          ],
        );
      },
      loading: () => const SizedBox(
          height: 100,
          child: Center(
              child: CircularProgressIndicator(color: AppColors.primary))),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  const _ActivityItem({required this.event, required this.index});
  final Map<String, dynamic> event;
  final int index;

  @override
  Widget build(BuildContext context) {
    final type = event['type'] as String;
    final meta = event['metadata'] as Map<String, dynamic>? ?? {};

    var text = '';
    var icon = Icons.notifications_active;
    var color = AppColors.primary;

    switch (type) {
      // S119 — `Colors.amber` (#FFC107) et `Colors.blue` (#2196F3) sont des
      // hex Material hors de la palette Rivala. COLORS.md : l'OR est la
      // valeur, le TEAL la marque, et une promotion de division porte la
      // couleur de SA division — pas un bleu Material générique.
      case 'quiz_perfect':
        text = 'Perfect Quiz! Someone just hit 100%';
        icon = Icons.psychology;
        color = AppColors.goldBrand;
        break;
      case 'division_up':
        text =
            'Promotion! ${meta['username'] ?? 'User'} is now ${meta['division'] ?? 'Elite'}';
        icon = Icons.trending_up;
        color = AppColors.divStarter;
        break;
      case 'prediction_win':
        text = 'Big Win! ${meta['amount'] ?? ''} coins collected';
        icon = Icons.emoji_events;
        color = AppColors.primary;
        break;
      default:
        text = 'New activity in the Arena!';
    }

    return Container(
      width: 240,
      margin: const EdgeInsets.only(right: 12),
      child: ArenaCard(
        padding: const EdgeInsets.all(12),
        borderColor: color.withValues(alpha: 0.3),
        glowColor: color.withValues(alpha: 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 16),
                const SizedBox(width: 8),
                Text(
                  type.replaceAll('_', ' ').toUpperCase(),
                  style: BrandTypography.mono(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: color.withValues(alpha: 0.8),
                  ),
                ),
                const Spacer(),
                const Icon(Icons.bolt, color: Colors.white24, size: 14),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: BrandTypography.display(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.foreground,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (100 * index).ms)
        .slideX(begin: 0.2, curve: Curves.easeOutCubic);
  }
}
