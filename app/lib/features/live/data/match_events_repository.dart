import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/models/match_event.dart';

class MatchEventsRepository {
  /// Returns history for a specific match
  Future<List<MatchEvent>> getMatchEvents(String matchId) async {
    // Mock simulation logic
    final seed = matchId.hashCode;
    return [
      MatchEvent(
        id: 'e1',
        type: MatchEventType.goal,
        minute: 12 + (seed % 10),
        isHomeTeam: true,
        playerName: 'Achraf Hakimi',
        assistName: 'Ousmane Dembélé',
      ),
      MatchEvent(
        id: 'e2',
        type: MatchEventType.yellowCard,
        minute: 45 + (seed % 5),
        isHomeTeam: false,
        playerName: 'Marco Verratti',
      ),
      MatchEvent(
        id: 'e3',
        type: MatchEventType.substitution,
        minute: 65,
        isHomeTeam: true,
        playerName: 'Kylian Mbappé',
        description: 'OUT: Bradley Barcola',
      ),
      MatchEvent(
        id: 'e4',
        type: MatchEventType.varCheck,
        minute: 72,
        isHomeTeam: false,
        description: 'PÉNALTY ANNULÉ APRÈS VAR',
      ),
      MatchEvent(
        id: 'e5',
        type: MatchEventType.goal,
        minute: 88,
        isHomeTeam: false,
        playerName: 'Lionel Messi',
        description: 'Coup franc direct magistral',
      ),
    ]..sort((a, b) => b.minute.compareTo(a.minute)); // Recents first
  }
}

final matchEventsRepositoryProvider = Provider<MatchEventsRepository>((ref) {
  return MatchEventsRepository();
});

final matchEventsProvider = FutureProvider.family<List<MatchEvent>, String>((ref, matchId) {
  return ref.watch(matchEventsRepositoryProvider).getMatchEvents(matchId);
});

