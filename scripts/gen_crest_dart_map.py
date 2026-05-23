#!/usr/bin/env python3
"""
v18.0.2 — Generate the Dart const map mapping team names to SVG crest assets.

Reads the same Club lists as scripts/gen_club_crests.py so the Dart map and
the SVG bundle never drift apart. Re-run whenever a new club is added.

Output: app/lib/core/branding/club_crest_assets.dart
"""

from __future__ import annotations

import os
import sys
import unicodedata

# Reuse the same data source.
sys.path.insert(0, os.path.dirname(__file__))
from gen_club_crests import (  # type: ignore
    NATIONS, ENG, ESP, GER, ITA, FRA, POR, NED, BEL, SCO, TUR, GRE,
    MAR, DZA, TUN, EGY, CAF_OTHER, GULF, ASIA, LATAM,
)

OUT = os.path.normpath(
    os.path.join(
        os.path.dirname(__file__), "..", "app", "lib", "core", "branding",
        "club_crest_assets.dart",
    )
)


def normalise(name: str) -> str:
    """Match the runtime normaliser: lowercase + diacritic strip."""
    n = unicodedata.normalize("NFD", name)
    stripped = "".join(c for c in n if unicodedata.category(c) != "Mn")
    return stripped.lower().strip()


# Manual aliases extending the canonical name -> slug map. Each entry
# is "alias name" -> "slug" so a single SVG can be referenced via FR + EN
# + AR transliteration variants. Kept here, not in the generator's Club
# data, so the generator stays one-name-one-svg.
EXTRA_ALIASES: dict[str, str] = {
    # Bayern
    "fc bayern": "bayern_munich",
    "bayern": "bayern_munich",
    # Barca
    "fc barcelona": "barcelona",
    "barca": "barcelona",
    # Inter
    "internazionale": "inter_milan",
    "inter": "inter_milan",
    # Real Madrid
    "real": "real_madrid",
    "madrid": "real_madrid",
    # PSG
    "paris saint-germain": "psg",
    "paris saint germain": "psg",
    "paris sg": "psg",
    # Manchester
    "man city": "manchester_city",
    "man united": "manchester_united",
    "man utd": "manchester_united",
    # Tottenham
    "spurs": "tottenham",
    # Other EN
    "wolves": "wolves",
    "wolverhampton wanderers": "wolves",
    # Italian
    "milan": "ac_milan",
    "inter milano": "inter_milan",
    "internazionale milano": "inter_milan",
    "vecchia signora": "juventus",
    # Spanish
    "barca": "barcelona",
    "los blancos": "real_madrid",
    "atletico de madrid": "atletico_madrid",
    "athletic": "athletic_bilbao",
    "athletic club": "athletic_bilbao",
    # Bundesliga
    "bvb": "borussia_dortmund",
    "leverkusen": "bayer_leverkusen",
    "leipzig": "rb_leipzig",
    "gladbach": "borussia_mg",
    "borussia monchengladbach": "borussia_mg",
    "borussia m'gladbach": "borussia_mg",
    "monchengladbach": "borussia_mg",
    "bremen": "werder_bremen",
    "schalke 04": "schalke",
    "fc schalke": "schalke",
    # Ligue 1
    "psg": "psg",
    "paris": "psg",
    "om": "marseille",
    "olympique de marseille": "marseille",
    "olympique marseille": "marseille",
    "ol": "lyon",
    "olympique lyonnais": "lyon",
    "olympique de lyon": "lyon",
    "stade rennais": "rennes",
    "lille": "lille",
    "losc": "lille",
    # Portugal
    "sl benfica": "benfica",
    "fc porto": "porto",
    "sporting cp": "sporting",
    "sporting lisbon": "sporting",
    # Netherlands
    "ajax amsterdam": "ajax",
    "psv eindhoven": "psv",
    # Turkey
    "fenerbahce sk": "fenerbahce",
    "galatasaray sk": "galatasaray",
    "besiktas jk": "besiktas",
    # Greece
    "olympiakos piraeus": "olympiakos",
    "panathinaikos athens": "panathinaikos",
    "aek athens": "aek",
    "paok thessaloniki": "paok",
    # Morocco extras
    "wydad ac": "wydad",
    "wydad casablanca": "wydad",
    "raja casablanca": "raja",
    "raja club athletic": "raja",
    "as far": "frar",
    "as far rabat": "frar",
    "far rabat": "frar",
    "rsb berkane": "rsb",
    "renaissance sportive berkane": "rsb",
    "moghreb tetouan": "mat",
    "mat tetouan": "mat",
    "difaa hassani el jadida": "difaa_jadida",
    "dhj": "difaa_jadida",
    "hassania agadir": "hassania",
    "husa": "hassania",
    "irt": "ittihad_tanger",
    "ittihad de tanger": "ittihad_tanger",
    "mco oujda": "oujda",
    "mouloudia oujda": "oujda",
    "oc khouribga": "youssoufia",
    "ock": "youssoufia",
    "olympic safi": "safi",
    "ocs": "safi",
    "rca zemamra": "rca_zemamra",
    "maghreb fez": "maghreb_fez",
    "mas": "maghreb_fez",
    "mas fes": "maghreb_fez",
    "olympique club youssoufia": "youssoufia_ben",
    # Algeria extras
    "usm alger": "usm_alger",
    "usma": "usm_alger",
    "mc alger": "mca",
    "mouloudia alger": "mca",
    "cr belouizdad": "crb",
    "chabab riadhi belouizdad": "crb",
    "es setif": "essetif",
    "entente sportive setif": "essetif",
    "js kabylie": "kabylie",
    "jsk": "kabylie",
    "paradou ac": "paradou",
    "na hussein dey": "nahd",
    "mc oran": "oran",
    "cs constantine": "constantine",
    "csc": "constantine",
    "usm annaba": "annaba",
    # Tunisia extras
    "esperance tunis": "esperance",
    "espérance tunis": "esperance",
    "espérance sportive tunis": "esperance",
    "espérance de tunis": "esperance",
    "es tunis": "esperance",
    "club africain": "club_africain",
    "ca": "club_africain",
    "etoile sahel": "etoile_sahel",
    "etoile sportive sahel": "etoile_sahel",
    "etoile du sahel": "etoile_sahel",
    "ess": "etoile_sahel",
    "es sahel": "etoile_sahel",
    "cs sfaxien": "css",
    "club sfaxien": "css",
    "us monastir": "us_monastir",
    "usm": "us_monastir",
    "es metlaoui": "metlaoui",
    "as ben guerdane": "ben_guerdane",
    "asbg": "ben_guerdane",
    "es zarzis": "zarzis",
    "etoile sousse": "sousse",
    # Egypt extras
    "al ahly": "al_ahly",
    "ahly cairo": "al_ahly",
    "ahly sc": "al_ahly",
    "el ahly": "al_ahly",
    "zamalek sc": "zamalek",
    "zamalek cairo": "zamalek",
    "pyramids fc": "pyramids",
    "ismaily sc": "ismaily",
    "al masry": "masry",
    "al masry sc": "masry",
    "ittihad alexandria": "ittihad_alex",
    "smouha sc": "smouha",
    "national bank": "national_bank",
    "nbe": "national_bank",
    "ghazl el mahalla": "ghazl_mahalla",
    "ceramica cleopatra": "ceramica",
    "future fc": "future_fc",
    "modern sport": "modern_sport",
    # CAF extras
    "mamelodi sundowns": "mamelodi",
    "kaizer chiefs": "kaizer",
    "orlando pirates": "orlando",
    "supersport united": "supersport",
    "simba sc": "simba",
    "young africans": "yanga",
    "ya": "yanga",
    "kano pillars": "kano",
    "rivers united": "rivers",
    "asante kotoko": "asante",
    "kotoko": "asante",
    "hearts of oak": "hearts_oak",
    "asec mimosas": "asec",
    "africa sports": "africa_sport",
    "tp mazembe": "tp_mazembe",
    "as vita club": "vita_club",
    "primeiro de agosto": "primeiro",
    "petro de luanda": "petro",
    "djoliba ac": "djoliba",
    "horoya ac": "horoya",
    # Saudi extras
    "al-hilal": "al_hilal",
    "hilal": "al_hilal",
    "al-ittihad": "al_ittihad",
    "ittihad": "al_ittihad",
    "al-nassr": "al_nassr",
    "nassr": "al_nassr",
    "al-ahli (jeddah)": "al_ahli_jeddah",
    "al ahli": "al_ahli_jeddah",
    "al ahli saudi": "al_ahli_jeddah",
    "ahli jeddah": "al_ahli_jeddah",
    "al-shabab": "al_shabab",
    "shabab": "al_shabab",
    "al-taawoun": "al_taawoun",
    "taawoun": "al_taawoun",
    "al-fateh": "al_fateh",
    "al-raed": "al_raed",
    "al-ettifaq": "al_ettifaq",
    "ettifaq": "al_ettifaq",
    "al-wehda": "al_wehda",
    "al-khaleej": "al_khaleej",
    # UAE extras
    "al-ain": "al_ain",
    "al ain fc": "al_ain",
    "al-jazira": "al_jazira",
    "al jazira fc": "al_jazira",
    "shabab al-ahli": "shabab_al_ahli",
    "shabab al ahli dubai": "shabab_al_ahli",
    "al-wahda (uae)": "al_wahda_uae",
    "al wahda": "al_wahda_uae",
    "al-wasl": "al_wasl",
    "al wasl fc": "al_wasl",
    # Qatar extras
    "al-sadd": "al_sadd",
    "al sadd sc": "al_sadd",
    "al-duhail": "al_duhail",
    "al duhail sc": "al_duhail",
    "al-rayyan": "al_rayyan",
    "al rayyan sc": "al_rayyan",
    "al-arabi": "al_arabi",
    "al arabi sc": "al_arabi",
    # Kuwait
    "kuwait sc": "kuwait_sc",
    "al-arabi (kuwait)": "al_arabi_kuw",
    "al-qadsia": "al_qadsia",
    "qadsia": "al_qadsia",
    # Brazil extras
    "cr flamengo": "flamengo",
    "se palmeiras": "palmeiras",
    "sc corinthians": "corinthians",
    "sao paulo fc": "sao_paulo",
    "santos fc": "santos",
    "fluminense fc": "fluminense",
    "vasco da gama": "vasco",
    "cr vasco": "vasco",
    "botafogo fr": "botafogo",
    "sport recife": "internacional",
    "sc internacional": "internacional",
    "gremio fbpa": "gremio",
    "athletico paranaense": "athletico_pr",
    "athletico-pr": "athletico_pr",
    "cruzeiro ec": "cruzeiro",
    "atletico mineiro": "atletico_mg",
    "clube atletico mineiro": "atletico_mg",
    "atletico-mg": "atletico_mg",
    "ec bahia": "bahia",
    # Argentina extras
    "ca river plate": "river_plate",
    "club atletico river plate": "river_plate",
    "ca boca juniors": "boca_juniors",
    "club atletico boca juniors": "boca_juniors",
    "racing club": "racing",
    "ca independiente": "independiente",
    "san lorenzo de almagro": "san_lorenzo",
    "ca san lorenzo": "san_lorenzo",
    "estudiantes la plata": "estudiantes",
    "ca velez sarsfield": "velez",
    # Mexico extras
    "club america": "america_mex",
    "guadalajara": "chivas",
    "club deportivo guadalajara": "chivas",
    "cd guadalajara": "chivas",
    "cruz azul": "cruz_azul",
    "club cruz azul": "cruz_azul",
    "tigres uanl": "tigres",
    "pumas unam": "pumas",
    "cf monterrey": "monterrey",
    "rayados": "monterrey",
    "santos laguna": "santos_laguna",
    "club santos laguna": "santos_laguna",
    # Colombia extras
    "atletico nacional": "nacional_col",
    "millonarios fc": "millonarios",
    "america de cali": "america_cali",
    "junior fc": "junior",
    "junior barranquilla": "junior",
    # Chile extras
    "colo-colo": "colo_colo",
    "social y deportivo colo-colo": "colo_colo",
    "universidad de chile": "u_chile",
    # Uruguay
    "ca penarol": "penarol",
    "club nacional de football": "nacional_uru",
    "nacional montevideo": "nacional_uru",
    # Asia extras
    "kashima antlers": "kashima",
    "urawa red diamonds": "urawa",
    "yokohama f.marinos": "yokohama_fm",
    "yokohama f marinos": "yokohama_fm",
    "kawasaki frontale": "kawasaki",
    "vissel kobe": "vissel",
    "gamba osaka": "gamba_osaka",
    "cerezo osaka": "cerezo_osaka",
    "fc tokyo": "fc_tokyo",
    "ulsan hd": "ulsan",
    "ulsan hyundai": "ulsan",
    "jeonbuk hyundai motors": "jeonbuk",
    "jeonbuk motors": "jeonbuk",
    "pohang steelers": "pohang",
    "fc seoul": "fc_seoul",
    "suwon bluewings": "suwon",
    "suwon samsung bluewings": "suwon",
    "shanghai port": "shanghai_port",
    "shanghai sipg": "shanghai_port",
    "shandong taishan": "shandong",
    "beijing guoan": "beijing",
}

# NT slug -> name mapping (for NT we strip the nt_ prefix in the lookup key
# because the team name itself is "Brazil", not "nt_brazil").
NT_SLUG_FIX = {f"nt_{n.slug.removeprefix('nt_')}": n for n in NATIONS}


def build_lookup() -> list[tuple[str, str]]:
    """Returns sorted (normalised_name, svg_path) pairs."""
    lookup: dict[str, str] = {}

    # 1. Iterate every Club + NT generated. Use the canonical .name
    #    normalised as the lookup key.
    all_clubs = (
        NATIONS
        + ENG + ESP + GER + ITA + FRA + POR + NED + BEL + SCO + TUR + GRE
        + MAR + DZA + TUN + EGY + CAF_OTHER + GULF + ASIA + LATAM
    )
    for c in all_clubs:
        key = normalise(c.name)
        if not key:
            continue
        # Don't override if already set (NT brazil first wins over duplicate)
        lookup.setdefault(key, f"assets/clubs/svg/{c.slug}.svg")

    # 2. Add manual aliases.
    # Build a slug -> svg path map first (slugs from clubs only,
    # NTs are matched by their canonical name above).
    slug_to_path: dict[str, str] = {}
    for c in all_clubs:
        slug_to_path[c.slug] = f"assets/clubs/svg/{c.slug}.svg"

    for alias, target_slug in EXTRA_ALIASES.items():
        path = slug_to_path.get(target_slug)
        if path:
            lookup[normalise(alias)] = path

    return sorted(lookup.items())


HEADER = """// AUTO-GENERATED by scripts/gen_crest_dart_map.py — do not edit by hand.
// Run \\`python scripts/gen_crest_dart_map.py\\` after adding clubs/aliases.
//
// v18.0.2 — Maps team names (FR/EN/AR/native + locale variants) to bundled
// SVG crest paths in app/assets/clubs/svg/. 366 unique crests covering:
//   - 89 national teams (CONMEBOL/UEFA/CAF/AFC/CONCACAF + OFC)
//   - 277 clubs from top European, North African, Sub-Saharan, Gulf,
//     East Asian and Latin American leagues
//
// Returns null when the team is not in the registry — TeamCrest then
// renders the legacy CustomPainter monogram with primary/secondary colors
// from club_brand_colors.dart.

"""

DART_TEMPLATE = (
    HEADER
    + "const Map<String, String> _kCrestAsset = <String, String>{{\n"
    + "{entries}"
    + "}};\n\n"
    + """String _normalise(String name) {{
  return name
      .trim()
      .toLowerCase()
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
}}

/// Returns the bundled SVG crest path for [name], or null if no crest is
/// registered. Caller falls back to CustomPainter monogram.
String? clubCrestAsset(String? name) {{
  if (name == null || name.isEmpty) return null;
  return _kCrestAsset[_normalise(name)];
}}

/// Coverage for tests.
int get clubCrestCoverageCount => _kCrestAsset.length;
"""
)


def _escape_dart_string(s: str) -> str:
    """Escape backslashes, quotes, and the $ interpolation char for Dart."""
    return s.replace("\\", "\\\\").replace("'", "\\'").replace("$", "\\$")


def main() -> int:
    lookup = build_lookup()
    entries = "".join(
        f"  '{_escape_dart_string(k)}': '{v}',\n"
        for k, v in lookup
    )
    out = DART_TEMPLATE.format(entries=entries)
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write(out)
    print(f"Wrote {len(lookup)} entries to {OUT}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
