import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class IAService {
  /// Streams a tactical analysis of the match.
  Stream<String> streamAnalysis(String matchId);
  
  /// Returns the current win probability for the home team.
  Future<double> getWinProbability(String matchId);
}

class MockIAService implements IAService {
  final List<String> _insights = [
    "L'Arène analyse un déséquilibre dans le couloir gauche. L'équipe à domicile exploite 72% de ses attaques via cet axe.",
    "Intelligence Tactique : Le bloc défensif adverse s'étire. Une transition rapide pourrait être fatale dans les 5 prochaines minutes.",
    "Données Deep Muse : La fatigue commence à impacter la précision des tirs (chute de 12%). Le momentum est incertain.",
    "Diagnostic d'Elite : Le meneur de jeu est sous haute surveillance. Sa zone d'influence a été réduite de 40% par le pressing.",
    "Observation Magistrale : Le rythme du match s'accélère. L'Arène détecte une hausse de l'agressivité dans les duels aériens.",
  ];

  @override
  Stream<String> streamAnalysis(String matchId) async* {
    // Pick a deterministic insight for the matchId
    final text = _insights[matchId.hashCode % _insights.length];
    
    // Simulate "Cognitive Thought" delay
    await Future.delayed(const Duration(seconds: 1));
    
    String current = "";
    for (int i = 0; i < text.length; i++) {
      await Future.delayed(const Duration(milliseconds: 25));
      current += text[i];
      yield current;
    }
  }

  @override
  Future<double> getWinProbability(String matchId) async {
    // Random but stable probability for the session
    return 0.45 + (0.35 * (matchId.hashCode % 100) / 100);
  }
}

final iaServiceProvider = Provider<IAService>((ref) {
  return MockIAService();
});
