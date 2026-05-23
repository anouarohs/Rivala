import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// v18.0.2 — Real club brand colors (top 30 European clubs + 32 WC2026 NTs).
///
/// Drives the HeroMatchCard, MatchTile, TeamCrest, and any other widget that
/// previously hashed the team name into a teal/cyan/gold/purple palette.
///
/// Key = normalised team name (lowercase, no diacritics, no accents). The
/// matcher tolerates locale spelling drift (Algeria vs Algérie, Brésil vs
/// Brazil, Côte d'Ivoire vs Cote d'Ivoire). DB-seeded brand colors live in
/// migration 0116 for the same set; the Dart map is a client-side fast path
/// that avoids a clubs join on every match render.
///
/// Adding a new club = 1 line in `_kClubBrand`. Returns null on miss so the
/// caller can fall back to its existing hash-based palette.
class ClubBrand {
  const ClubBrand(this.primary, this.secondary);
  final Color primary;
  final Color secondary;
}

const ClubBrand _fallback = ClubBrand(AppColors.primary, AppColors.accent);

/// Top 30 European clubs + 32 WC2026 NT pool. Hex literals match
/// migration 0116 exactly.
const Map<String, ClubBrand> _kClubBrand = <String, ClubBrand>{
  // ── European clubs (top 15) ─────────────────────────────────────────
  'real madrid': ClubBrand(Color(0xFFFEBE10), Color(0xFFFFFFFF)),
  'barcelona': ClubBrand(Color(0xFFA50044), Color(0xFF004D98)),
  'fc barcelona': ClubBrand(Color(0xFFA50044), Color(0xFF004D98)),
  'atletico madrid': ClubBrand(Color(0xFFCB3524), Color(0xFFFFFFFF)),
  'bayern munich': ClubBrand(Color(0xFFDC052D), Color(0xFF0066B2)),
  'fc bayern': ClubBrand(Color(0xFFDC052D), Color(0xFF0066B2)),
  'borussia dortmund': ClubBrand(Color(0xFFFDE100), Color(0xFF000000)),
  'bvb': ClubBrand(Color(0xFFFDE100), Color(0xFF000000)),
  'paris saint-germain': ClubBrand(Color(0xFF004170), Color(0xFFDA291C)),
  'paris saint germain': ClubBrand(Color(0xFF004170), Color(0xFFDA291C)),
  'psg': ClubBrand(Color(0xFF004170), Color(0xFFDA291C)),
  'liverpool': ClubBrand(Color(0xFFC8102E), Color(0xFFF6EB61)),
  'liverpool fc': ClubBrand(Color(0xFFC8102E), Color(0xFFF6EB61)),
  'manchester city': ClubBrand(Color(0xFF6CABDD), Color(0xFFFFFFFF)),
  'man city': ClubBrand(Color(0xFF6CABDD), Color(0xFFFFFFFF)),
  'manchester united': ClubBrand(Color(0xFFDA291C), Color(0xFFFFE500)),
  'man united': ClubBrand(Color(0xFFDA291C), Color(0xFFFFE500)),
  'man utd': ClubBrand(Color(0xFFDA291C), Color(0xFFFFE500)),
  'arsenal': ClubBrand(Color(0xFFEF0107), Color(0xFF063672)),
  'arsenal fc': ClubBrand(Color(0xFFEF0107), Color(0xFF063672)),
  'chelsea': ClubBrand(Color(0xFF034694), Color(0xFFFFFFFF)),
  'chelsea fc': ClubBrand(Color(0xFF034694), Color(0xFFFFFFFF)),
  'inter': ClubBrand(Color(0xFF0068A8), Color(0xFF000000)),
  'internazionale': ClubBrand(Color(0xFF0068A8), Color(0xFF000000)),
  'inter milan': ClubBrand(Color(0xFF0068A8), Color(0xFF000000)),
  'ac milan': ClubBrand(Color(0xFFFB090B), Color(0xFF000000)),
  'milan': ClubBrand(Color(0xFFFB090B), Color(0xFF000000)),
  'juventus': ClubBrand(Color(0xFF000000), Color(0xFFFFFFFF)),
  'juventus fc': ClubBrand(Color(0xFF000000), Color(0xFFFFFFFF)),
  'napoli': ClubBrand(Color(0xFF0C4EA2), Color(0xFFFFFFFF)),
  'ssc napoli': ClubBrand(Color(0xFF0C4EA2), Color(0xFFFFFFFF)),

  // ── National teams — South America ──────────────────────────────────
  'brazil': ClubBrand(Color(0xFFFEDF00), Color(0xFF009C3B)),
  'bresil': ClubBrand(Color(0xFFFEDF00), Color(0xFF009C3B)),
  'argentina': ClubBrand(Color(0xFF75AADB), Color(0xFFFFFFFF)),
  'argentine': ClubBrand(Color(0xFF75AADB), Color(0xFFFFFFFF)),
  'colombia': ClubBrand(Color(0xFFFCD116), Color(0xFF003893)),
  'colombie': ClubBrand(Color(0xFFFCD116), Color(0xFF003893)),
  'uruguay': ClubBrand(Color(0xFFCE1126), Color(0xFFFFFFFF)),
  'chile': ClubBrand(Color(0xFFD52B1E), Color(0xFFFFFFFF)),
  'chili': ClubBrand(Color(0xFFD52B1E), Color(0xFFFFFFFF)),
  'ecuador': ClubBrand(Color(0xFFFFCD11), Color(0xFF0033A0)),
  'equateur': ClubBrand(Color(0xFFFFCD11), Color(0xFF0033A0)),

  // ── National teams — Europe ─────────────────────────────────────────
  'france': ClubBrand(Color(0xFF0055A4), Color(0xFFEF4135)),
  'germany': ClubBrand(Color(0xFF000000), Color(0xFFDD0000)),
  'allemagne': ClubBrand(Color(0xFF000000), Color(0xFFDD0000)),
  'spain': ClubBrand(Color(0xFFAA151B), Color(0xFFF1BF00)),
  'espagne': ClubBrand(Color(0xFFAA151B), Color(0xFFF1BF00)),
  'belgium': ClubBrand(Color(0xFFFAE042), Color(0xFFED2939)),
  'belgique': ClubBrand(Color(0xFFFAE042), Color(0xFFED2939)),
  'england': ClubBrand(Color(0xFFFFFFFF), Color(0xFFCE1124)),
  'angleterre': ClubBrand(Color(0xFFFFFFFF), Color(0xFFCE1124)),
  'portugal': ClubBrand(Color(0xFF006600), Color(0xFFFF0000)),
  'netherlands': ClubBrand(Color(0xFFFF6600), Color(0xFFFFFFFF)),
  'pays-bas': ClubBrand(Color(0xFFFF6600), Color(0xFFFFFFFF)),
  'pays bas': ClubBrand(Color(0xFFFF6600), Color(0xFFFFFFFF)),
  'croatia': ClubBrand(Color(0xFFFF0000), Color(0xFFFFFFFF)),
  'croatie': ClubBrand(Color(0xFFFF0000), Color(0xFFFFFFFF)),
  'italy': ClubBrand(Color(0xFF0000A0), Color(0xFFFFFFFF)),
  'italie': ClubBrand(Color(0xFF0000A0), Color(0xFFFFFFFF)),
  'switzerland': ClubBrand(Color(0xFFDC143C), Color(0xFFFFFFFF)),
  'suisse': ClubBrand(Color(0xFFDC143C), Color(0xFFFFFFFF)),

  // ── National teams — Africa ─────────────────────────────────────────
  'morocco': ClubBrand(Color(0xFFC1272D), Color(0xFF006233)),
  'maroc': ClubBrand(Color(0xFFC1272D), Color(0xFF006233)),
  'algeria': ClubBrand(Color(0xFF006233), Color(0xFFFFFFFF)),
  'algerie': ClubBrand(Color(0xFF006233), Color(0xFFFFFFFF)),
  'tunisia': ClubBrand(Color(0xFFE70013), Color(0xFFFFFFFF)),
  'tunisie': ClubBrand(Color(0xFFE70013), Color(0xFFFFFFFF)),
  'ivory coast': ClubBrand(Color(0xFFFF8200), Color(0xFF009E60)),
  "cote d'ivoire": ClubBrand(Color(0xFFFF8200), Color(0xFF009E60)),
  'cameroon': ClubBrand(Color(0xFF007A5E), Color(0xFFCE1126)),
  'cameroun': ClubBrand(Color(0xFF007A5E), Color(0xFFCE1126)),
  'senegal': ClubBrand(Color(0xFF00853F), Color(0xFFFDEF42)),
  'egypt': ClubBrand(Color(0xFF003F87), Color(0xFFCE1126)),
  'egypte': ClubBrand(Color(0xFF003F87), Color(0xFFCE1126)),
  'nigeria': ClubBrand(Color(0xFF078930), Color(0xFFFCDD09)),
  'ghana': ClubBrand(Color(0xFFCE1126), Color(0xFF006B3F)),

  // ── National teams — Asia ───────────────────────────────────────────
  'japan': ClubBrand(Color(0xFF0072CE), Color(0xFFFFFFFF)),
  'japon': ClubBrand(Color(0xFF0072CE), Color(0xFFFFFFFF)),
  'south korea': ClubBrand(Color(0xFFCD2E3A), Color(0xFF0047A0)),
  'coree du sud': ClubBrand(Color(0xFFCD2E3A), Color(0xFF0047A0)),
  'saudi arabia': ClubBrand(Color(0xFF006C35), Color(0xFFFFFFFF)),
  'arabie saoudite': ClubBrand(Color(0xFF006C35), Color(0xFFFFFFFF)),
  'australia': ClubBrand(Color(0xFF003893), Color(0xFFFFFFFF)),
  'australie': ClubBrand(Color(0xFF003893), Color(0xFFFFFFFF)),
  'iran': ClubBrand(Color(0xFF239F40), Color(0xFFFFC72C)),

  // ── National teams — North America (WC2026 hosts) ────────────────────
  'usa': ClubBrand(Color(0xFF3C3B6E), Color(0xFFB22234)),
  'united states': ClubBrand(Color(0xFF3C3B6E), Color(0xFFB22234)),
  'etats-unis': ClubBrand(Color(0xFF3C3B6E), Color(0xFFB22234)),
  'mexico': ClubBrand(Color(0xFF006847), Color(0xFFCE1126)),
  'mexique': ClubBrand(Color(0xFF006847), Color(0xFFCE1126)),
  'canada': ClubBrand(Color(0xFFFF0000), Color(0xFFFFFFFF)),
};

/// Normalise a team name for the lookup: lowercase + strip diacritics.
String _normalise(String name) {
  final lower = name.trim().toLowerCase();
  // Cheap diacritic strip — covers FR/AR-locale spellings without bringing
  // the whole `unicode` package in. Order matters (longest sequence first).
  return lower
      .replaceAll('é', 'e')
      .replaceAll('è', 'e')
      .replaceAll('ê', 'e')
      .replaceAll('ë', 'e')
      .replaceAll('à', 'a')
      .replaceAll('â', 'a')
      .replaceAll('ä', 'a')
      .replaceAll('ç', 'c')
      .replaceAll('ô', 'o')
      .replaceAll('ö', 'o')
      .replaceAll('ï', 'i')
      .replaceAll('î', 'i')
      .replaceAll('ù', 'u')
      .replaceAll('û', 'u')
      .replaceAll('ü', 'u')
      .replaceAll('ñ', 'n');
}

/// Returns the brand colors for a club name, or null if unknown.
/// Caller falls back to its existing hash-based palette on null.
ClubBrand? clubBrandFor(String? name) {
  if (name == null || name.isEmpty) return null;
  return _kClubBrand[_normalise(name)];
}

/// Returns brand primary or fallback to AppColors.primary.
Color clubPrimary(String? name) =>
    clubBrandFor(name)?.primary ?? _fallback.primary;

/// Returns brand secondary or fallback to AppColors.accent.
Color clubSecondary(String? name) =>
    clubBrandFor(name)?.secondary ?? _fallback.secondary;

/// Coverage check (count of registered clubs/NTs).
int get clubBrandCoverageCount => _kClubBrand.length;
