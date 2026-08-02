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
cours ceci cela afin ainsi alors encore toujours jamais rien
quand comme selon puis dont doit peut faut faire fait dire
etait etaient sera seront leur leurs meme memes autre autres
en ne se ce que qui si gagnant gagnante perdu perdue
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
# Le texte entre balises est extrait par un scanner LINEAIRE (`jsx_text_runs`)
# et non par une regex. Une regex `>\s*(...)?\s*<` part en backtracking
# catastrophique des que la source contient de longues plages d'espaces —
# exactement ce que produit la neutralisation des interpolations. Mesure :
# la porte ne rendait plus la main en 120 s. Un lineaire n'a pas ce risque.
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

# Francais dans un LITTERAL JS, hors de tout JSX.
#
# Le scanner de texte JSX ne peut pas voir `title: "Mes picks du jour"` : ce
# n'est pas du texte entre balises, c'est une valeur. Trois defauts reels ont
# vecu dans cet angle mort — les valeurs par defaut du formulaire de stand
# (francaises pour tout le monde), les deux libelles d'etat du TOTW, et les
# titres/sous-titres du catalogue de derbies, qui alimentent pourtant trois
# surfaces indexables.
#
# C'est exactement la lecon deja payee cote app : « copy_audit ne voit que ce
# qu'on lui apprend — les litteraux Dart de labels sont scannes depuis
# v18.3.45 ». La meme classe de fuite existait cote web.
JS_STRING_RX = re.compile(r"[\"']([^\"'\n\\]{8,})[\"']")

# Ce qu'un litteral peut etre sans etre du texte utilisateur.
#
# ATTENTION a la casse : une premiere version portait `(?i)` en tete, ce qui
# rendait l'heuristique « classes Tailwind » insensible a la casse — elle
# avalait alors « Mes picks du jour » et le detecteur ne trouvait plus rien.
# Les classes utilitaires sont minuscules PAR DEFINITION ; c'est precisement
# ce qui les distingue d'une phrase. Seuls les prefixes d'URL tolerent la
# casse libre.
NON_TEXT_HINTS = re.compile(
    r"^(?i:https?:|mailto:|tel:|data:)"        # URL
    r"|^[./#@]"                                 # chemin, ancre, handle
    r"|^[A-Za-z0-9_-]+$"                        # identifiant, slug, cle
    r"|^[a-z0-9-]+/[a-z0-9-]+$"                 # type MIME, chemin court
    r"|^[a-z][a-z0-9:-]*(?:\s+[a-z0-9:./\[\]#()%-]+)+$"  # classes Tailwind
    r"|^[a-z-]+\([^)]*\)$"                      # valeur CSS : clamp(...), rgba(...)
)

# Fichiers hors perimetre : pas de texte utilisateur.
SKIP_PARTS = {"node_modules", ".next", "dictionaries"}


def jsx_text_runs(src: str):
    """Rend les (ligne, texte) du contenu textuel JSX, en un seul passage.

    Le scanner ignore ce qui est entre `<` et `>` (les balises) et ce qui est
    entre accolades (les interpolations, imbrication comprise). Ce qui reste
    est du texte destine a l'ecran.

    Il remplace une regex `>...<` qui avait deux defauts, l'un cache par
    l'autre :
      1. elle excluait les accolades, donc ne voyait AUCUN texte melange a
         une interpolation — « Tu paieras le prix surge : {prix} » est passe
         sous ce trou pendant que ses voisines etaient signalees ;
      2. corriger (1) en neutralisant les interpolations lui donnait de
         longues plages d'espaces, ou son quantificateur paresseux partait en
         backtracking catastrophique — la porte ne rendait plus la main.
    """
    buf: list[str] = []
    start_line = 1
    line = 1
    depth = 0
    in_tag = False
    for ch in src:
        if ch == "\n":
            line += 1
        if depth > 0:
            if ch == "{":
                depth += 1
            elif ch == "}":
                depth -= 1
            continue
        if in_tag:
            if ch == ">":
                in_tag = False
                buf, start_line = [], line
            continue
        if ch == "<":
            in_tag = True
            text = "".join(buf).strip()
            if text:
                yield start_line, text
            buf = []
            continue
        if ch == "{":
            depth = 1
            text = "".join(buf).strip()
            if text:
                yield start_line, text
            buf, start_line = [], line
            continue
        if not buf:
            start_line = line
        buf.append(ch)
    text = "".join(buf).strip()
    if text:
        yield start_line, text


def blank_jsx_expressions(src: str) -> str:
    """Remplace chaque bloc `{...}` par un espace, en respectant l'imbrication.

    Sans ca, `TAG_TEXT_RX` (qui exclut les accolades) ne voit AUCUN texte
    melange a une interpolation. C'est reel, pas theorique : la ligne
    « Tu paieras le prix surge : {selectedEffective.effective_price_usd} »
    est passee sous ce trou, alors que les phrases voisines sans accolade
    etaient signalees. Un detecteur qui ne voit qu'une moitie rassure a tort
    — la lecon est deja au registre, elle valait d'etre appliquee ici.

    Les positions sont preservees (meme longueur) pour que les numeros de
    ligne rapportes restent justes.
    """
    out = list(src)
    depth = 0
    for i, ch in enumerate(src):
        if ch == "{":
            depth += 1
        if depth > 0:
            out[i] = "\n" if ch == "\n" else " "
        if ch == "}" and depth > 0:
            depth -= 1
    return "".join(out)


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

        for line, text in jsx_text_runs(src):
            if looks_french(text):
                snippet = re.sub(r"\s+", " ", text)[:70]
                errors.append(
                    f"[francais en dur] {rel}:{line} (texte) : {snippet}"
                )

        for m in ATTR_RX.finditer(src):
            text = m.group(1).strip()
            if looks_french(text):
                line = src[: m.start()].count("\n") + 1
                snippet = re.sub(r"\s+", " ", text)[:70]
                errors.append(
                    f"[francais en dur] {rel}:{line} (attribut) : {snippet}"
                )

        for m in JS_STRING_RX.finditer(src):
            text = m.group(1).strip()
            if NON_TEXT_HINTS.search(text) or not looks_french(text):
                continue
            line = src[: m.start()].count("\n") + 1
            snippet = re.sub(r"\s+", " ", text)[:70]
            errors.append(
                f"[francais en dur] {rel}:{line} (litteral) : {snippet}"
            )

    # --- 4. Cles orphelines (advisory) --------------------------------
    #
    # LIMITE CONNUE, et c'est pour ca que ce controle est advisory et non
    # bloquant : il ne voit que les acces en CHAINE POINTEE (`t.a.b`). Un
    # acces calcule — `t.derbies[meta.titleKey]`, ou la cle vient d'un
    # catalogue — lui est invisible. Les huit cles `derbies.*` sont
    # signalees ici alors qu'elles sont bien lues.
    #
    # Ne PAS « nettoyer » une cle sur la seule foi de cette liste : verifier
    # d'abord qu'aucun acces calcule ne la consomme. La rendre bloquante
    # ferait supprimer des cles vivantes, ce qui est pire que le bruit
    # qu'elle evite.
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
