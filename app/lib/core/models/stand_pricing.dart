import 'package:flutter/foundation.dart';

/// Effective stand pricing computed by `compute_stand_price_v1` (RPC) or
/// read straight from `v_effective_stand_price`. The Dart code never
/// recomputes the math — it just renders what the server returns
/// (LAW-26).
@immutable
class StandPricing {
  const StandPricing({
    required this.slotId,
    required this.duration,
    required this.basePriceUsd,
    required this.effectivePriceUsd,
    required this.seasonMultiplier,
    required this.eventMultiplier,
    required this.surgeActive,
    this.eventCode,
    this.eventName,
  });

  /// Build from `compute_stand_price_v1` JSONB payload.
  factory StandPricing.fromRpc(Map<String, dynamic> json) {
    final modifiers =
        (json['modifiers'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
    final eventModifier =
        modifiers.where((m) => m['source'] == 'event').firstOrNullCompat;
    return StandPricing(
      slotId: json['slot_id'] as String? ?? '',
      duration: json['duration'] as String? ?? '24h',
      basePriceUsd: (json['base_price_usd'] as num?)?.toDouble() ?? 0,
      effectivePriceUsd:
          (json['effective_price_usd'] as num?)?.toDouble() ?? 0,
      seasonMultiplier:
          (json['season_multiplier'] as num?)?.toDouble() ?? 1,
      eventMultiplier:
          (json['event_multiplier'] as num?)?.toDouble() ?? 1,
      surgeActive: json['surge_active'] == true,
      eventCode: eventModifier?['code'] as String?,
      eventName: _bestName(eventModifier),
    );
  }

  /// Build from `v_effective_stand_price` row.
  factory StandPricing.fromView(
    Map<String, dynamic> row, {
    String? preferredLocale,
  }) {
    return StandPricing(
      slotId: row['slot_id'] as String? ?? '',
      duration: row['duration'] as String? ?? '24h',
      basePriceUsd: (row['base_price_usd'] as num?)?.toDouble() ?? 0,
      effectivePriceUsd:
          (row['effective_price_usd'] as num?)?.toDouble() ?? 0,
      seasonMultiplier:
          (row['season_multiplier'] as num?)?.toDouble() ?? 1,
      eventMultiplier:
          (row['event_multiplier'] as num?)?.toDouble() ?? 1,
      surgeActive: row['surge_active'] == true,
      eventCode: row['event_code'] as String?,
      eventName: _viewName(row, preferredLocale),
    );
  }

  final String slotId;
  final String duration;
  final double basePriceUsd;
  final double effectivePriceUsd;
  final double seasonMultiplier;
  final double eventMultiplier;
  final bool surgeActive;

  /// `event_windows.code` — useful for analytics dimensions.
  final String? eventCode;

  /// Localized name of the active event window, or null if no surge.
  final String? eventName;

  /// True when the **only** thing pushing the price up is the season
  /// modifier (no event window). Useful to fork the UI label.
  bool get isSeasonOnly =>
      surgeActive && eventMultiplier <= 1.0 && seasonMultiplier > 1.0;

  /// True when an event window is contributing to the surge.
  bool get hasEventSurge => surgeActive && eventMultiplier > 1.0;

  /// Combined multiplier as displayed on the badge (e.g. `1.95`).
  double get totalMultiplier =>
      basePriceUsd <= 0 ? 1.0 : effectivePriceUsd / basePriceUsd;

  /// Human-friendly multiplier string with one decimal (`x1.3`).
  String get multiplierLabel {
    final m = totalMultiplier;
    if ((m - 1.0).abs() < 0.01) return 'x1';
    return 'x${m.toStringAsFixed(1)}';
  }

  static String? _bestName(Map<String, dynamic>? modifier) {
    if (modifier == null) return null;
    return modifier['name_en'] as String? ??
        modifier['name_fr'] as String? ??
        modifier['name_ar'] as String? ??
        modifier['code'] as String?;
  }

  static String? _viewName(
    Map<String, dynamic> row,
    String? preferredLocale,
  ) {
    final locale = preferredLocale?.toLowerCase().substring(
          0,
          preferredLocale.length > 2 ? 2 : preferredLocale.length,
        );
    switch (locale) {
      case 'ar':
        return (row['event_name_ar'] as String?) ??
            (row['event_name_en'] as String?) ??
            (row['event_name_fr'] as String?) ??
            (row['event_code'] as String?);
      case 'fr':
        return (row['event_name_fr'] as String?) ??
            (row['event_name_en'] as String?) ??
            (row['event_code'] as String?);
      case 'en':
      default:
        return (row['event_name_en'] as String?) ??
            (row['event_name_fr'] as String?) ??
            (row['event_code'] as String?);
    }
  }
}

extension _IterableFirstOrNull<E> on Iterable<E> {
  E? get firstOrNullCompat {
    final it = iterator;
    if (it.moveNext()) return it.current;
    return null;
  }
}
