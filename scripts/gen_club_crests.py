#!/usr/bin/env python3
"""
v18.0.2 — Club crest SVG generator (uniform style, 300+ clubs).

Generates one SVG crest per club + national team in the same template:

    [outer ring with translucent white stroke]
    [diagonal gradient body, primary -> secondary]
    [centered monogram: 2-3 Anton/Impact letters in white with shadow]
    [top-left specular highlight, bottom-right shadow]

Coverage:
- 32 WC2026 national teams (CONMEBOL/UEFA/CAF/AFC/CONCACAF)
- Top European leagues: Premier League, La Liga, Bundesliga, Serie A,
  Ligue 1, Eredivisie, Primeira Liga, Scottish PL, Belgian Pro
- North African leagues: Botola Pro (MA), Ligue 1 (DZ), Ligue 1 (TN),
  Egyptian PL (EG), Tunisian Ligue 1
- Sub-Saharan: Nigerian PL, Ghana PL, Ivorian Ligue 1
- Gulf: Saudi PL, UAE PL, Qatari League, Kuwaiti League
- Latin America: Brasileirão, Liga MX, Liga Profesional Argentina,
  Liga Colombia, Chilean PD
- Asian: J1 League, K League, Chinese SL

Output: app/assets/clubs/svg/<slug>.svg
"""

from __future__ import annotations

import os
import re
import sys
from dataclasses import dataclass

OUT_DIR = os.path.normpath(
    os.path.join(os.path.dirname(__file__), "..", "app", "assets", "clubs", "svg")
)


@dataclass(frozen=True)
class Club:
    slug: str
    name: str
    monogram: str
    primary: str
    secondary: str
    is_nt: bool = False


def C(slug: str, name: str, mon: str, p: str, s: str) -> Club:
    return Club(slug, name, mon, p, s)


def NT(slug: str, name: str, mon: str, p: str, s: str) -> Club:
    return Club(f"nt_{slug}", name, mon, p, s, is_nt=True)


# ─── 32 WC2026 NATIONAL TEAMS ────────────────────────────────────────────────
NATIONS: list[Club] = [
    # CONMEBOL
    NT("brazil",       "Brazil",       "BRA", "#FEDF00", "#009C3B"),
    NT("argentina",    "Argentina",    "ARG", "#75AADB", "#FFFFFF"),
    NT("colombia",     "Colombia",     "COL", "#FCD116", "#003893"),
    NT("uruguay",      "Uruguay",      "URU", "#CE1126", "#FFFFFF"),
    NT("chile",        "Chile",        "CHI", "#D52B1E", "#FFFFFF"),
    NT("ecuador",      "Ecuador",      "ECU", "#FFCD11", "#0033A0"),
    NT("paraguay",     "Paraguay",     "PAR", "#0038A8", "#D52B1E"),
    NT("peru",         "Peru",         "PER", "#D91023", "#FFFFFF"),
    NT("venezuela",    "Venezuela",    "VEN", "#CE1126", "#FCD116"),
    NT("bolivia",      "Bolivia",      "BOL", "#007934", "#FFE000"),
    # UEFA
    NT("france",       "France",       "FRA", "#0055A4", "#EF4135"),
    NT("germany",      "Germany",      "GER", "#000000", "#DD0000"),
    NT("spain",        "Spain",        "ESP", "#AA151B", "#F1BF00"),
    NT("belgium",      "Belgium",      "BEL", "#FAE042", "#ED2939"),
    NT("england",      "England",      "ENG", "#FFFFFF", "#CE1124"),
    NT("portugal",     "Portugal",     "POR", "#006600", "#FF0000"),
    NT("netherlands",  "Netherlands",  "NED", "#FF6600", "#FFFFFF"),
    NT("croatia",      "Croatia",      "CRO", "#FF0000", "#FFFFFF"),
    NT("italy",        "Italy",        "ITA", "#0000A0", "#FFFFFF"),
    NT("switzerland",  "Switzerland",  "SUI", "#DC143C", "#FFFFFF"),
    NT("austria",      "Austria",      "AUT", "#ED2939", "#FFFFFF"),
    NT("denmark",      "Denmark",      "DEN", "#C8102E", "#FFFFFF"),
    NT("sweden",       "Sweden",       "SWE", "#FECC02", "#005293"),
    NT("norway",       "Norway",       "NOR", "#EF2B2D", "#003893"),
    NT("poland",       "Poland",       "POL", "#FFFFFF", "#DC143C"),
    NT("turkey",       "Turkey",       "TUR", "#E30A17", "#FFFFFF"),
    NT("serbia",       "Serbia",       "SRB", "#C6363C", "#FFFFFF"),
    NT("ukraine",      "Ukraine",      "UKR", "#005BBB", "#FFD500"),
    NT("scotland",     "Scotland",     "SCO", "#0065BD", "#FFFFFF"),
    NT("wales",        "Wales",        "WAL", "#D30731", "#00B140"),
    NT("ireland",      "Ireland",      "IRL", "#169B62", "#FF883E"),
    NT("greece",       "Greece",       "GRE", "#0D5EAF", "#FFFFFF"),
    NT("czech_republic", "Czech Republic", "CZE", "#11457E", "#D7141A"),
    NT("hungary",      "Hungary",      "HUN", "#436F4D", "#CD2A3E"),
    NT("romania",      "Romania",      "ROU", "#002B7F", "#FCD116"),
    NT("russia",       "Russia",       "RUS", "#FFFFFF", "#0033A0"),
    # CAF
    NT("morocco",      "Morocco",      "MAR", "#C1272D", "#006233"),
    NT("algeria",      "Algeria",      "ALG", "#006233", "#FFFFFF"),
    NT("tunisia",      "Tunisia",      "TUN", "#E70013", "#FFFFFF"),
    NT("ivory_coast",  "Ivory Coast",  "CIV", "#FF8200", "#009E60"),
    NT("cameroon",     "Cameroon",     "CMR", "#007A5E", "#CE1126"),
    NT("senegal",      "Senegal",      "SEN", "#00853F", "#FDEF42"),
    NT("egypt",        "Egypt",        "EGY", "#003F87", "#CE1126"),
    NT("nigeria",      "Nigeria",      "NGA", "#078930", "#FCDD09"),
    NT("ghana",        "Ghana",        "GHA", "#CE1126", "#006B3F"),
    NT("south_africa", "South Africa", "RSA", "#007749", "#FFB81C"),
    NT("mali",         "Mali",         "MLI", "#14B53A", "#CE1126"),
    NT("burkina_faso", "Burkina Faso", "BFA", "#EF2B2D", "#009E49"),
    NT("dr_congo",     "DR Congo",     "COD", "#007FFF", "#F7D618"),
    NT("kenya",        "Kenya",        "KEN", "#000000", "#BB0000"),
    NT("ethiopia",     "Ethiopia",     "ETH", "#078930", "#FCDD09"),
    NT("libya",        "Libya",        "LBY", "#000000", "#239E46"),
    NT("sudan",        "Sudan",        "SDN", "#D21034", "#000000"),
    NT("zambia",       "Zambia",       "ZAM", "#198A00", "#EF7D00"),
    NT("guinea",       "Guinea",       "GUI", "#CE1126", "#FCD116"),
    # AFC
    NT("japan",        "Japan",        "JPN", "#0072CE", "#FFFFFF"),
    NT("south_korea",  "South Korea",  "KOR", "#CD2E3A", "#0047A0"),
    NT("saudi_arabia", "Saudi Arabia", "KSA", "#006C35", "#FFFFFF"),
    NT("australia",    "Australia",    "AUS", "#003893", "#FFFFFF"),
    NT("iran",         "Iran",         "IRN", "#239F40", "#FFC72C"),
    NT("uae",          "UAE",          "UAE", "#FF0000", "#00732F"),
    NT("qatar",        "Qatar",        "QAT", "#8A1538", "#FFFFFF"),
    NT("iraq",         "Iraq",         "IRQ", "#CE1126", "#FFFFFF"),
    NT("uzbekistan",   "Uzbekistan",   "UZB", "#1EB53A", "#FFFFFF"),
    NT("china",        "China",        "CHN", "#DE2910", "#FFDE00"),
    NT("oman",         "Oman",         "OMA", "#DA251D", "#FFFFFF"),
    NT("bahrain",      "Bahrain",      "BHR", "#DA291C", "#FFFFFF"),
    NT("jordan",       "Jordan",       "JOR", "#000000", "#CE1126"),
    NT("kuwait",       "Kuwait",       "KWT", "#007A3D", "#CE1126"),
    NT("lebanon",      "Lebanon",      "LBN", "#EE161F", "#00A651"),
    NT("syria",        "Syria",        "SYR", "#CE1126", "#000000"),
    NT("palestine",    "Palestine",    "PAL", "#000000", "#149954"),
    NT("vietnam",      "Vietnam",      "VIE", "#DA251D", "#FFFF00"),
    NT("thailand",     "Thailand",     "THA", "#A51931", "#F4F5F8"),
    NT("indonesia",    "Indonesia",    "IDN", "#FF0000", "#FFFFFF"),
    NT("malaysia",     "Malaysia",     "MAS", "#010066", "#CC0000"),
    NT("india",        "India",        "IND", "#FF9933", "#138808"),
    # CONCACAF (hosts)
    NT("usa",          "USA",          "USA", "#3C3B6E", "#B22234"),
    NT("mexico",       "Mexico",       "MEX", "#006847", "#CE1126"),
    NT("canada",       "Canada",       "CAN", "#FF0000", "#FFFFFF"),
    NT("costa_rica",   "Costa Rica",   "CRC", "#002B7F", "#CE1126"),
    NT("panama",       "Panama",       "PAN", "#005AA7", "#D21034"),
    NT("honduras",     "Honduras",     "HON", "#0073CF", "#FFFFFF"),
    NT("jamaica",      "Jamaica",      "JAM", "#009B3A", "#FED100"),
    NT("haiti",        "Haiti",        "HAI", "#00209F", "#D21034"),
    NT("trinidad_tobago","Trinidad & Tobago","TRI","#DA1A35", "#FFFFFF"),
    NT("el_salvador",  "El Salvador",  "SLV", "#0047AB", "#FFFFFF"),
    NT("guatemala",    "Guatemala",    "GUA", "#4997D0", "#FFFFFF"),
    # OFC
    NT("new_zealand",  "New Zealand",  "NZL", "#000000", "#FFFFFF"),
]


# ─── ENGLAND - Premier League ────────────────────────────────────────────────
ENG: list[Club] = [
    C("liverpool",         "Liverpool",          "LFC", "#C8102E", "#F6EB61"),
    C("manchester_city",   "Manchester City",    "MCI", "#6CABDD", "#FFFFFF"),
    C("manchester_united", "Manchester United",  "MUN", "#DA291C", "#FFE500"),
    C("arsenal",           "Arsenal",            "AFC", "#EF0107", "#063672"),
    C("chelsea",           "Chelsea",            "CFC", "#034694", "#FFFFFF"),
    C("tottenham",         "Tottenham Hotspur",  "TOT", "#132257", "#FFFFFF"),
    C("newcastle",         "Newcastle United",   "NEW", "#000000", "#FFFFFF"),
    C("villa",             "Aston Villa",        "AVL", "#670E36", "#94BEE5"),
    C("brighton",          "Brighton & Hove Albion", "BHA", "#0057B8", "#FFCD00"),
    C("everton",           "Everton",            "EVE", "#003399", "#FFFFFF"),
    C("west_ham",          "West Ham United",    "WHU", "#7A263A", "#1BB1E7"),
    C("crystal_palace",    "Crystal Palace",     "CRY", "#1B458F", "#C4122E"),
    C("brentford",         "Brentford",          "BRE", "#E30613", "#FFFFFF"),
    C("fulham",            "Fulham",             "FUL", "#FFFFFF", "#000000"),
    C("nottingham_forest", "Nottingham Forest",  "NFO", "#DD0000", "#FFFFFF"),
    C("wolves",            "Wolverhampton",      "WOL", "#FDB913", "#231F20"),
    C("bournemouth",       "Bournemouth",        "BOU", "#DA291C", "#000000"),
    C("leicester",         "Leicester City",     "LEI", "#003090", "#FDBE11"),
    C("ipswich",           "Ipswich Town",       "IPS", "#3764A6", "#FFFFFF"),
    C("southampton",       "Southampton",        "SOU", "#D71920", "#FFFFFF"),
    C("leeds",             "Leeds United",       "LEE", "#FFFFFF", "#1D428A"),
    C("burnley",           "Burnley",            "BUR", "#6A1F2C", "#99D6EA"),
    C("sunderland",        "Sunderland",         "SUN", "#EB172B", "#FFFFFF"),
]

# ─── SPAIN - La Liga ─────────────────────────────────────────────────────────
ESP: list[Club] = [
    C("real_madrid",     "Real Madrid",      "RM",  "#FEBE10", "#FFFFFF"),
    C("barcelona",       "FC Barcelona",     "FCB", "#A50044", "#004D98"),
    C("atletico_madrid", "Atletico Madrid",  "ATM", "#CB3524", "#FFFFFF"),
    C("real_sociedad",   "Real Sociedad",    "RSO", "#003C8F", "#FFFFFF"),
    C("villarreal",      "Villarreal",       "VIL", "#FFE667", "#005187"),
    C("real_betis",      "Real Betis",       "BET", "#0BB363", "#FFFFFF"),
    C("athletic_bilbao", "Athletic Bilbao",  "ATH", "#EE2523", "#FFFFFF"),
    C("sevilla",         "Sevilla",          "SEV", "#FFFFFF", "#D7282A"),
    C("valencia",        "Valencia",         "VAL", "#F18E00", "#000000"),
    C("getafe",          "Getafe",           "GET", "#005BAB", "#FFFFFF"),
    C("girona",          "Girona",           "GIR", "#CD0E2D", "#FFFFFF"),
    C("celta_vigo",      "Celta Vigo",       "CEL", "#8AC5EA", "#FFFFFF"),
    C("rayo_vallecano",  "Rayo Vallecano",   "RAY", "#FFFFFF", "#E2231A"),
    C("osasuna",         "Osasuna",          "OSA", "#D91A21", "#19286B"),
    C("alaves",          "Alaves",           "ALA", "#005BAB", "#FFFFFF"),
    C("mallorca",        "RCD Mallorca",     "MAL", "#CC0000", "#000000"),
    C("las_palmas",      "Las Palmas",       "LAS", "#FFE600", "#005BAB"),
    C("espanyol",        "Espanyol",         "ESP", "#005BAB", "#FFFFFF"),
    C("leganes",         "Leganes",          "LEG", "#005BAB", "#FFFFFF"),
    C("valladolid",      "Real Valladolid",  "VAD", "#5B286B", "#FFFFFF"),
]

# ─── GERMANY - Bundesliga ────────────────────────────────────────────────────
GER: list[Club] = [
    C("bayern_munich",     "Bayern Munich",      "FCB", "#DC052D", "#0066B2"),
    C("borussia_dortmund", "Borussia Dortmund",  "BVB", "#FDE100", "#000000"),
    C("rb_leipzig",        "RB Leipzig",         "RBL", "#DD0741", "#FFFFFF"),
    C("bayer_leverkusen",  "Bayer Leverkusen",   "B04", "#E32219", "#000000"),
    C("eintracht",         "Eintracht Frankfurt","SGE", "#000000", "#E1000F"),
    C("stuttgart",         "VfB Stuttgart",      "VFB", "#E32219", "#FFFFFF"),
    C("hoffenheim",        "Hoffenheim",         "TSG", "#1C63B7", "#FFFFFF"),
    C("freiburg",          "SC Freiburg",        "SCF", "#FF0000", "#000000"),
    C("borussia_mg",       "Borussia M'gladbach","BMG", "#000000", "#00A754"),
    C("wolfsburg",         "VfL Wolfsburg",      "WOB", "#65B32E", "#FFFFFF"),
    C("union_berlin",      "Union Berlin",       "FCU", "#EB1923", "#FFE600"),
    C("werder_bremen",     "Werder Bremen",      "SVW", "#1D9053", "#FFFFFF"),
    C("mainz",             "Mainz 05",           "M05", "#ED1C24", "#FFFFFF"),
    C("augsburg",          "Augsburg",           "FCA", "#BA3733", "#178A40"),
    C("st_pauli",          "St. Pauli",          "STP", "#624736", "#FFFFFF"),
    C("hoffenheim_2",      "TSG Hoffenheim",     "HOF", "#1F5BA6", "#FFFFFF"),
    C("hsv",               "Hamburger SV",       "HSV", "#0E2E62", "#FFFFFF"),
    C("schalke",           "Schalke 04",         "S04", "#004D9D", "#FFFFFF"),
]

# ─── ITALY - Serie A ─────────────────────────────────────────────────────────
ITA: list[Club] = [
    C("inter_milan",  "Inter Milan",     "INT", "#0068A8", "#000000"),
    C("ac_milan",     "AC Milan",        "MIL", "#FB090B", "#000000"),
    C("juventus",     "Juventus",        "JUV", "#000000", "#FFFFFF"),
    C("napoli",       "Napoli",          "NAP", "#0C4EA2", "#FFFFFF"),
    C("roma",         "AS Roma",         "ROM", "#8E1F2F", "#F0BC42"),
    C("lazio",        "SS Lazio",        "LAZ", "#87D8F7", "#FFFFFF"),
    C("atalanta",     "Atalanta",        "ATA", "#1E71B8", "#000000"),
    C("fiorentina",   "Fiorentina",      "FIO", "#592C82", "#FFFFFF"),
    C("torino",       "Torino",          "TOR", "#7C2128", "#FFFFFF"),
    C("bologna",      "Bologna",         "BOL", "#1F2D5A", "#A51E2D"),
    C("udinese",      "Udinese",         "UDI", "#000000", "#FFFFFF"),
    C("genoa",        "Genoa",           "GEN", "#C8102E", "#1B3A6F"),
    C("sassuolo",     "Sassuolo",        "SAS", "#0AAF4F", "#000000"),
    C("verona",       "Hellas Verona",   "VER", "#FFE600", "#0050A0"),
    C("monza",        "Monza",           "MON", "#E2231A", "#FFFFFF"),
    C("lecce",        "Lecce",           "LEC", "#F7C400", "#C8102E"),
    C("empoli",       "Empoli",          "EMP", "#1F4DBE", "#FFFFFF"),
    C("parma",        "Parma",           "PAR", "#FECC02", "#0033A0"),
    C("como",         "Como",            "COM", "#1F4DBE", "#FFFFFF"),
    C("cagliari",     "Cagliari",        "CAG", "#A4243C", "#1F4DBE"),
    C("venezia",      "Venezia",         "VEN", "#000000", "#F4A300"),
]

# ─── FRANCE - Ligue 1 ────────────────────────────────────────────────────────
FRA: list[Club] = [
    C("psg",         "Paris Saint-Germain", "PSG", "#004170", "#DA291C"),
    C("monaco",      "AS Monaco",           "MON", "#E5103D", "#FFFFFF"),
    C("marseille",   "Olympique Marseille", "OM",  "#2FAEE0", "#FFFFFF"),
    C("lyon",        "Olympique Lyonnais",  "OL",  "#003F86", "#DA291C"),
    C("lille",       "Lille OSC",           "LOSC","#DA291C", "#FFFFFF"),
    C("nice",        "OGC Nice",            "OGC", "#000000", "#DA291C"),
    C("rennes",      "Stade Rennais",       "SRFC","#DA291C", "#000000"),
    C("strasbourg",  "RC Strasbourg",       "RCS", "#005BAB", "#FFFFFF"),
    C("nantes",      "FC Nantes",           "FCN", "#FFE600", "#00964E"),
    C("toulouse",    "Toulouse FC",         "TFC", "#592C82", "#FFFFFF"),
    C("brest",       "Stade Brestois",      "SB",  "#DA291C", "#FFFFFF"),
    C("reims",       "Stade de Reims",      "SDR", "#DA291C", "#FFFFFF"),
    C("auxerre",     "AJ Auxerre",          "AJA", "#005BAB", "#FFFFFF"),
    C("montpellier", "Montpellier",         "MHSC","#005BAB", "#F18E00"),
    C("le_havre",    "Le Havre",            "HAC", "#001F5B", "#FFFFFF"),
    C("angers",      "Angers SCO",          "SCO", "#000000", "#FFFFFF"),
    C("st_etienne",  "Saint-Etienne",       "ASSE","#0EA64C", "#FFFFFF"),
    C("bordeaux",    "Girondins Bordeaux",  "BOR", "#000080", "#FFFFFF"),
]

# ─── PORTUGAL ────────────────────────────────────────────────────────────────
POR: list[Club] = [
    C("benfica",    "SL Benfica",     "SLB", "#E60026", "#FFFFFF"),
    C("porto",      "FC Porto",       "FCP", "#003876", "#FFFFFF"),
    C("sporting",   "Sporting CP",    "SCP", "#008057", "#FFFFFF"),
    C("braga",      "SC Braga",       "SCB", "#A52021", "#FFFFFF"),
    C("vitoria_sc", "Vitoria SC",     "VSC", "#FFFFFF", "#000000"),
    C("boavista",   "Boavista",       "BOA", "#000000", "#FFFFFF"),
]

# ─── NETHERLANDS / BELGIUM / SCOTLAND / TURKEY / GREECE ─────────────────────
NED: list[Club] = [
    C("ajax",        "Ajax",                "AJX", "#D2122E", "#FFFFFF"),
    C("psv",         "PSV Eindhoven",       "PSV", "#ED1C24", "#FFFFFF"),
    C("feyenoord",   "Feyenoord",           "FEY", "#DD0000", "#FFFFFF"),
    C("az_alkmaar",  "AZ Alkmaar",          "AZ",  "#DA291C", "#FFFFFF"),
    C("twente",      "FC Twente",           "FCT", "#DA291C", "#FFFFFF"),
]
BEL: list[Club] = [
    C("brugge",      "Club Brugge",         "CB",  "#1B559E", "#000000"),
    C("anderlecht",  "Anderlecht",          "AND", "#592C82", "#FFFFFF"),
    C("gent",        "KAA Gent",            "GEN", "#005BAB", "#FFFFFF"),
    C("antwerp",     "Royal Antwerp",       "ANT", "#DA291C", "#FFFFFF"),
    C("genk",        "KRC Genk",            "GNK", "#005BAB", "#FFFFFF"),
]
SCO: list[Club] = [
    C("celtic",   "Celtic",   "CEL", "#008000", "#FFFFFF"),
    C("rangers",  "Rangers",  "RAN", "#0072CE", "#FFFFFF"),
    C("hearts",   "Hearts",   "HEA", "#7F1734", "#FFFFFF"),
    C("aberdeen", "Aberdeen", "ABE", "#DA291C", "#FFFFFF"),
]
TUR: list[Club] = [
    C("fenerbahce", "Fenerbahce",       "FEN", "#FFED00", "#001E5C"),
    C("galatasaray","Galatasaray",      "GAL", "#A90432", "#FFC72C"),
    C("besiktas",   "Besiktas",         "BJK", "#000000", "#FFFFFF"),
    C("trabzonspor","Trabzonspor",      "TRA", "#7C2128", "#005BAB"),
    C("basaksehir", "Istanbul Basaksehir","IBF","#005BAB", "#FF7900"),
]
GRE: list[Club] = [
    C("olympiakos",     "Olympiakos",      "OLY", "#DA291C", "#FFFFFF"),
    C("panathinaikos",  "Panathinaikos",   "PAN", "#008000", "#FFFFFF"),
    C("aek",            "AEK Athens",      "AEK", "#FFE600", "#000000"),
    C("paok",           "PAOK",            "PAOK","#000000", "#FFFFFF"),
]

# ─── NORTH AFRICA / MOROCCO / ALGERIA / TUNISIA / EGYPT ─────────────────────
MAR: list[Club] = [
    C("wydad",          "Wydad AC",            "WAC", "#DA291C", "#FFFFFF"),
    C("raja",           "Raja CA",             "RCA", "#1F8B4C", "#FFFFFF"),
    C("frar",           "FAR Rabat",           "FAR", "#1F8B4C", "#FFFFFF"),
    C("rsb",            "Renaissance Berkane", "RSB", "#FF6900", "#FFFFFF"),
    C("mat",            "Moghreb Tetouan",     "MAT", "#DA291C", "#FFFFFF"),
    C("difaa_jadida",   "Difaa El Jadida",     "DHJ", "#FFE600", "#000000"),
    C("hassania",       "Hassania Agadir",     "HUSA","#1F8B4C", "#000000"),
    C("ittihad_tanger", "Ittihad Tanger",      "IRT", "#DA291C", "#000000"),
    C("oujda",          "Mouloudia Oujda",     "MCO", "#1F8B4C", "#FFFFFF"),
    C("youssoufia",     "OC Khouribga",        "OCK", "#FFE600", "#1F8B4C"),
    C("safi",           "Olympic Safi",        "OCS", "#FFFFFF", "#000000"),
    C("rca_zemamra",    "RCA Zemamra",         "RCAZ","#1F4DBE", "#FFFFFF"),
    C("maghreb_fez",    "Maghreb Fez",         "MAS", "#1F8B4C", "#FFFFFF"),
    C("youssoufia_ben", "OC Youssoufia",       "OCY", "#FFE600", "#FF7900"),
]
DZA: list[Club] = [
    C("usm_alger",      "USM Alger",           "USMA","#DA291C", "#000000"),
    C("mca",            "MC Alger",            "MCA", "#1F8B4C", "#FFFFFF"),
    C("crb",            "CR Belouizdad",       "CRB", "#DA291C", "#FFFFFF"),
    C("essetif",        "ES Setif",            "ESS", "#000000", "#FFE600"),
    C("kabylie",        "JS Kabylie",          "JSK", "#FFE600", "#1F8B4C"),
    C("paradou",        "Paradou AC",          "PAC", "#1F8B4C", "#FFFFFF"),
    C("nahd",           "NA Hussein Dey",      "NAHD","#DA291C", "#FFFFFF"),
    C("oran",           "MC Oran",             "MCO", "#1F8B4C", "#DA291C"),
    C("constantine",    "CS Constantine",      "CSC", "#1F4DBE", "#FFFFFF"),
    C("annaba",         "USM Annaba",          "USMA","#1F4DBE", "#FFE600"),
]
TUN: list[Club] = [
    C("esperance",      "Esperance Tunis",     "EST", "#DA291C", "#FFE600"),
    C("club_africain",  "Club Africain",       "CA",  "#DA291C", "#FFFFFF"),
    C("etoile_sahel",   "Etoile Sahel",        "ESS", "#DA291C", "#FFFFFF"),
    C("css",            "CS Sfaxien",          "CSS", "#000000", "#FFFFFF"),
    C("us_monastir",    "US Monastir",         "USM", "#1F4DBE", "#FFFFFF"),
    C("metlaoui",       "ES Metlaoui",         "ESM", "#1F8B4C", "#000000"),
    C("ben_guerdane",   "AS Ben Guerdane",     "ASBG","#FFE600", "#1F4DBE"),
    C("zarzis",         "ES Zarzis",           "ESZ", "#1F4DBE", "#FFFFFF"),
    C("sousse",         "Etoile Sousse",       "ESS2","#DA291C", "#FFFFFF"),
]
EGY: list[Club] = [
    C("al_ahly",        "Al Ahly",             "AHL", "#DA291C", "#FFFFFF"),
    C("zamalek",        "Zamalek",             "ZAM", "#FFFFFF", "#DA291C"),
    C("pyramids",       "Pyramids FC",         "PYR", "#1F4DBE", "#FFFFFF"),
    C("ismaily",        "Ismaily SC",          "ISM", "#FFE600", "#1F8B4C"),
    C("masry",          "Al Masry",            "MAS", "#1F8B4C", "#FFFFFF"),
    C("ittihad_alex",   "Ittihad Alexandria",  "ITT", "#1F8B4C", "#FFFFFF"),
    C("smouha",         "Smouha SC",           "SMO", "#1F4DBE", "#FFFFFF"),
    C("national_bank",  "National Bank",       "NBE", "#1F4DBE", "#FFE600"),
    C("ghazl_mahalla",  "Ghazl El Mahalla",    "GEM", "#FFE600", "#000000"),
    C("ceramica",       "Ceramica Cleopatra",  "CER", "#FFFFFF", "#1F4DBE"),
    C("future_fc",      "Future FC",           "FUT", "#1F4DBE", "#1F8B4C"),
    C("modern_sport",   "Modern Sport",        "MOD", "#FFE600", "#000000"),
]

# ─── SUB-SAHARAN AFRICA (CAF prio) ───────────────────────────────────────────
CAF_OTHER: list[Club] = [
    C("mamelodi",   "Mamelodi Sundowns",   "SUN", "#FFE600", "#000000"),
    C("kaizer",     "Kaizer Chiefs",       "KC",  "#FFE600", "#000000"),
    C("orlando",    "Orlando Pirates",     "ORL", "#000000", "#FFFFFF"),
    C("supersport", "SuperSport United",   "SSU", "#1F4DBE", "#FFFFFF"),
    C("simba",      "Simba SC",            "SIM", "#DA291C", "#FFFFFF"),
    C("yanga",      "Young Africans",      "YNG", "#FFE600", "#1F8B4C"),
    C("enyimba",    "Enyimba",             "ENY", "#1F8B4C", "#FFFFFF"),
    C("kano",       "Kano Pillars",        "KAN", "#1F8B4C", "#FFE600"),
    C("rivers",     "Rivers United",       "RIV", "#1F4DBE", "#FFE600"),
    C("asante",     "Asante Kotoko",       "ASK", "#DA291C", "#FFE600"),
    C("hearts_oak", "Hearts of Oak",       "HOO", "#DA291C", "#FFE600"),
    C("asec",       "ASEC Mimosas",        "ASE", "#FFE600", "#000000"),
    C("africa_sport","Africa Sports",      "AFS", "#1F8B4C", "#FFFFFF"),
    C("tp_mazembe", "TP Mazembe",          "TPM", "#000000", "#FFFFFF"),
    C("vita_club",  "AS Vita Club",        "VIT", "#1F4DBE", "#FFFFFF"),
    C("primeiro",   "Primeiro de Agosto",  "PDA", "#DA291C", "#000000"),
    C("petro",      "Petro de Luanda",     "PET", "#DA291C", "#FFFFFF"),
    C("djoliba",    "Djoliba AC",          "DJO", "#DA291C", "#FFFFFF"),
    C("horoya",     "Horoya AC",           "HOR", "#DA291C", "#FFE600"),
    C("zanaco",     "Zanaco",              "ZAN", "#1F8B4C", "#FFFFFF"),
]

# ─── GULF / SAUDI / UAE / QATAR ─────────────────────────────────────────────
GULF: list[Club] = [
    C("al_hilal",       "Al Hilal",          "HIL", "#005BAB", "#FFFFFF"),
    C("al_ittihad",     "Al Ittihad",        "ITT", "#FFE600", "#000000"),
    C("al_nassr",       "Al Nassr",          "NAS", "#FFE600", "#1F4DBE"),
    C("al_ahli_jeddah", "Al Ahli (Jeddah)",  "AHL", "#1F8B4C", "#FFFFFF"),
    C("al_shabab",      "Al Shabab",         "SHA", "#FFFFFF", "#000000"),
    C("al_taawoun",     "Al Taawoun",        "TAA", "#FFE600", "#1F8B4C"),
    C("al_fateh",       "Al Fateh",          "FAT", "#1F8B4C", "#FFE600"),
    C("damac",          "Damac",             "DAM", "#FFE600", "#000000"),
    C("al_raed",        "Al Raed",           "RAE", "#FFE600", "#000000"),
    C("al_ettifaq",     "Al Ettifaq",        "ETT", "#DA291C", "#FFFFFF"),
    C("al_wehda",       "Al Wehda",          "WEH", "#DA291C", "#FFFFFF"),
    C("al_khaleej",     "Al Khaleej",        "KHA", "#FFFFFF", "#1F4DBE"),
    # UAE
    C("al_ain",         "Al Ain",            "AIN", "#592C82", "#FFFFFF"),
    C("al_jazira",      "Al Jazira",         "JAZ", "#000000", "#DA291C"),
    C("shabab_al_ahli", "Shabab Al Ahli",    "SHA", "#DA291C", "#FFFFFF"),
    C("al_wahda_uae",   "Al Wahda (UAE)",    "WAH", "#DA291C", "#FFFFFF"),
    C("al_wasl",        "Al Wasl",           "WAS", "#FFE600", "#000000"),
    # Qatar
    C("al_sadd",        "Al Sadd",           "SAD", "#592C82", "#FFFFFF"),
    C("al_duhail",      "Al Duhail",         "DUH", "#DA291C", "#000000"),
    C("al_rayyan",      "Al Rayyan",         "RAY", "#000000", "#FFE600"),
    C("al_arabi",       "Al Arabi",          "ARA", "#DA291C", "#FFFFFF"),
    # Kuwait + Bahrain + Oman
    C("kuwait_sc",      "Kuwait SC",         "KUW", "#1F4DBE", "#FFE600"),
    C("al_arabi_kuw",   "Al Arabi (Kuwait)", "ARK", "#1F8B4C", "#FFE600"),
    C("al_qadsia",      "Al Qadsia",         "QAD", "#FFE600", "#1F4DBE"),
    C("muharraq",       "Muharraq Club",     "MUH", "#DA291C", "#FFFFFF"),
    C("riffa",          "Riffa Club",        "RIF", "#FFFFFF", "#1F4DBE"),
    C("al_seeb",        "Al Seeb Club",      "SEE", "#1F4DBE", "#FFE600"),
]

# ─── ASIA - JAPAN / KOREA / CHINA ───────────────────────────────────────────
ASIA: list[Club] = [
    # J1
    C("kashima",        "Kashima Antlers",   "KAS", "#A4243C", "#FFFFFF"),
    C("urawa",          "Urawa Red Diamonds","URA", "#DA291C", "#000000"),
    C("yokohama_fm",    "Yokohama F.Marinos","YFM", "#1F4DBE", "#FFFFFF"),
    C("kawasaki",       "Kawasaki Frontale", "KAW", "#1F4DBE", "#000000"),
    C("vissel",         "Vissel Kobe",       "VIS", "#A4243C", "#FFFFFF"),
    C("gamba_osaka",    "Gamba Osaka",       "GAM", "#1F4DBE", "#000000"),
    C("cerezo_osaka",   "Cerezo Osaka",      "CER", "#FF73B0", "#FFFFFF"),
    C("fc_tokyo",       "FC Tokyo",          "FCT", "#1F4DBE", "#DA291C"),
    # K League
    C("ulsan",          "Ulsan HD",          "ULS", "#1F4DBE", "#FFE600"),
    C("jeonbuk",        "Jeonbuk Motors",    "JEO", "#1F8B4C", "#FFE600"),
    C("pohang",         "Pohang Steelers",   "POH", "#000000", "#DA291C"),
    C("fc_seoul",       "FC Seoul",          "FCS", "#A4243C", "#000000"),
    C("suwon",          "Suwon Bluewings",   "SUW", "#1F4DBE", "#FFFFFF"),
    # China
    C("shanghai_port",  "Shanghai Port",     "SHP", "#FF7900", "#000000"),
    C("shandong",       "Shandong Taishan",  "SDT", "#FF7900", "#FFFFFF"),
    C("beijing",        "Beijing Guoan",     "BEI", "#1F8B4C", "#FFE600"),
]

# ─── LATIN AMERICA - BRAZIL / ARGENTINA / MEXICO / COLOMBIA ─────────────────
LATAM: list[Club] = [
    # Brazil
    C("flamengo",       "Flamengo",          "FLA", "#DA291C", "#000000"),
    C("palmeiras",      "Palmeiras",         "PAL", "#1F8B4C", "#FFFFFF"),
    C("corinthians",    "Corinthians",       "COR", "#000000", "#FFFFFF"),
    C("sao_paulo",      "Sao Paulo",         "SAO", "#A4243C", "#FFFFFF"),
    C("santos",         "Santos",            "SAN", "#FFFFFF", "#000000"),
    C("fluminense",     "Fluminense",        "FLU", "#7F1734", "#1F8B4C"),
    C("vasco",          "Vasco da Gama",     "VAS", "#000000", "#FFFFFF"),
    C("botafogo",       "Botafogo",          "BOT", "#000000", "#FFFFFF"),
    C("internacional",  "Internacional",     "INT", "#DA291C", "#FFFFFF"),
    C("gremio",         "Gremio",            "GRE", "#1F4DBE", "#000000"),
    C("athletico_pr",   "Athletico Paranaense","ATL","#DA291C", "#000000"),
    C("cruzeiro",       "Cruzeiro",          "CRU", "#1F4DBE", "#FFFFFF"),
    C("atletico_mg",    "Atletico Mineiro",  "CAM", "#000000", "#FFFFFF"),
    C("bahia",          "Bahia",             "BAH", "#005BAB", "#DA291C"),
    # Argentina
    C("river_plate",    "River Plate",       "RIV", "#FFFFFF", "#DA291C"),
    C("boca_juniors",   "Boca Juniors",      "BOC", "#1F4DBE", "#FFE600"),
    C("racing",         "Racing Club",       "RAC", "#88CCEE", "#FFFFFF"),
    C("independiente",  "Independiente",     "IND", "#DA291C", "#FFFFFF"),
    C("san_lorenzo",    "San Lorenzo",       "SLO", "#DA291C", "#1F4DBE"),
    C("estudiantes",    "Estudiantes",       "EST", "#A4243C", "#FFFFFF"),
    C("velez",          "Velez Sarsfield",   "VEL", "#FFFFFF", "#1F4DBE"),
    # Mexico
    C("america_mex",    "Club America",      "AME", "#FFE600", "#1F4DBE"),
    C("chivas",         "Guadalajara",       "CHI", "#DA291C", "#FFFFFF"),
    C("cruz_azul",      "Cruz Azul",         "CRU", "#1F4DBE", "#FFFFFF"),
    C("tigres",         "Tigres UANL",       "TIG", "#FFE600", "#1F4DBE"),
    C("pumas",          "Pumas UNAM",        "PUM", "#FFE600", "#1F4DBE"),
    C("monterrey",      "Monterrey",         "MTY", "#1F4DBE", "#FFFFFF"),
    C("santos_laguna",  "Santos Laguna",     "SAN", "#1F8B4C", "#FFFFFF"),
    # Colombia
    C("nacional_col",   "Atletico Nacional", "NAC", "#1F8B4C", "#FFFFFF"),
    C("millonarios",    "Millonarios",       "MIL", "#1F4DBE", "#FFFFFF"),
    C("america_cali",   "America de Cali",   "AMC", "#DA291C", "#FFFFFF"),
    C("junior",         "Junior Barranquilla","JUN","#DA291C", "#FFFFFF"),
    # Chile
    C("colo_colo",      "Colo-Colo",         "COL", "#000000", "#FFFFFF"),
    C("u_chile",        "Universidad Chile", "UCH", "#1F4DBE", "#DA291C"),
    # Uruguay
    C("penarol",        "Penarol",           "PEN", "#FFE600", "#000000"),
    C("nacional_uru",   "Nacional",          "NAC", "#FFFFFF", "#1F4DBE"),
    # Ecuador / Peru
    C("ldu_quito",      "LDU Quito",         "LDU", "#FFFFFF", "#000000"),
    C("barcelona_sc",   "Barcelona SC",      "BSC", "#FFE600", "#000000"),
    C("alianza_lima",   "Alianza Lima",      "ALI", "#1F4DBE", "#FFFFFF"),
    C("universitario",  "Universitario",     "UNI", "#A4243C", "#FFFFFF"),
]


# ─── SVG TEMPLATE ────────────────────────────────────────────────────────────
SVG_TEMPLATE = """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" role="img" aria-label="{name}">
  <title>{name}</title>
  <defs>
    <linearGradient id="b{slug_short}" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="{primary}"/>
      <stop offset="1" stop-color="{secondary}"/>
    </linearGradient>
    <radialGradient id="s{slug_short}" cx="0.3" cy="0.25" r="0.7">
      <stop offset="0" stop-color="#FFFFFF" stop-opacity="0.32"/>
      <stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="d{slug_short}" cx="0.5" cy="0.95" r="0.6">
      <stop offset="0" stop-color="#000000" stop-opacity="0.30"/>
      <stop offset="1" stop-color="#000000" stop-opacity="0"/>
    </radialGradient>
  </defs>
  <circle cx="32" cy="32" r="30" fill="url(#b{slug_short})"/>
  <circle cx="32" cy="32" r="30" fill="url(#d{slug_short})"/>
  <circle cx="32" cy="32" r="30" fill="url(#s{slug_short})"/>
  <circle cx="32" cy="32" r="30" fill="none" stroke="#FFFFFF" stroke-opacity="0.22" stroke-width="1.2"/>
  <circle cx="32" cy="32" r="26" fill="none" stroke="#FFFFFF" stroke-opacity="0.08" stroke-width="0.8"/>
  <text x="32" y="{text_y}" text-anchor="middle"
        font-family="Anton, Impact, Bebas Neue, Arial Black, sans-serif"
        font-size="{text_size}" font-weight="900" fill="#FFFFFF"
        letter-spacing="0.04em"
        style="paint-order:stroke;stroke:#000;stroke-opacity:0.32;stroke-width:0.6;">{monogram}</text>
</svg>
"""


def _short(slug: str) -> str:
    return re.sub(r"[^a-zA-Z0-9]", "", slug)[:8] or "x"


def render(c: Club) -> str:
    n = len(c.monogram)
    if n <= 2:
        text_size, text_y = 26, 41
    elif n == 3:
        text_size, text_y = 22, 40
    else:
        text_size, text_y = 18, 39
    return SVG_TEMPLATE.format(
        slug_short=_short(c.slug),
        name=c.name,
        primary=c.primary,
        secondary=c.secondary,
        monogram=c.monogram,
        text_size=text_size,
        text_y=text_y,
    )


def main() -> int:
    os.makedirs(OUT_DIR, exist_ok=True)
    all_clubs: list[Club] = (
        NATIONS
        + ENG + ESP + GER + ITA + FRA + POR + NED + BEL + SCO + TUR + GRE
        + MAR + DZA + TUN + EGY + CAF_OTHER
        + GULF + ASIA + LATAM
    )
    # Deduplicate slug collisions across regions (e.g. nt_brazil only once,
    # club brazil once). Use first occurrence wins.
    seen: set[str] = set()
    unique: list[Club] = []
    for c in all_clubs:
        if c.slug in seen:
            continue
        seen.add(c.slug)
        unique.append(c)

    for c in unique:
        path = os.path.join(OUT_DIR, f"{c.slug}.svg")
        with open(path, "w", encoding="utf-8") as f:
            f.write(render(c))
    print(f"Generated {len(unique)} crests in {OUT_DIR}")
    print(f"  - National teams: {sum(1 for c in unique if c.is_nt)}")
    print(f"  - Clubs        : {sum(1 for c in unique if not c.is_nt)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
