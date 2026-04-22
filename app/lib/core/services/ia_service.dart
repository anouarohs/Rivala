import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

// ignore: one_member_abstracts
abstract class IAService {
  /// Fetches a tactical analysis of the match.
  Future<Map<String, dynamic>> getAnalysis({
    required String matchId,
    required String homeTeam,
    required String awayTeam,
    required String currentScore,
    required int minute,
  });
}

/// Real Implementation calling Supabase Edge Function
class SupabaseIAService implements IAService {
  SupabaseIAService(this._ref);
  final Ref _ref;

  @override
  Future<Map<String, dynamic>> getAnalysis({
    required String matchId,
    required String homeTeam,
    required String awayTeam,
    required String currentScore,
    required int minute,
  }) async {
    final supabase = _ref.read(supabaseClientProvider);

    try {
      final response = await supabase.functions.invoke(
        'ia-analyst',
        body: {
          'matchId': matchId,
          'homeTeam': homeTeam,
          'awayTeam': awayTeam,
          'currentScore': currentScore,
          'minute': minute,
        },
      );

      if (response.status != 200) {
        throw Exception('IA Analysis Failed: ${response.status}');
      }

      return response.data as Map<String, dynamic>;
    } on Exception catch (e) {
      if (kDebugMode) debugPrint('⚠️ [IA] Function error: $e');
      // Fallback to minimal mock-like data
      return {
        'insight': "L'Oracle Rivala analyse les flux de données...",
        'win_probability_home': 0.5,
        'momentum': 'balanced',
      };
    }
  }
}

/// Fallback Mock Implementation
class MockIAService implements IAService {
  @override
  Future<Map<String, dynamic>> getAnalysis({
    required String matchId,
    required String homeTeam,
    required String awayTeam,
    required String currentScore,
    required int minute,
  }) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    return {
      'insight':
          "L'Arène analyse une domination de $homeTeam. Le momentum est en faveur de l'attaque.",
      'win_probability_home': 0.65,
      'momentum': 'home',
    };
  }
}

final iaServiceProvider = Provider<IAService>((ref) {
  final isReal =
      ref.watch(featureFlagProvider('ia_analyst_real')).valueOrNull == 'true';
  return isReal ? SupabaseIAService(ref) : MockIAService();
});
