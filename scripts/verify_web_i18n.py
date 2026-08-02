"""Porte i18n de la vitrine web (`web/`).

Pourquoi ce script existe
-------------------------
L'app Flutter a deux filets (`verify_i18n.py`, `copy_audit.py`). La vitrine
n'en avait AUCUN — et c'est exactement pour ca que deux commits ont pu
annoncer « la vitrine parle trois langues » alors que la mesure donnait
102 chaines francaises en dur dans 11 fichiers, dont les deux pages legales
a 100 %.

Il fait quatre controles, dans l'ordre de gravite :

1. PARITE — les trois dictionnaires portent exactement les memes cles.
2. CLE FANTOME — toute cle lue dans le code existe dans les trois bundles.
   C'est le controle qui empeche `t.home.hero` d'afficher `undefined`.
3. FRANCAIS EN DUR — aucun texte francais visible dans le JSX. L'anglais est
   la langue primaire ; du francais code en dur casse l'audience principale
   ET l'arabe. Le detecteur cherche des MOTS-OUTILS, pas des accents : la
   lecon de « Tous » passe sur un ecran anglais est deja payee.
4. CLE ORPHELINE (advisory) — une cle semee dans les dictionnaires que
   personne ne lit. Trois fois dans ce projet un asset a ete livre sans
   jamais etre monte ; `privacy.useTitle` etait seme et la page rendait du
   francais en dur juste a cote.

Usage :
    python3 scripts/verify_web_i18n.py            # 1-3 bloquants, 4 advisory
    python3 scripts/verify_web_i18n.py --strict   # 4 devient bloquant aussi
"""

import json
import re
import sys
from pathlib import Path

LOCALES = ("en", "fr", "ar")

ROOT = Path(__file__).resolve().parent.parent
WEB = ROOT / "web"
DICT_DIR = WEB / "src" / "dictionaries"
SRC_DIR = WEB / "src"

# ---------------------------------------------------------------------------
# Detecteur de francais
# ---------------------------------------------------------------------------
# Des MOTS-OUTILS, pas des accents. Un detecteur qui ne cherche que les
# accents rassure a tort : « Tous » n'en a aucun et sortait sur un ecran
# anglais. Chaque mot ci-dessous est soit inexistant en anglais, soit d'un
# sens si different qu'une collision est improbable dans une phrase courte.
FRENCH_WORDS = r"""
le la les un une des du de au aux et ou est sont etre ete
ton ta tes tu toi vos votre notre nos mon ma mes son ses leur leurs
pour avec sans dans sur sous vers chez entre depuis pendant
plus moins tres trop tout tous toute toutes chaque aucun aucune
jour jours semaine semaines mois annee annees
gratuit gratuite gagne gagner gagnes gagnez gagnants
classement classements amis joueurs joueuse
pronostic pronostics prediction predictions pari paris parie parier
misez mise mises choisis choisir choix
arene arene entre prouve prouver suis suivre rejoins rejoindre
voir ouvrir ouvre ferme fermer redirection bientot
canal canaux apercu configuration visibilite achete acheter achat achats
attire attirer prochain prochains prochaine connais connaitre
resultat resultats coup envoi
donnees donnee utilisation utilisateur conditions confidentialite
derniere dernier mise politique droits conservation
virtuels virtuel virtuelle reelle reel monnaie monnaies
"""
FRENCH_RX = re.compile(
    r"(?i)\b(" + "|".join(FRENCH_WORDS.split()) + r")\b"
)

# Deux mots-outils suffisent a lever le doute ; un seul peut etre un faux
# ami (« sur », « son », « plus », « mission » sont aussi anglais ou latins).
FRENCH_MIN_HITS = 2

# Accents : un seul suffit, aucune langue de la vitrine n'en porte a part
# le francais.
ACCENT_RX = re.compile(r"[àâäçéèêëîïôöùûüÀÂÄÇÉÈÊËÎÏÔÖÙÛÜ]")

# ---------------------------------------------------------------------------
# Extraction
# ---------------------------------------------------------------------------
# Texte entre deux balises JSX : `>Bonjour le monde<`
TAG_TEXT_RX = re.compile(r">\s*([^<>{}\n][^<>{}]{2,}?)\s*<")
# Attributs qui finissent a l'ecran ou dans un lecteur d'ecran
ATTR_RX = re.compile(
    r"\b(?:alt|title|placeholder|aria-label|label|aria-description)="
    r"[\"']([^\"']{3,})[\"']"
)
# Lectures de dictionnaire : `t.home.steps.predictTitle`
T_REF_RX = re.compile(r"\bt\.([a-zA-Z][a-zA-Z0-9_]*(?:\.[a-zA-Z][a-zA-Z0-9_]*)+)")

# Interpolation OUBLIEE : `alt="{t.install.appStore}"`.
#
# En JSX, des accolades DANS une chaine ne sont pas une interpolation — c'est
# du texte. L'attribut rend litteralement « {t.install.appStore} » a l'ecran.
# Deux occurrences vivaient dans `InstallClient.tsx` ; aucun des controles
# precedents ne pouvait les voir, parce que ce n'est ni du francais, ni une
# cle manquante : la cle est juste, elle n'est pas LUE. C'est la variante
# JSX du piege maison « un asset livre n'est pas un asset monte ».
LITERAL_INTERP_RX = re.compile(r"=\s*[\"']\s*\{\s*t\.[a-zA-Z]")

# Fichiers hors perimetre : pas de texte utilisateur.
SKIP_PARTS = {"node_modules", ".next", "dictionaries"}


def strip_comments(src: str) -> str:
    """Retire commentaires de bloc, `///` et `//`.

    Les commentaires de ce depot sont ecrits en francais par convention —
    les scanner produirait 100 % de faux positifs.
    """
    src = re.sub(r"/\*.*?\*/", "", src, flags=re.S)
    src = re.sub(r"^[ \t]*///.*$", "", src, flags=re.M)
    src = re.sub(r"^[ \t]*//.*$", "", src, flags=re.M)
    return src


def looks_french(text: str) -> bool:
    stripped = text.strip()
    if len(stripped) < 4:
        return False
    # Une URL, une classe CSS ou un identifiant n'est pas une phrase.
    if re.fullmatch(r"[\w\-./:@#]+", stripped):
        return False
    hits = len(set(m.group(0).lower() for m in FRENCH_RX.finditer(stripped)))
    if hits >= FRENCH_MIN_HITS:
        return True
    return bool(ACCENT_RX.search(stripped)) and hits >= 1


def flatten(d: dict, prefix: str = "") -> dict:
    out = {}
    for k, v in d.items():
        full = f"{prefix}.{k}" if prefix else k
        if isinstance(v, dict):
            out.update(flatten(v, full))
        else:
            out[full] = v
    return out


def source_files():
    for path in sorted(SRC_DIR.rglob("*")):
        if path.suffix not in (".tsx", ".ts"):
            continue
        if SKIP_PARTS & set(path.parts):
            continue
        yield path


def main() -> int:
    strict = "--strict" in sys.argv
    errors: list[str] = []
    advisories: list[str] = []

    # --- 1. Parite -----------------------------------------------------
    dicts = {}
    for locale in LOCALES:
        path = DICT_DIR / f"{locale}.json"
        if not path.exists():
            errors.append(f"dictionnaire manquant : {path.relative_to(ROOT)}")
            continue
        with path.open(encoding="utf-8") as fh:
            dicts[locale] = flatten(json.load(fh))
        print(f"{locale}.json : {len(dicts[locale])} cles")

    if len(dicts) != len(LOCALES):
        for e in errors:
            print(f"ERREUR  {e}")
        return 1

    reference = set(dicts["en"])
    for locale in LOCALES[1:]:
        missing = reference - set(dicts[locale])
        extra = set(dicts[locale]) - reference
        for k in sorted(missing):
            errors.append(f"[parite] {locale}.json : cle absente `{k}`")
        for k in sorted(extra):
            errors.append(f"[parite] {locale}.json : cle en trop `{k}`")

    # Une valeur vide passe la parite mais rend une chaine vide a l'ecran.
    for locale in LOCALES:
        for k, v in dicts[locale].items():
            if isinstance(v, str) and not v.strip():
                errors.append(f"[vide] {locale}.json : `{k}` est vide")

    # --- 2 & 3. Balayage du code --------------------------------------
    referenced: set[str] = set()
    for path in source_files():
        raw = path.read_text(encoding="utf-8")
        src = strip_comments(raw)
        rel = path.relative_to(ROOT)

        for m in T_REF_RX.finditer(src):
            chain = m.group(1)
            # Une chaine peut porter un appel de methode : `t.referral.body
            # .split("{bonus}")`. La cle est `referral.body`, pas
            # `referral.body.split`. On retient donc le plus long PREFIXE qui
            # existe — sans ca le script signalait une cle fantome sur du code
            # parfaitement correct, et un filet qui crie a tort finit ignore.
            parts = chain.split(".")
            hit = None
            for n in range(len(parts), 0, -1):
                candidate = ".".join(parts[:n])
                if candidate in reference:
                    hit = candidate
                    break
            if hit:
                referenced.add(hit)
            else:
                line = src[: m.start()].count("\n") + 1
                errors.append(
                    f"[cle fantome] {rel}:{line} : `t.{chain}` "
                    f"n'existe dans aucun dictionnaire"
                )

        for m in LITERAL_INTERP_RX.finditer(src):
            line = src[: m.start()].count("\n") + 1
            errors.append(
                f"[interpolation oubliee] {rel}:{line} : des accolades DANS "
                f"une chaine ne sont pas une interpolation JSX — l'attribut "
                f"rend la cle en clair"
            )

        for rx, kind in ((TAG_TEXT_RX, "texte"), (ATTR_RX, "attribut")):
            for m in rx.finditer(src):
                text = m.group(1).strip()
                if not looks_french(text):
                    continue
                line = src[: m.start()].count("\n") + 1
                snippet = re.sub(r"\s+", " ", text)[:70]
                errors.append(
                    f"[francais en dur] {rel}:{line} ({kind}) : {snippet}"
                )

    # --- 4. Cles orphelines (advisory) --------------------------------
    for key in sorted(reference - referenced):
        advisories.append(f"[orpheline] `{key}` n'est lue nulle part")

    # --- Rendu ---------------------------------------------------------
    print()
    if advisories:
        for a in advisories:
            print(f"ADVISORY  {a}")
        print(f"\n{len(advisories)} advisory")
    if errors:
        for e in errors:
            print(f"ERREUR    {e}")
        print(f"\n{len(errors)} erreur(s) — porte FERMEE")
        return 1
    if advisories and strict:
        print("\n--strict : les advisories deviennent bloquantes — porte FERMEE")
        return 1

    print("Porte i18n web : OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
