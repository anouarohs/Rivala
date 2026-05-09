import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/models/stand_pricing.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

class Stand {

  Stand({
    required this.id,
    required this.slotCode,
    required this.zone,
    required this.tipsterId,
    required this.tipsterName,
    required this.creative, required this.startsAt, required this.endsAt, this.tipsterAvatar,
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
  final dynamic _client;

  Future<List<Stand>> getActiveStands(String zone) async {
    final response = await _client.rpc('get_active_stands', params: {'p_zone': zone});
    final data = response as List<dynamic>;
    return data.map((json) => Stand.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<void> trackImpression(String bookingId, {String? source}) async {
    await _client.rpc('track_stand_impression', params: {
      'p_booking_id': bookingId,
      'p_source': source,
    },);
  }

  Future<void> trackClick(String bookingId, {String destinationType = 'profile'}) async {
    await _client.rpc('track_stand_click', params: {
      'p_booking_id': bookingId,
      'p_destination_type': destinationType,
    },);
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
      final raw = await _client.rpc(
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
      final response =
          await _client.from('v_effective_stand_price').select();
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
}

final standsRepositoryProvider = Provider<StandsRepository>((ref) {
  return StandsRepository(ref.watch(supabaseClientProvider));
});

final activeStandsProvider = FutureProvider.family<List<Stand>, String>((ref, zone) {
  return ref.watch(standsRepositoryProvider).getActiveStands(zone);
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
