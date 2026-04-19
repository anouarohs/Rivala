import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/services/ia_service.dart';

class IAAnalystRepository {
  IAAnalystRepository(this._iaService);

  final IAService _iaService;

  /// Simulates a streaming typewriter effect of insights via the IA Service
  Stream<String> watchLiveInsight(String matchId) {
    return _iaService.streamAnalysis(matchId);
  }

  Future<double> getWinProbability(String matchId) {
    return _iaService.getWinProbability(matchId);
  }
}

final iaAnalystRepositoryProvider = Provider<IAAnalystRepository>((ref) {
  return IAAnalystRepository(ref.watch(iaServiceProvider));
});

final insightStreamProvider = StreamProvider.family<String, String>((ref, matchId) {
  return ref.watch(iaAnalystRepositoryProvider).watchLiveInsight(matchId);
});

final winProbabilityProvider = FutureProvider.family<double, String>((ref, matchId) {
  return ref.watch(iaAnalystRepositoryProvider).getWinProbability(matchId);
});
