import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/supabase_provider.dart';

// Provider for Activity Events
final activityFeedProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  
  // Realtime stream of the partitioned table is tricky in Supabase Flutter, 
  // typically we listen to the parent table 'activity_events' via postgres_changes.
  return supabase
      .from('activity_events')
      .stream(primaryKey: ['id'])
      .order('created_at', ascending: false)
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

        return Container(
          height: 100,
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final e = events[index];
              return _ActivityItem(event: e);
            },
          ),
        );
      },
      loading: () => const SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: AppColors.primary))),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  const _ActivityItem({required this.event});
  final Map<String, dynamic> event;

  @override
  Widget build(BuildContext context) {
    final type = event['type'] as String;
    final meta = event['metadata'] as Map<String, dynamic>? ?? {};

    String text = '';
    IconData icon = Icons.notifications_active;
    Color color = AppColors.primary;

    switch (type) {
      case 'quiz_perfect':
        text = 'Un utilisateur a réussi un Quiz Parfait !';
        icon = Icons.psychology;
        color = Colors.amber;
        break;
      case 'division_up':
        text = 'Promotion ! Quelqu''un est monté en division ${meta['division'] ?? ''}';
        icon = Icons.trending_up;
        color = Colors.blue;
        break;
      case 'prediction_win':
        text = 'Grosse victoire ! Un utilisateur a gagné ${meta['amount'] ?? ''} Coins';
        icon = Icons.emoji_events;
        color = Colors.green;
        break;
      default:
        text = 'Nouvelle activité sur Rivala !';
    }

    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 8),
              const Text('FLASH INFO', style: TextStyle(color: AppColors.mutedForeground, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.foreground, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
