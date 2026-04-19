import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class IAAnalystRepository {
  final List<String> _templates = [
    "L'équipe à domicile domine la possession (62%) mais l'Arène détecte un manque de verticalité. Bloc adverse très compact.",
    "Alerte Tactique : Le pressing haut de l'équipe visiteuse commence à fatiguer. Opportunité de contre-attaque imminente.",
    "Données Deep Muse : La précision des passes dans le dernier tiers a chuté de 15%. Un changement tactique est suggéré.",
    "Impact du Crowd : Le volume sonore de l'Arène augmente. Momentum psychologique en faveur de l'équipe qui attaque.",
    "Observation d'Elite : Le meneur de jeu adverse est isolé par le double pivot. La lecture du jeu est excellente.",
  ];

  /// Simulates a streaming typewriter effect of insights
  Stream<String> watchLiveInsight(String matchId) async* {
    // Pick a template based on the matchId hash or logic
    final template = _templates[matchId.hashCode % _templates.length];
    
    String currentText = "";
    for (int i = 0; i < template.length; i++) {
      await Future.delayed(const Duration(milliseconds: 30));
      currentText += template[i];
      yield currentText;
    }
  }
}

final iaAnalystRepositoryProvider = Provider<IAAnalystRepository>((ref) {
  return IAAnalystRepository();
});

final insightStreamProvider = StreamProvider.family<String, String>((ref, matchId) {
  return ref.watch(iaAnalystRepositoryProvider).watchLiveInsight(matchId);
});
