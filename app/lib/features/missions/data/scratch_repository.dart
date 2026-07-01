import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

/// S75.6 — Scratch Card repository.

class ScratchResult {
  const ScratchResult({
    required this.tier,
    required this.coinsWon,
    required this.alreadyScratched,
    this.balanceAfter,
  });

  factory ScratchResult.fromJson(Map<String, dynamic> json) {
    return ScratchResult(
      tier: json['tier'] as String,
      coinsWon: json['coins_won'] as int,
      alreadyScratched: json['already_scratched'] as bool? ?? false,
      balanceAfter: json['balance_after'] as int?,
    );
  }

  final String tier; // zero, small, medium, large, jackpot
  final int coinsWon;
  final bool alreadyScratched;
  final int? balanceAfter;
}

class ScratchRepository {
  ScratchRepository(this._client);
  final SupabaseClient _client;

  /// Scratch a new card. Generates a unique session_id per attempt.
  Future<ScratchResult> scratch({
    required bool isFree,
    bool adBonus = false,
  }) async {
    final sessionId = const Uuid().v4();

    final response = await _client.functions.invoke(
      'scratch-card-engine',
      body: {
        'session_id': sessionId,
        'is_free': isFree,
        'ad_bonus': adBonus,
      },
    );

    if (response.status != 200) {
      final data = response.data;
      if (data is Map && data['error'] != null) {
        final errObj = data['error'];
        final code = errObj is Map ? errObj['code'] as String? : null;
        throw ScratchException(code ?? 'SCRATCH_INTERNAL_ERROR');
      }
      throw const ScratchException('SCRATCH_INTERNAL_ERROR');
    }

    return ScratchResult.fromJson(response.data as Map<String, dynamic>);
  }
}

class ScratchException implements Exception {
  const ScratchException(this.code);
  final String code;

  @override
  String toString() => 'ScratchException($code)';
}

final scratchRepositoryProvider = Provider<ScratchRepository>((ref) {
  return ScratchRepository(ref.watch(supabaseClientProvider));
});
