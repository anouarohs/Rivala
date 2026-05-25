import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A single day of the tipster's public stats (win rate, ROI, followers).
///
/// v18.1.8 — backs the [TipsterRoiPanel] line chart on the dashboard.
/// Data comes from `tipster_stats_snapshots` (created in migration 0009),
/// one row per (tipster_id, snapshot_date).
class TipsterRoiSnapshot {
  const TipsterRoiSnapshot({
    required this.snapshotDate,
    required this.winRate,
    required this.roi,
    required this.followersCount,
  });

  /// Date the snapshot was taken (UTC midnight).
  final DateTime snapshotDate;

  /// Win rate in percent (0..100).
  final double winRate;

  /// ROI in percent — can be negative.
  final double roi;

  /// Followers count at end of day.
  final int followersCount;
}

/// Aggregate view of the trailing-30-day ROI window — what the panel
/// renders. Includes the raw series plus latest/delta convenience fields
/// so the panel doesn't have to recompute them.
class TipsterRoiWindow {
  const TipsterRoiWindow({
    required this.series,
    required this.latestWinRate,
    required this.latestRoi,
    required this.followerDelta,
  });

  final List<TipsterRoiSnapshot> series;
  final double latestWinRate;
  final double latestRoi;
  final int followerDelta;

  bool get isEmpty => series.isEmpty;
}

/// Streams the trailing-30-day ROI window for the currently-signed-in
/// tipster. Fail-soft: returns an empty window on RLS / network blips
/// so the dashboard always renders.
final tipsterRoiWindowProvider =
    FutureProvider.autoDispose<TipsterRoiWindow>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  final userId = supabase.auth.currentUser?.id;
  if (userId == null) {
    return const TipsterRoiWindow(
      series: <TipsterRoiSnapshot>[],
      latestWinRate: 0,
      latestRoi: 0,
      followerDelta: 0,
    );
  }

  try {
    final cutoff = DateTime.now()
        .toUtc()
        .subtract(const Duration(days: 30))
        .toIso8601String()
        .substring(0, 10); // yyyy-MM-dd

    final rows = await supabase
        .from('tipster_stats_snapshots')
        .select('snapshot_date, win_rate, roi, followers_count')
        .eq('tipster_id', userId)
        .gte('snapshot_date', cutoff)
        .order('snapshot_date');

    final list = (rows as List<dynamic>).cast<Map<String, dynamic>>();

    final series = list.map((row) {
      final dateStr = row['snapshot_date'] as String;
      return TipsterRoiSnapshot(
        snapshotDate: DateTime.parse(dateStr),
        winRate: (row['win_rate'] as num?)?.toDouble() ?? 0,
        roi: (row['roi'] as num?)?.toDouble() ?? 0,
        followersCount: (row['followers_count'] as num?)?.toInt() ?? 0,
      );
    }).toList();

    if (series.isEmpty) {
      return const TipsterRoiWindow(
        series: <TipsterRoiSnapshot>[],
        latestWinRate: 0,
        latestRoi: 0,
        followerDelta: 0,
      );
    }

    final first = series.first;
    final last = series.last;

    return TipsterRoiWindow(
      series: series,
      latestWinRate: last.winRate,
      latestRoi: last.roi,
      followerDelta: last.followersCount - first.followersCount,
    );
  } on PostgrestException {
    return const TipsterRoiWindow(
      series: <TipsterRoiSnapshot>[],
      latestWinRate: 0,
      latestRoi: 0,
      followerDelta: 0,
    );
  }
});
