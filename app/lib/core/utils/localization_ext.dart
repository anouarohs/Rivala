import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/models/chat_room.dart';

extension LocalizationContext on BuildContext {
  /// Returns the current language code (e.g., 'fr', 'ar', 'en')
  String get languageCode => locale.languageCode;

  /// Returns true if the current locale is Arabic (RTL)
  bool get isAr => languageCode == 'ar';

  /// Helper to get localized names from models with falling back to EN
  String getLocalizedName(Map<String, dynamic> model, String baseKey) {
    final localized = model['${baseKey}_$languageCode'] as String?;
    if (localized != null && localized.isNotEmpty) return localized;
    return model['${baseKey}_en'] as String? ?? model[baseKey] as String? ?? '';
  }

  String getLocalizedHomeTeamName(RivalaMatch match) {
    final code = languageCode;
    if (code == 'ar') return match.homeTeamNameAr ?? match.homeTeamNameEn ?? '';
    if (code == 'fr') return match.homeTeamNameFr ?? match.homeTeamNameEn ?? '';
    return match.homeTeamNameEn ?? '';
  }

  String getLocalizedAwayTeamName(RivalaMatch match) {
    final code = languageCode;
    if (code == 'ar') return match.awayTeamNameAr ?? match.awayTeamNameEn ?? '';
    if (code == 'fr') return match.awayTeamNameFr ?? match.awayTeamNameEn ?? '';
    return match.awayTeamNameEn ?? '';
  }

  String getLocalizedLeagueName(RivalaMatch match) {
    final code = languageCode;
    if (code == 'ar') return match.leagueNameAr ?? match.leagueNameEn ?? '';
    if (code == 'fr') return match.leagueNameFr ?? match.leagueNameEn ?? '';
    return match.leagueNameEn ?? '';
  }

  String getLocalizedChatRoomName(ChatRoom room) {
    final code = languageCode;
    if (code == 'ar') return room.nameAr ?? room.nameEn ?? room.scope ?? '';
    if (code == 'fr') return room.nameFr ?? room.nameEn ?? room.scope ?? '';
    return room.nameEn ?? room.scope ?? '';
  }
}

