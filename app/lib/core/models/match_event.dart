enum MatchEventType {
  goal,
  yellowCard,
  redCard,
  substitution,
  varCheck,
  penalty,
}

class MatchEvent {
  final String id;
  final MatchEventType type;
  final int minute;
  final String? playerName;
  final String? assistName;
  final bool isHomeTeam;
  final String? description;

  MatchEvent({
    required this.id,
    required this.type,
    required this.minute,
    required this.isHomeTeam,
    this.playerName,
    this.assistName,
    this.description,
  });

  factory MatchEvent.mock({
    required String id,
    required MatchEventType type,
    required int minute,
    required bool isHomeTeam,
    String? playerName,
    String? assistName,
    String? description,
  }) {
    return MatchEvent(
      id: id,
      type: type,
      minute: minute,
      isHomeTeam: isHomeTeam,
      playerName: playerName,
      assistName: assistName,
      description: description,
    );
  }
}
