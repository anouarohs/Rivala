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
      id: json['id'],
      slotCode: json['slot_code'],
      zone: json['zone'],
      tipsterId: json['tipster_id'],
      tipsterName: json['tipster_name'],
      tipsterAvatar: json['tipster_avatar'],
      creative: Map<String, dynamic>.from(json['creative']),
      startsAt: DateTime.parse(json['starts_at']),
      endsAt: DateTime.parse(json['ends_at']),
    );
  }

  // Creative helper properties
  String get title => creative['title'] ?? '';
  String get headline => creative['headline'] ?? '';
  String get ctaText => creative['cta_text'] ?? '';
  String get ctaUrl => creative['cta_url'] ?? '';
  String get bgColor => creative['bg_color'] ?? '#0D1924';
}

class StandsRepository {
  StandsRepository(this._client);
  final dynamic _client;

  Future<List<Stand>> getActiveStands(String zone) async {
    final response = await _client.rpc('get_active_stands', params: {'p_zone': zone});
    final List<dynamic> data = response as List<dynamic>;
    return data.map((json) => Stand.fromJson(json)).toList();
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
