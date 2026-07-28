import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

enum MatchEventType {
  goal,
  yellowCard,
  redCard,
  substitution,
  varCheck,
  penalty;

  /// S120 — la couleur d'un événement, définie avec l'événement.
  ///
  /// Le ticker live et la timeline du match portaient chacun leur switch.
  /// Ils avaient déjà divergé : un penalty s'affichait teal dans l'un et
  /// ambre dans l'autre, sur le même match, à deux endroits de l'écran.
  ///
  /// Le contrôle VAR n'est PAS violet : le violet appartient à la division
  /// Ultra et à la roue (doctrine de marque). Un VAR se lit « en révision »
  /// — platine neutre, qui ne se confond ni avec le but (teal), ni avec les
  /// cartons (ambre / rouge), ni avec le changement (cyan).
  Color get color => switch (this) {
        MatchEventType.goal => AppColors.primary,
        MatchEventType.yellowCard => AppColors.warning,
        MatchEventType.redCard => AppColors.loss,
        MatchEventType.substitution => AppColors.accent,
        MatchEventType.varCheck => AppColors.silverIcon,
        // Un penalty est une occasion de but, pas un avertissement.
        MatchEventType.penalty => AppColors.primary,
      };
}

class MatchEvent {
  MatchEvent({
    required this.id,
    required this.type,
    required this.minute,
    required this.isHomeTeam,
    this.playerName,
    this.assistName,
    this.description,
  });

  factory MatchEvent.fromJson(
    Map<String, dynamic> json, {
    int? homeTeamId,
    int? awayTeamId,
  }) {
    final teamId = (json['team_id'] as num?)?.toInt();
    final isKnownAway = teamId != null && teamId == awayTeamId;
    return MatchEvent(
      id: json['id'] as String,
      type: _typeFromWire(
        json['type'] as String?,
        json['detail'] as String?,
      ),
      minute: (json['minute'] as num?)?.toInt() ?? 0,
      isHomeTeam: teamId != null && !isKnownAway && teamId == homeTeamId,
      playerName: json['player_name'] as String?,
      assistName: json['assist_player_name'] as String?,
      description: json['detail'] as String?,
    );
  }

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
  final String id;
  final MatchEventType type;
  final int minute;
  final String? playerName;
  final String? assistName;
  final bool isHomeTeam;
  final String? description;

  bool get isGoal => type == MatchEventType.goal;
}

MatchEventType _typeFromWire(String? type, String? detail) {
  final normalizedType = type?.toLowerCase();
  final normalizedDetail = detail?.toLowerCase() ?? '';

  if (normalizedType == 'goal') return MatchEventType.goal;
  if (normalizedType == 'substitution') return MatchEventType.substitution;
  if (normalizedType == 'var') return MatchEventType.varCheck;
  if (normalizedType == 'penalty') return MatchEventType.penalty;
  if (normalizedType == 'card') {
    return normalizedDetail.contains('red')
        ? MatchEventType.redCard
        : MatchEventType.yellowCard;
  }
  return MatchEventType.varCheck;
}

