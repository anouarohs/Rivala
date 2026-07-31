import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/demo/demo_fixtures.dart';
import 'package:rivala/core/demo/demo_mode.dart';
import 'package:rivala/core/models/stand_pricing.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Stand {
  Stand({
    required this.id,
    required this.slotCode,
    required this.zone,
    required this.tipsterId,
    required this.tipsterName,
    required this.creative,
    required this.startsAt,
    required this.endsAt,
    this.tipsterAvatar,
  });

  factory Stand.fromJson(Map<String, dynamic> json) {
    return Stand(
      id: json['id'] as String,
      slotCode: json['slot_code'] as String,
      zone: json['zone'] as String,
      tipsterId: json['tipster_id'] as String,
      tipsterName: json['tipster_name'] as String,
      tipsterAvatar: json['tipster_avatar'] as String?,
      creative: Map<String, dynamic>.from(json['creative'] as Map),
      startsAt: DateTime.parse(json['starts_at'] as String),
      endsAt: DateTime.parse(json['ends_at'] as String),
    );
  }
  final String id;
  final String slotCode;
  final String zone;
  final String tipsterId;
  final String tipsterName;
  final String? tipsterAvatar;
  final Map<String, dynamic> creative;
  final DateTime startsAt;
  final DateTime endsAt;

  // Creative helper properties
  String get title => (creative['title'] ?? '') as String;
  String get headline => (creative['headline'] ?? '') as String;
  String get ctaText => (creative['cta_text'] ?? '') as String;
  String get ctaUrl => (creative['cta_url'] ?? '') as String;
  String get bgColor => (creative['bg_color'] ?? '#0D1924') as String;
}

class StandsRepository {
  StandsRepository(this._client);
  // S120 — c'était `dynamic`. Le type existe (`SupabaseClient`), il n'était
  // simplement pas écrit : 18 des 44 avertissements `avoid_dynamic_calls` de
  // l'app venaient de ces deux lignes. Un client non typé, c'est chaque
  // `.from(...).select(...)` hors du regard du compilateur.
  final SupabaseClient _client;

  Future<List<Stand>> getActiveStands(String zone) async {
    final response =
        await _client.rpc<dynamic>('get_active_stands', params: {'p_zone': zone});
    final data = response as List<dynamic>;
    return data
        .map((json) => Stand.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<void> trackImpression(String bookingId, {String? source}) async {
    await _client.rpc<dynamic>(
      'track_stand_impression',
      params: {
        'p_booking_id': bookingId,
        'p_source': source,
      },
    );
  }

  Future<void> trackClick(String bookingId,
      {String destinationType = 'profile'}) async {
    await _client.rpc<dynamic>(
      'track_stand_click',
      params: {
        'p_booking_id': bookingId,
        'p_destination_type': destinationType,
      },
    );
  }

  /// Server-computed effective stand price (LAW-26: server is the truth).
  /// `duration` must be one of `'24h' | '7d' | '30d'`. Returns null on
  /// unknown slot/duration so the caller can fall back to the static
  /// `stand_slots.price_*_usd` row without crashing the booking flow.
  Future<StandPricing?> computeStandPrice({
    required String slotId,
    String duration = '24h',
  }) async {
    try {
      final raw = await _client.rpc<dynamic>(
        'compute_stand_price_v1',
        params: {
          'p_slot_id': slotId,
          'p_duration': duration,
        },
      );
      if (raw is Map && raw['success'] == true) {
        return StandPricing.fromRpc(
          raw is Map<String, dynamic> ? raw : raw.cast<String, dynamic>(),
        );
      }
      return null;
    } on Object {
      // Pricing UI must never block the rest of the booking screen.
      return null;
    }
  }

  /// Cheap read of every (slot × duration) effective price for the
  /// `/boost` listing or a future "compare slots" screen.
  Future<List<StandPricing>> listEffectivePricing({
    String? preferredLocale,
  }) async {
    try {
      final response = await _client.from('v_effective_stand_price').select();
      final data = response as List<dynamic>;
      return data
          .map(
            (row) => StandPricing.fromView(
              row as Map<String, dynamic>,
              preferredLocale: preferredLocale,
            ),
          )
          .toList();
    } on Object {
      return const <StandPricing>[];
    }
  }

  /// S80.1: Fetch visibility metrics for a stand slot (30-day rolling).
  /// Returns estimated impressions, clicks, and CTR based on historical
  /// data for this slot. Returns null if insufficient data.
  Future<StandVisibilityMetrics?> getSlotVisibilityMetrics(
      String slotId) async {
    try {
      final raw = await _client.rpc<dynamic>(
        'get_stand_slot_visibility_v1',
        params: {'p_slot_id': slotId},
      );
      if (raw is Map<String, dynamic>) {
        if (raw['has_data'] == true) {
          return StandVisibilityMetrics.fromRpc(raw);
        }
      } else if (raw is Map) {
        final data = raw.cast<String, dynamic>();
        if (data['has_data'] == true) {
          return StandVisibilityMetrics.fromRpc(data);
        }
      }
      return null;
    } on Object {
      return null;
    }
  }
}

final standsRepositoryProvider = Provider<StandsRepository>((ref) {
  return StandsRepository(ref.watch(supabaseClientProvider));
});

final activeStandsProvider =
    FutureProvider.family<List<Stand>, String>((ref, zone) {
  return ref.demoData(
    demo: () => DemoFixtures.standsForZone(zone).map(Stand.fromJson).toList(),
    live: () => ref.watch(standsRepositoryProvider).getActiveStands(zone),
  );
});

/// Lookup an effective stand price (slot + duration). autoDispose so
/// pricing badges don't pin Riverpod state across navigation.
final standEffectivePriceProvider = FutureProvider.family
    .autoDispose<StandPricing?, ({String slotId, String duration})>(
  (ref, args) {
    return ref.watch(standsRepositoryProvider).computeStandPrice(
          slotId: args.slotId,
          duration: args.duration,
        );
  },
);

/// S80.1: Visibility metrics for a stand slot (30-day rolling average).
final standVisibilityMetricsProvider =
    FutureProvider.family.autoDispose<StandVisibilityMetrics?, String>(
  (ref, slotId) {
    return ref.watch(standsRepositoryProvider).getSlotVisibilityMetrics(slotId);
  },
);

/// S80.1: Estimated visibility data for a stand slot.
class StandVisibilityMetrics {
  const StandVisibilityMetrics({
    required this.impressions30d,
    required this.clicks30d,
    required this.ctrPercent,
    required this.activeBookings30d,
  });

  factory StandVisibilityMetrics.fromRpc(Map<String, dynamic> json) {
    return StandVisibilityMetrics(
      impressions30d: (json['impressions_30d'] as num?)?.toInt() ?? 0,
      clicks30d: (json['clicks_30d'] as num?)?.toInt() ?? 0,
      ctrPercent: (json['ctr_percent'] as num?)?.toDouble() ?? 0.0,
      activeBookings30d: (json['active_bookings_30d'] as num?)?.toInt() ?? 0,
    );
  }

  final int impressions30d;
  final int clicks30d;
  final double ctrPercent;
  final int activeBookings30d;
}
