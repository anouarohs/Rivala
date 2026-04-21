import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/supabase_provider.dart';

class Stand {
  final String id;
  final String slotCode;
  final String zone;
  final String tipsterId;
  final String tipsterName;
  final String? tipsterAvatar;
  final Map<String, dynamic> creative;
  final DateTime startsAt;
  final DateTime endsAt;

  Stand({
    required this.id,
    required this.slotCode,
    required this.zone,
    required this.tipsterId,
    required this.tipsterName,
    this.tipsterAvatar,
    required this.creative,
    required this.startsAt,
    required this.endsAt,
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
    final List<dynamic> data = response as List<dynamic>;
    return data.map((json) => Stand.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<void> trackImpression(String bookingId, {String? source}) async {
    await _client.rpc('track_stand_impression', params: {
      'p_booking_id': bookingId,
      'p_source': source,
    });
  }

  Future<void> trackClick(String bookingId, {String destinationType = 'profile'}) async {
    await _client.rpc('track_stand_click', params: {
      'p_booking_id': bookingId,
      'p_destination_type': destinationType,
    });
  }
}

final standsRepositoryProvider = Provider<StandsRepository>((ref) {
  return StandsRepository(ref.watch(supabaseClientProvider));
});

final activeStandsProvider = FutureProvider.family<List<Stand>, String>((ref, zone) {
  return ref.watch(standsRepositoryProvider).getActiveStands(zone);
});

