import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/features/missions/data/wheel_exception.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class WheelEligibility {
  WheelEligibility({
    required this.canSpinFree,
    required this.nextFreeSpinAt,
    required this.totalSpins,
  });

  factory WheelEligibility.fromJson(Map<String, dynamic> json) {
    return WheelEligibility(
      canSpinFree: json['can_spin_free'] as bool,
      nextFreeSpinAt: DateTime.parse(json['next_free_spin_at'] as String),
      totalSpins: json['total_spins'] as int,
    );
  }

  final bool canSpinFree;
  final DateTime nextFreeSpinAt;
  final int totalSpins;
}

class WheelSpinResult {
  WheelSpinResult({
    required this.segmentIndex,
    required this.prizeType,
    required this.prizeValue,
    required this.isPaid,
    required this.balanceAfter,
  });

  factory WheelSpinResult.fromJson(Map<String, dynamic> json) {
    return WheelSpinResult(
      segmentIndex: json['segment_index'] as int,
      prizeType: json['prize_type'] as String,
      prizeValue: json['prize_value'] as int,
      isPaid: json['is_paid'] as bool,
      balanceAfter: json['balance_after'] as int,
    );
  }

  final int segmentIndex;
  final String prizeType;
  final int prizeValue;
  final bool isPaid;
  final int balanceAfter;
}

class WheelRepository {
  WheelRepository(this._client);
  final SupabaseClient _client;

  Future<WheelEligibility> getEligibility(String userId) async {
    final response = await _client.rpc<Map<String, dynamic>>(
      'get_user_wheel_eligibility',
      params: {'u_id': userId},
    );
    return WheelEligibility.fromJson(response);
  }

  Future<WheelSpinResult> spin({bool adBonus = false}) async {
    final response = await _client.functions.invoke(
      'wheel-engine',
      body: {'ad_bonus': adBonus},
    );

    if (response.status != 200) {
      final data = response.data;
      if (data is Map && data['error'] != null) {
        throw WheelException.fromServerError(data['error'] as Object);
      }
      throw const WheelException(code: WheelErrorCode.internalError);
    }

    return WheelSpinResult.fromJson(response.data as Map<String, dynamic>);
  }
}

final wheelRepositoryProvider = Provider<WheelRepository>((ref) {
  return WheelRepository(ref.watch(supabaseClientProvider));
});

final wheelEligibilityProvider =
    FutureProvider.family<WheelEligibility, String>((ref, userId) {
  return ref.watch(wheelRepositoryProvider).getEligibility(userId);
});
