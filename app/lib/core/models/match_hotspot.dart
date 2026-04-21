import 'package:flutter/material.dart';

class MatchHotspot {
  const MatchHotspot({
    required this.matchId,
    required this.cityName,
    required this.relativePosition,
    this.heatLevel = 0.5,
    this.isLive = false,
  });

  final String matchId;
  final String cityName;
  final Offset relativePosition; // Offset(x, y) where x, y are between 0 and 1
  final double heatLevel;
  final bool isLive;
}

