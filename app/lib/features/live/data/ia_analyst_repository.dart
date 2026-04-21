import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/services/ia_service.dart';

class IAAnalystRepository {
  IAAnalystRepository(this._iaService);

  final IAService _iaService;

  /// Fetch full tactical analysis from the IA Service
  Future<Map<String, dynamic>> getTacticalAnalysis({
    required String matchId,
    required String homeTeam,
    required String awayTeam,
    required String currentScore,
    required int minute,
  }) {
    return _iaService.getAnalysis(
      matchId: matchId,
      homeTeam: homeTeam,
      awayTeam: awayTeam,
      currentScore: currentScore,
      minute: minute,
    );
  }
}

final iaAnalystRepositoryProvider = Provider<IAAnalystRepository>((ref) {
  return IAAnalystRepository(ref.watch(iaServiceProvider));
});

/// World Cup 2026 Ready: Unified tactical analysis provider
/// Takes matchId as String for proper equality comparison
final iaAnalysisProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, matchId) {
  return ref.watch(iaAnalystRepositoryProvider).getTacticalAnalysis(
    matchId: matchId,
    homeTeam: '',
    awayTeam: '',
    currentScore: '0-0',
    minute: 0,
  );
});

