import 'package:flutter_riverpod/flutter_riverpod.dart';

class ArenaPulseEvent {

  ArenaPulseEvent({
    required this.text,
    required this.type,
    this.userAvatarId,
  });
  final String text;
  final String type; // 'win', 'ia', 'voice', 'info', 'social'
  final String? userAvatarId;
}

final arenaPulseProvider = Provider<List<ArenaPulseEvent>>((ref) {
  return [
    ArenaPulseEvent(text: 'NASSER67 VIENT DE REMPORTER 1200 COINS !', type: 'win', userAvatarId: 'ultra_fan'),
    ArenaPulseEvent(text: 'IA ANALYST : 82% DE CONFIANCE POUR BOTAFOGO', type: 'ia'),
    ArenaPulseEvent(text: 'ZIZOU_MA VIENT DE REJOINDRE LE DIAMOND STAND', type: 'social', userAvatarId: 'lion_atlas'),
    ArenaPulseEvent(text: "NOUVEAU BADGE 'LEGEND' DÉBLOQUÉ PAR THE_WALL", type: 'win', userAvatarId: 'wall_keeper'),
    ArenaPulseEvent(text: "IBRA_KADABRA PRÉDIT UN 3-0 DANS L'ARENA CUP", type: 'social', userAvatarId: 'panzer_de'),
    ArenaPulseEvent(text: "SALON VOCAL 'ULTRA FAN' EST MAINTENANT LIVE", type: 'voice'),
    ArenaPulseEvent(text: "L'ARÈNE RIVALA EST DÉSORMAIS EN V1.0.0-BETA.2", type: 'info'),
    ArenaPulseEvent(text: 'TOP RIVAL DU JOUR : MOHAMED_PSG (#1 GLOBAL)', type: 'win', userAvatarId: 'gentleman_uk'),
  ];
});

