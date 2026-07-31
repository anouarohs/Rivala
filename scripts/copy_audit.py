#!/usr/bin/env python3
"""
copy_audit.py — LAW-13 (copy audit) + i18n parity gate.

What this script enforces, in order:

  1.  i18n parity. Every translation file under app/assets/translations/
      must flatten to the same set of dot-keys. Mismatch is a hard fail
      (blocks the commit).

  2.  Mojibake detection. Any of the following byte sequences inside a
      translation value flags as mojibake (bad UTF-8 round-trip):
        Â  Ã  â€™  â€œ  â€  Ã©  Ã¨  Ã¢  Ã®  Ã´
      The middle-dot `·` and emoji must NOT round-trip to `Â·` / `?`.

  3.  Banned-substring scan. Forbidden user-facing copy:
        - "Error:" / "Erreur :" / "خطأ:" with a `$variable` interpolation
          that leaks Object.toString() to the user
        - "TODO" / "FIXME" / "HACK" left inside a translation value
        - Real-money / cash-out language: "cash out", "real money",
          "paris en ligne", "مراهنات نقدية", "guaranteed",
          "garantie de gain", "ربح مضمون"
        - Mojibake-prone curly quotes left as ASCII art (`''` `""`
          replaced with `'` `"`).

  4.  Optional ASO metadata audit (`--asometa`). Re-checks the
      character-counted strings in `docs/ASO_METADATA.md` against their
      stated platform limits and re-runs the banned-substring scan over
      the long descriptions.

Exit codes:
  0  clean
  1  parity drift
  2  mojibake found
  3  banned substring found
  4  ASO metadata over limit
  5  multiple categories failed
  6  hardcoded EN UI label in Dart
  7  hardcoded FR copy in the presentation layer
  8  i18n key referenced in Dart but absent from every bundle

Usage:
  python scripts/copy_audit.py              # i18n parity + content scan
  python scripts/copy_audit.py --asometa    # also audit ASO_METADATA.md
  python scripts/copy_audit.py --strict     # turn warnings into failures
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Dict, List, Set

# Force UTF-8 stdout so the report renders cleanly on Windows cp1252 shells.
if hasattr(sys.stdout, "reconfigure"):
    try:
        sys.stdout.reconfigure(encoding="utf-8")
        sys.stderr.reconfigure(encoding="utf-8")
    except Exception:
        pass

REPO_ROOT = Path(__file__).resolve().parent.parent
TRANSLATIONS_DIR = REPO_ROOT / "app" / "assets" / "translations"
ASO_METADATA_PATH = REPO_ROOT / "docs" / "ASO_METADATA.md"

# ──────────────────────────────────────────────────────────────────────
# Detection rules
# ──────────────────────────────────────────────────────────────────────

MOJIBAKE_PATTERNS = [
    "Â",  # latin-1 mis-decoded `·`, `é`, etc. typically prefix Â
    "Ã©", "Ã¨", "Ã¢", "Ã®", "Ã´", "Ã ",
    "â€™", "â€œ", "â€",  # smart quotes mis-decoded
    "ðŸ",  # 4-byte emoji round-tripped through latin-1
]

# Banned literal substrings — flagged anywhere they appear, no exceptions.
# Used for engineering leakage and unconditional bans like "win cash".
BANNED_LITERAL = [
    "TODO",
    "FIXME",
    "HACK",
    "win cash",
    "earn cash",
    "real cash",
    "cash prize",
]

# Banned regex — flagged on regex match.
BANNED_REGEX = [
    # Raw exception toString leaks: "Error: $foo" / "Erreur : $foo"
    r"\bError:\s*\$",
    r"\bErreur\s*:\s*\$",
    r"\bخطأ\s*:\s*\$",
]

# Banned-unless-negated. These compliance terms are flagged unless the
# string clearly disclaims them (e.g. "no real money", "without cash
# out"). We allow strings of the form  (no|not|without|never|sans|pas
# de|ليس|ليست|بدون)  +  TERM, but flag everything else.
BANNED_UNLESS_NEGATED = [
    "real money",
    "cash out",
    "cashout",
    "paris en ligne",
    "مراهنات نقدية",
    "guaranteed pick",
    "guaranteed win",
    "garantie de gain",
    "ربح مضمون",
]

# S115 — gambling-verb lexicon, word-boundary regexes, negation-aware.
# Taught to the script after it MISSED live violations on core surfaces:
# EN predict sheet said "YOUR WAGER", AR said رهانك ("your bet"), the FR
# Derby CTA said « PARIER DES COINS » — LAW-13 reds sitting in translation
# VALUES that the substring lists above never covered. Word-boundary
# regexes so 'Paris' (the city / PSG) and 'better' stay clean; the same
# look-back negation window keeps disclaimers legal ("not a betting
# service", « pas un service de paris », ليست خدمة مراهنات).
BANNED_WORD_UNLESS_NEGATED = [
    r"\bpari\b",             # fr — « un pari »
    r"\bparier\b",           # fr — the verb that leaked on the Derby CTA
    r"\bparie[sz]?\b",       # fr — je parie / tu paries / pariez
    r"\bmiser\b",            # fr — unambiguous verb (« mise » alone is not:
                             #      « mise à jour » would false-positive)
    r"\bparis\s+sportifs?\b",  # fr — plural form the \bpari\b regex misses
    r"\bbet(s|ting)?\b",     # en — the predict-sheet leak family
    r"\bwager(s|ed)?\b",     # en — 'YOUR WAGER' was live copy
    r"\bgambl(e|ing)\b",     # en
    r"رهان",                  # ar — رهانك / الرهان (bet). NB: bare راهن is
    r"مراهن",                 # ar — مراهنة/مراهنات. (الراهن = "current" —
                             #      excluded on purpose, would false-positive)
]

# Tokens that, when they precede a banned-unless-negated term within a
# short window (≤ 3 words), neutralize the violation. Comprehensive across
# en/fr/ar.
NEGATION_TOKENS_RE = re.compile(
    # S115 — Arabic tokens must ALSO match with the و- conjunction prefix
    # (وليست خدمة مراهنات) : \b sees و+ل as one word, so bare ليست never
    # matched and the AR disclaimer was flagged as a violation.
    r"\b(no|not|never|without|sans|pas\s+de|n['’]\s*est\s+pas|ne\s+\w+\s+pas)\b"
    r"|(?:و?(?:ليس|ليست|بدون|لا))",
    re.IGNORECASE,
)

# S115 — per-key exemptions: places where naming gambling is the point.
# A moderation REPORT REASON must be able to say "gambling advertisement";
# rewriting it would break the report taxonomy, not improve compliance.
BANNED_SCAN_EXEMPT_KEYS = {
    "chat.report_reason.gambling_ad",
}

# ASO_METADATA.md column claims look like  | Field | Limit | Length | `value` |
ASO_TABLE_ROW_RE = re.compile(
    r"^\|\s*([A-Za-z][A-Za-z ()/]+?)\s*\|\s*(\d+)\s*\|\s*(\d+)\s*\|\s*`([^`]+)`\s*\|\s*$"
)

# ── v18.3.44 — hardcoded EN UI labels in Dart (the nav-bar bug class) ──
# The bottom nav shipped 'Home'/'Explore'/'Chat'/'Profile' hardcoded EN
# on a fr/ar app and this script never saw it (it only scanned JSONs).
# This audit greps app/lib for string literals in UI-LABEL positions
# (Text('…'), label:, title:, hintText:, tooltip:) whose value exactly
# matches a curated dictionary of common English UI words. Exact-match
# against the dictionary keeps false positives ~zero; brand tokens that
# are deliberately locale-neutral are excluded.
DART_LIB_DIR = REPO_ROOT / "app" / "lib"

DART_LABEL_POSITION_RE = re.compile(
    r"(?:\bText\(\s*|\blabel:\s*|\btitle:\s*|\bhintText:\s*|\btooltip:\s*)'([^']{2,40})'"
)

# Exact-match dictionary (case-insensitive). Add words as bugs are found.
EN_UI_WORDS = {
    "home", "explore", "chat", "profile", "settings", "search", "login",
    "log in", "sign in", "sign up", "logout", "log out", "cancel", "next",
    "back", "done", "continue", "submit", "save", "delete", "edit",
    "share", "loading", "welcome", "retry", "error", "success", "confirm",
    "follow", "following", "followers", "unfollow", "play", "play now",
    "see all", "leaderboard", "wallet", "store", "notifications",
    "missions", "history", "close", "skip", "send", "claim", "buy",
}

# Deliberate locale-neutral brand tokens — never flagged.
BRAND_NEUTRAL = {"rivala", "r-coins", "r-coin", "vs", "live", "power", "x"}


def audit_dart_labels() -> List[str]:
    """Flag hardcoded English UI labels in Dart widget label positions."""
    issues: List[str] = []
    if not DART_LIB_DIR.exists():
        return issues
    for path in sorted(DART_LIB_DIR.rglob("*.dart")):
        try:
            text = path.read_text(encoding="utf-8")
        except OSError:
            continue
        for line_no, line in enumerate(text.splitlines(), 1):
            stripped = line.strip()
            if stripped.startswith("//"):
                continue
            if ".tr(" in line:  # already localized on this line
                continue
            for m in DART_LABEL_POSITION_RE.finditer(line):
                value = m.group(1).strip().rstrip(" ✓✗…").strip()
                lower = value.lower()
                if lower in BRAND_NEUTRAL:
                    continue
                if lower in EN_UI_WORDS:
                    rel = path.relative_to(REPO_ROOT)
                    issues.append(
                        f"{rel}:{line_no}  hardcoded EN label '{value}' "
                        f"(wire an i18n key + .tr())"
                    )
            # Second net: ALL-CAPS dictionary words as standalone quoted
            # literals ANYWHERE (catches ternaries feeding a Text(), e.g.
            # isFollowed ? 'FOLLOWING' : 'FOLLOW'). ALL-CAPS exact matches
            # are never map keys/asset paths, so noise stays ~zero.
            for m in re.finditer(r"'([A-Z][A-Z ✓✗]{1,20})'", line):
                value = m.group(1).strip().rstrip(" ✓✗…").strip()
                lower = value.lower()
                if lower in BRAND_NEUTRAL or lower not in EN_UI_WORDS:
                    continue
                rel = path.relative_to(REPO_ROOT)
                issues.append(
                    f"{rel}:{line_no}  hardcoded EN label '{value}' "
                    f"(wire an i18n key + .tr())"
                )
    return sorted(set(issues))


# ──────────────────────────────────────────────────────────────────────
# S120 — the OTHER leak direction: hardcoded FRENCH copy.
#
# The audit above only knew English words, so it happily passed
# 'MON RANG' on the leaderboard, 'ACTIVITÉ GLOBALE' on a whole screen,
# 'GAGNÉ ✓' on the home rail every user sees, and five more. English is
# the primary language: a French literal in code is broken for the
# primary audience AND for Arabic.
#
# The signal is a French-specific accented character inside a quoted
# literal. That is near-zero-noise: identifiers, asset paths and map keys
# are ASCII by convention. Proper nouns that legitimately carry accents
# (team and city names) live in the data layer, which is excluded below.
FRENCH_ACCENTS = set("àâçéèêëîïôûùüÿœÀÂÇÉÈÊËÎÏÔÛÙÜŸŒ")

# S120 — le filet ci-dessus cherche des ACCENTS, donc il a laissé passer
# « Tous » sur la puce de filtre du hub Social : du français au milieu d'un
# écran anglais, visible au premier coup d'œil sur le golden, invisible au
# gate. Un détecteur qui ne voit qu'une moitié du problème donne surtout une
# fausse assurance.
#
# Liste volontairement COURTE et sans ambiguïté : chaque mot est français et
# n'est pas un mot anglais. On n'y met pas « Plus », « Note », « Route »,
# « Chance », « Point », « Important » — ils existent dans les deux langues et
# feraient hurler le gate sur de l'anglais parfaitement légitime. Mieux vaut
# rater un mot que crier au loup : un gate qu'on apprend à ignorer ne sert
# plus à rien.
FRENCH_UNACCENTED = {
    "tous", "toutes", "aucun", "aucune", "suivis", "voir", "jouer",
    "fermer", "annuler", "continuer", "partager", "envoyer", "retour",
    "suivant", "chercher", "choisir", "valider", "ajouter", "supprimer",
    "classement", "boutique", "profil", "accueil", "langue", "pays",
    "equipe", "joueur", "victoire", "defaite", "gains", "mise", "solde",
    "quete", "quetes", "bienvenue", "commencer", "terminer", "aujourd",
}

# Presentation layer = the blocking scope (cleaned to zero in S120).
# Data/demo layers still hold French seed copy; they are reported as a
# non-blocking warning so the debt stays visible without wedging the gate.
PRESENTATION_MARKER = "/presentation/"

# Endonyms. A language picker shows « Français », not "French" — that is the
# whole point of a language picker, in every app that has one. Translating
# these would make the list unusable for the person who needs it most.
FRENCH_LITERAL_EXEMPT = {"français", "français (fr)", "franc"}


def audit_dart_french(strict: bool = False) -> tuple[List[str], List[str]]:
    """Flag hardcoded French literals. Returns (blocking, advisory)."""
    blocking: List[str] = []
    advisory: List[str] = []
    if not DART_LIB_DIR.exists():
        return blocking, advisory
    literal_re = re.compile(r"'([^'\\\n]{2,80})'")
    for path in sorted(DART_LIB_DIR.rglob("*.dart")):
        try:
            text = path.read_text(encoding="utf-8")
        except OSError:
            continue
        rel = path.relative_to(REPO_ROOT)
        posix = path.as_posix()
        is_ui = PRESENTATION_MARKER in posix
        for line_no, line in enumerate(text.splitlines(), 1):
            stripped = line.strip()
            if stripped.startswith("//") or stripped.startswith("///"):
                continue
            if ".tr(" in line:
                continue
            for m in literal_re.finditer(line):
                value = m.group(1)
                accented = any(c in FRENCH_ACCENTS for c in value)
                # Mot-à-mot pour la liste sans accent : « tous » doit sauter,
                # « toussaint » ou « allotous » non.
                bare = any(
                    w.strip(".,!?:;'\"").lower() in FRENCH_UNACCENTED
                    for w in value.split()
                )
                if not accented and not bare:
                    continue
                if "package:" in value or "/" in value:
                    continue
                if value.strip().lower() in FRENCH_LITERAL_EXEMPT:
                    continue
                msg = (
                    f"{rel}:{line_no}  hardcoded FR copy {value!r} "
                    f"(EN is primary — wire an i18n key + .tr())"
                )
                (blocking if is_ui else advisory).append(msg)
    if strict:
        blocking += advisory
        advisory = []
    return sorted(set(blocking)), sorted(set(advisory))


# ──────────────────────────────────────────────────────────────────────
# S120 — the third leak direction: a key that exists in the CODE but in
# NO locale file.
#
# Parity only compares the three JSONs to each other, so a key missing
# from all three passes every gate — and easy_localization renders the
# raw dot-key. Seven of them were live: the Badges screen titled itself
# 'badges.title', the empty Inventory said 'inventory.empty'. On a
# premium app that is the worst-looking bug class there is, and no test
# covered it.
DART_TR_KEY_RE = re.compile(
    r"'([a-z][a-z0-9_]*(?:\.[a-z0-9_]+)+)'\s*\n?\s*\.?tr\("
)


def audit_missing_keys(locales: Dict[str, Dict[str, str]]) -> List[str]:
    """Flag `'a.b.c'.tr()` calls whose key is in no locale bundle."""
    issues: List[str] = []
    if not DART_LIB_DIR.exists() or "en" not in locales:
        return issues
    known: Set[str] = set(locales["en"])
    # `.tr()` on an intermediate node is legal (returns the subtree), so
    # every prefix of a known key counts as resolvable.
    for key in list(known):
        parts = key.split(".")
        for i in range(1, len(parts)):
            known.add(".".join(parts[:i]))
    for path in sorted(DART_LIB_DIR.rglob("*.dart")):
        try:
            text = path.read_text(encoding="utf-8")
        except OSError:
            continue
        for m in DART_TR_KEY_RE.finditer(text):
            key = m.group(1)
            if key in known:
                continue
            line_no = text.count("\n", 0, m.start()) + 1
            rel = path.relative_to(REPO_ROOT)
            issues.append(
                f"{rel}:{line_no}  '{key}'.tr() resolves to NOTHING — "
                f"the raw dot-key renders on screen"
            )
    return sorted(set(issues))


# ──────────────────────────────────────────────────────────────────────
# Helpers
# ──────────────────────────────────────────────────────────────────────

def flatten(obj, prefix: str = "") -> Dict[str, str]:
    out: Dict[str, str] = {}
    if isinstance(obj, dict):
        for k, v in obj.items():
            kk = f"{prefix}.{k}" if prefix else k
            if isinstance(v, dict):
                out.update(flatten(v, kk))
            elif isinstance(v, str):
                out[kk] = v
    return out


def load_locales() -> Dict[str, Dict[str, str]]:
    locales: Dict[str, Dict[str, str]] = {}
    for path in sorted(TRANSLATIONS_DIR.glob("*.json")):
        with path.open(encoding="utf-8") as fh:
            locales[path.stem] = flatten(json.load(fh))
    return locales


def report(issues: List[str], header: str) -> None:
    if not issues:
        return
    print(f"\n— {header} —")
    for line in issues:
        print(f"  {line}")


# ──────────────────────────────────────────────────────────────────────
# Audits
# ──────────────────────────────────────────────────────────────────────

def audit_parity(locales: Dict[str, Dict[str, str]]) -> List[str]:
    """Every locale must share the same key set."""
    if len(locales) < 2:
        return []
    pivot_name, pivot_keys = next(iter(locales.items()))
    pivot: Set[str] = set(pivot_keys)
    issues: List[str] = []
    for name, keys in locales.items():
        if name == pivot_name:
            continue
        only_pivot = pivot - set(keys)
        only_other = set(keys) - pivot
        for k in sorted(only_pivot):
            issues.append(f"{name}.json missing key:  {k}  (present in {pivot_name}.json)")
        for k in sorted(only_other):
            issues.append(f"{pivot_name}.json missing key:  {k}  (present in {name}.json)")
    return issues


def audit_mojibake(locales: Dict[str, Dict[str, str]]) -> List[str]:
    issues: List[str] = []
    for name, keys in locales.items():
        for k, v in keys.items():
            for pattern in MOJIBAKE_PATTERNS:
                if pattern in v:
                    issues.append(f"{name}.json :: {k}  →  contains {pattern!r}")
                    break
    return issues


def audit_banned(locales: Dict[str, Dict[str, str]]) -> List[str]:
    issues: List[str] = []
    for name, keys in locales.items():
        for k, v in keys.items():
            if k in BANNED_SCAN_EXEMPT_KEYS:
                continue
            hit = _scan_banned(v)
            if hit:
                issues.append(f"{name}.json :: {k}  ->  {hit}")
    return issues


def _scan_banned(s: str) -> str | None:
    """Return a description of the first banned hit, or None if clean."""
    lower = s.lower()
    for needle in BANNED_LITERAL:
        if needle.lower() in lower:
            return f"contains banned literal {needle!r}"
    for pattern in BANNED_REGEX:
        if re.search(pattern, s):
            return f"matches banned regex /{pattern}/"
    for term in BANNED_UNLESS_NEGATED:
        idx = lower.find(term.lower())
        if idx == -1:
            continue
        # Look back ~25 chars (≈ 3-4 words) for a negation token. If
        # found, the term is disclaimed and we skip; otherwise flag.
        window_start = max(0, idx - 25)
        prefix = s[window_start:idx]
        if NEGATION_TOKENS_RE.search(prefix):
            continue
        return f"contains promotional {term!r} (no negation in preceding window)"
    # S115 — gambling-verb lexicon: word-boundary regexes with the same
    # negation window as the substring list above.
    for pattern in BANNED_WORD_UNLESS_NEGATED:
        m = re.search(pattern, s, re.IGNORECASE)
        if m is None:
            continue
        window_start = max(0, m.start() - 25)
        prefix = s[window_start:m.start()]
        if NEGATION_TOKENS_RE.search(prefix):
            continue
        return f"contains gambling lexicon /{pattern}/ ({m.group(0)!r})"
    return None


def audit_aso_metadata() -> List[str]:
    if not ASO_METADATA_PATH.exists():
        return [f"missing: {ASO_METADATA_PATH.relative_to(REPO_ROOT)}"]
    issues: List[str] = []
    with ASO_METADATA_PATH.open(encoding="utf-8") as fh:
        for line_no, line in enumerate(fh, 1):
            m = ASO_TABLE_ROW_RE.match(line)
            if not m:
                continue
            field, limit_str, claimed_len_str, value = m.groups()
            limit = int(limit_str)
            claimed = int(claimed_len_str)
            actual = len(value)
            if actual > limit:
                issues.append(
                    f"line {line_no}: '{field}' = {actual}/{limit} chars (OVER LIMIT)"
                )
            elif actual != claimed:
                issues.append(
                    f"line {line_no}: '{field}' claims {claimed} chars but is actually {actual}"
                )
    return issues


# ──────────────────────────────────────────────────────────────────────
# Entry point
# ──────────────────────────────────────────────────────────────────────

def main() -> int:
    parser = argparse.ArgumentParser(description="LAW-13 copy audit + i18n parity")
    parser.add_argument(
        "--asometa",
        action="store_true",
        help="also audit docs/ASO_METADATA.md character counts",
    )
    parser.add_argument(
        "--strict",
        action="store_true",
        help="treat soft warnings (e.g. claimed-vs-actual length drift) as failures",
    )
    args = parser.parse_args()

    locales = load_locales()
    if not locales:
        print(f"NO LOCALES FOUND under {TRANSLATIONS_DIR.relative_to(REPO_ROOT)}")
        return 1

    parity = audit_parity(locales)
    mojibake = audit_mojibake(locales)
    banned = audit_banned(locales)
    dart_labels = audit_dart_labels()
    dart_fr, dart_fr_soft = audit_dart_french(strict=args.strict)
    ghost_keys = audit_missing_keys(locales)
    asometa = audit_aso_metadata() if args.asometa else []

    leaf_summary = ", ".join(
        f"{name}={len(keys)}" for name, keys in sorted(locales.items())
    )
    print(f"i18n leaves: {leaf_summary}")

    report(parity, "PARITY DRIFT")
    report(mojibake, "MOJIBAKE")
    report(banned, "BANNED SUBSTRING")
    report(dart_labels, "HARDCODED EN UI LABELS (Dart)")
    report(dart_fr, "HARDCODED FR COPY (Dart, presentation)")
    report(ghost_keys, "UNRESOLVABLE i18n KEYS (Dart)")
    if dart_fr_soft:
        print(
            f"\n· {len(dart_fr_soft)} hardcoded FR literals outside the "
            f"presentation layer (demo/seed copy) — advisory, "
            f"run --strict to make them blocking"
        )
    if args.asometa:
        report(asometa, "ASO METADATA")

    fail_codes: List[int] = []
    if parity:
        fail_codes.append(1)
    if mojibake:
        fail_codes.append(2)
    if banned:
        fail_codes.append(3)
    if dart_labels:
        fail_codes.append(6)
    if dart_fr:
        fail_codes.append(7)
    if ghost_keys:
        fail_codes.append(8)
    if asometa and any("OVER LIMIT" in m for m in asometa):
        fail_codes.append(4)
    if asometa and args.strict and asometa:
        # claimed-vs-actual drift only fails under --strict
        if 4 not in fail_codes:
            fail_codes.append(4)

    if not fail_codes:
        print("\n✓ copy audit clean")
        return 0
    if len(fail_codes) > 1:
        print(f"\n✗ {len(fail_codes)} categories failed")
        return 5
    print(f"\n✗ failed (exit {fail_codes[0]})")
    return fail_codes[0]


if __name__ == "__main__":
    sys.exit(main())
