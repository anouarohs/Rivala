import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// S114 — the wheel face is now DERIVED FROM THE SERVER.
///
/// It used to be 8 segments hard-coded in the painter, and the server table
/// (`wheel_probability_table`, migration `0112:16-25`) has **nine**. Four
/// labels also lied outright — the face promised `+50 / +100 / +250` where the
/// server paid `25 / 50 / 100`.
///
/// Worse, the mismatch produced a real alignment bug: the screen computed
/// `segmentIndex * 45°`, so the 2 % of spins returning `segment_index == 8`
/// rotated a full 360° and parked the pointer on segment 0 — the player read
/// "+50" while the ledger credited 10.
///
/// Deriving both the face and the stop angle from the same server table makes
/// that entire class of bug unrepresentable: add a segment server-side and the
/// wheel re-shapes itself.
@immutable
class WheelSegment {
  const WheelSegment({
    required this.index,
    required this.type,
    required this.value,
  });

  final int index;

  /// `coins` · `xp_boost` · `energy` · `jackpot` (see `0112:16-25`).
  final String type;
  final int value;

  /// Face label. Coin amounts speak for themselves; the rest is localised.
  String get label => switch (type) {
        'coins' => '+$value',
        'jackpot' => 'wheel.seg_jackpot'.tr(),
        'xp_boost' => 'wheel.seg_xp'.tr(),
        'energy' => 'wheel.seg_energy'.tr(),
        _ => '+$value',
      };

  /// Colour comes from what the segment is WORTH, not from its position, so a
  /// re-ordered server table still reads correctly.
  Color get background => switch (type) {
        'jackpot' => AppColors.goldBrand,
        'coins' when value >= 500 => AppColors.warning,
        'coins' when value >= 100 => AppColors.surface1,
        _ => AppColors.surface2,
      };

  Color get foreground => switch (type) {
        'jackpot' => AppColors.background,
        'coins' when value >= 500 => AppColors.background,
        'coins' when value >= 100 => AppColors.warning,
        // Purple is banned app-wide EXCEPT the Ultra division and the wheel.
        'xp_boost' => AppColors.neonPurple,
        'energy' => AppColors.profit,
        _ => AppColors.accent,
      };
}

/// Mirrors `wheel_probability_table` as seeded in `0112:16-25`. Used when the
/// flag can't be read, so an offline wheel still tells the truth about payouts
/// instead of inventing generous ones.
const List<WheelSegment> kWheelFallbackSegments = [
  WheelSegment(index: 0, type: 'coins', value: 25),
  WheelSegment(index: 1, type: 'coins', value: 50),
  WheelSegment(index: 2, type: 'xp_boost', value: 1),
  WheelSegment(index: 3, type: 'energy', value: 1),
  WheelSegment(index: 4, type: 'coins', value: 100),
  WheelSegment(index: 5, type: 'coins', value: 250),
  WheelSegment(index: 6, type: 'coins', value: 500),
  WheelSegment(index: 7, type: 'jackpot', value: 1000),
  WheelSegment(index: 8, type: 'coins', value: 10),
];

/// Parses the `seg_N` map into an index-ordered list. Tolerates gaps and extra
/// segments — whatever the server declares is what the wheel shows.
List<WheelSegment> parseWheelSegments(String? raw) {
  if (raw == null || raw.isEmpty) return kWheelFallbackSegments;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return kWheelFallbackSegments;

    final segments = <WheelSegment>[];
    for (final entry in decoded.entries) {
      if (!entry.key.startsWith('seg_')) continue;
      final index = int.tryParse(entry.key.substring(4));
      final body = entry.value;
      if (index == null || body is! Map<String, dynamic>) continue;
      segments.add(
        WheelSegment(
          index: index,
          type: (body['type'] as String?) ?? 'coins',
          value: ((body['value'] as num?) ?? 0).toInt(),
        ),
      );
    }
    if (segments.isEmpty) return kWheelFallbackSegments;
    segments.sort((a, b) => a.index.compareTo(b.index));
    return segments;
  } on Object {
    return kWheelFallbackSegments;
  }
}

/// The live wheel face. Never fails: falls back to the `0112` table.
final wheelSegmentsProvider = FutureProvider<List<WheelSegment>>((ref) async {
  final raw = await ref.watch(
    featureFlagProvider('wheel_probability_table').future,
  );
  return parseWheelSegments(raw);
});
