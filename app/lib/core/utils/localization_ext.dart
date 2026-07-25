import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:rivala/core/models/chat_room.dart';
import 'package:rivala/core/models/match.dart';

/// Shape of a dotted i18n key ("missions.onboarding.first_pick.title").
/// Deliberately strict so human copy can never match it.
final RegExp _i18nKeyShape = RegExp(r'^[a-z][a-z0-9_]*(\.[a-z0-9_]+)+$');

extension LocalizationContext on BuildContext {
  /// Returns the current language code (e.g., 'fr', 'ar', 'en').
  ///
  /// S116 — falls back to 'en' when the EasyLocalization provider is not in
  /// the tree (goldens, isolated widget tests) instead of throwing a null
  /// check. EN is the primary language, so the fallback is also the correct
  /// production default — a widget should never crash for want of a locale.
  String get languageCode {
    try {
      return locale.languageCode;
    } on Object {
      return 'en';
    }
  }

  /// Returns true if the current locale is Arabic (RTL)
  bool get isAr => languageCode == 'ar';

  /// Helper to get localized names from models with falling back to EN.
  ///
  /// S118 — the value may be either literal copy ("Make your first pick") or
  /// an i18n KEY. `0089_first_day_missions.sql` deliberately seeds keys into
  /// `name_fr/name_en/name_ar` ("the Flutter app already resolves them via
  /// easy_localization", per its header) — but that resolving half was never
  /// implemented, so the Games hub rendered the literal string
  /// `missions.onboarding.first_pick.title`. [_resolveIfKey] closes the loop.
  String getLocalizedName(Map<String, dynamic> model, String baseKey) {
    final localized = model['${baseKey}_$languageCode'] as String?;
    if (localized != null && localized.isNotEmpty) {
      return _resolveIfKey(localized);
    }
    final fallback =
        model['${baseKey}_en'] as String? ?? model[baseKey] as String?;
    return fallback == null ? '' : _resolveIfKey(fallback);
  }

  /// Translates [value] when it is shaped like a dotted i18n key, otherwise
  /// returns it untouched. Human copy never matches: the shape demands
  /// lowercase `a-z0-9_` segments joined by dots, so anything containing a
  /// space, an accent, an uppercase letter or Arabic script passes through.
  /// A key that has no entry in the bundle resolves to itself, i.e. exactly
  /// today's behaviour — this can only improve a screen, never regress one.
  String _resolveIfKey(String value) =>
      _i18nKeyShape.hasMatch(value) ? value.tr() : value;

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
    if (code == 'ar') return room.nameAr ?? room.nameEn ?? room.scope;
    if (code == 'fr') return room.nameFr ?? room.nameEn ?? room.scope;
    return room.nameEn ?? room.scope;
  }
}

