import 'package:flutter_riverpod/flutter_riverpod.dart';

class ArenaPulseEvent {
  final String text;
  final String type; // 'win', 'ia', 'voice', 'info'

  ArenaPulseEvent({required this.text, required this.type});
}

final arenaPulseProvider = Provider<List<ArenaPulseEvent>>((ref) {
  return [
    ArenaPulseEvent(text: "NASSER67 VIENT DE REMPORTER 1200 COINS !", type: 'win'),
    ArenaPulseEvent(text: "IA ANALYST : 82% DE CONFIANCE POUR LE BOTAFOGO", type: 'ia'),
    ArenaPulseEvent(text: "SALON VOCAL 'ULTRA FAN' EST MAINTENANT LIVE", type: 'voice'),
    ArenaPulseEvent(text: "NOUVEAU BADGE 'LEGEND' DÉBLOQUÉ PAR ZIZOU_MA", type: 'win'),
    ArenaPulseEvent(text: "L'ARÈNE RIVALA EST DÉSORMAIS DISPONIBLE EN V1.0.0", type: 'info'),
    ArenaPulseEvent(text: "PRÉDICTION : MATCH NUL DÉTECTÉ PAR LE SMART BRAIN", type: 'ia'),
    ArenaPulseEvent(text: "TOP RIVAL DU JOUR : MOHAMED_PSG (#1 GLOBAL)", type: 'win'),
  ];
});
