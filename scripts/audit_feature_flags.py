#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
audit_feature_flags.py — recensement REPRODUCTIBLE des flags sans lecteur.

## Pourquoi ce script existe

Le nombre de « flags zombies » a bouge QUATRE fois entre sessions :
13 -> 55 -> 41 -> 37 -> 35. Jamais parce que le code changeait : parce que
chaque session le recomptait a la main, avec une methode legerement
differente. Un chiffre qui bouge sans que rien ne bouge n'est pas une mesure,
c'est une rumeur — et on a planifie dessus deux fois.

Deux pieges ont produit les ecarts, tous deux corriges ici :

  1. **Les commentaires comptaient comme des lecteurs.** Mes propres
     commentaires de migration (« ce flag n'est lu par personne ») faisaient
     passer le flag pour lu. Le corpus est donc depouille de ses commentaires
     SQL / TS / Dart avant recherche.
  2. **La sous-chaine comptait comme une correspondance.** `trading_enabled`
     est lu ; `match_trading_enabled` ne l'est pas — mais un grep naif du
     second trouve le premier, et inversement. La recherche est donc ancree
     sur le nom COMPLET du flag.

## Ce que le script ne sait PAS faire, et qu'il ne pretend pas

Il dit « personne ne lit ce flag ». Il ne dit pas ce que ca veut dire. Le tri
reste manuel, et il n'a que trois issues — les confondre est ce qui a fait
sous-estimer ce chantier deux fois :

  * **A — a brancher** : la valeur vit en dur ailleurs dans le code. Le flag
    est un interrupteur debranche ; le rebrancher est un travail d'une heure
    (cf. `0158` pour le parrainage, `0172` pour le classement : semer la
    valeur VIVANTE, lire avec cette valeur en repli, zero changement de
    comportement).
  * **B — a construire** : la valeur n'existe nulle part. Le flag decrit une
    fonctionnalite non ecrite ; c'est des jours, pas une heure.
  * **C — a desactiver** : le flag annonce une regle DIFFERENTE de celle qui
    s'applique. C'est le seul cas dangereux — un operateur qui le lit en tire
    une conclusion fausse, ou change sa valeur et n'obtient rien.

Sortie : liste triee + total. `--json` pour comparer deux mesures.
Le script n'echoue jamais sur le nombre : un flag mort n'est pas une panne
de build, et une porte rouge en permanence finit ignoree.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MIG_DIR = ROOT / "supabase" / "migrations"

# Ou les flags sont SEMES : uniquement les migrations.
# Ou ils sont LUS : partout ailleurs, plus les migrations elles-memes
# (une fonction SQL lit `feature_flags WHERE key = '...'`).
READ_ROOTS = [
    ROOT / "supabase" / "migrations",
    ROOT / "supabase" / "functions",
    ROOT / "app" / "lib",
    ROOT / "web" / "src",
]
READ_SUFFIXES = {".sql", ".ts", ".tsx", ".dart", ".js", ".jsx"}

# ── Semis ────────────────────────────────────────────────────────────────
# INSERT INTO feature_flags ... VALUES ('key', ...) — la forme utilisee par
# les 40+ migrations qui en posent. On ne cherche pas a parser le SQL : on
# releve les cles citees dans un bloc INSERT sur feature_flags.
SEED_BLOCK_RX = re.compile(
    r"INSERT\s+INTO\s+feature_flags\b(.*?);", re.IGNORECASE | re.DOTALL
)
QUOTED_KEY_RX = re.compile(r"\(\s*'([a-z0-9_]+)'\s*,")

# ── Deprecations ─────────────────────────────────────────────────────────
# `UPDATE feature_flags SET is_active = false ... WHERE key IN ('a','b')` :
# le flag a ete TRIE, pas oublie. Sans cette detection il sortait quand meme
# du recensement — mais par accident : son nom apparait dans la clause WHERE
# de la migration, ce que la recherche prenait pour une lecture. Un compte
# juste pour une mauvaise raison redevient faux des qu'on touche au script.
DEPRECATE_BLOCK_RX = re.compile(
    r"UPDATE\s+feature_flags\s+SET\b(.*?);", re.IGNORECASE | re.DOTALL
)
INACTIVE_RX = re.compile(r"is_active\s*=\s*false", re.IGNORECASE)
WHERE_KEY_RX = re.compile(r"'([a-z0-9_]+)'")

# ── Depouillement des commentaires ───────────────────────────────────────
SQL_LINE_COMMENT_RX = re.compile(r"--[^\n]*")
C_LINE_COMMENT_RX = re.compile(r"//[^\n]*")
BLOCK_COMMENT_RX = re.compile(r"/\*.*?\*/", re.DOTALL)


def strip_comments(text: str, suffix: str) -> str:
    """Retire les commentaires — ils ne LISENT rien.

    C'est la correction qui a fait passer le compte de 41 a 37 : une phrase
    comme « ce flag n'a aucun lecteur » contient le nom du flag, donc un grep
    brut le declare lu. Le commentaire qui constate la mort du flag le
    ressuscitait dans la mesure.
    """
    if suffix == ".sql":
        return SQL_LINE_COMMENT_RX.sub(" ", BLOCK_COMMENT_RX.sub(" ", text))
    return C_LINE_COMMENT_RX.sub(" ", BLOCK_COMMENT_RX.sub(" ", text))


def collect_seeded() -> dict[str, str]:
    """{cle: fichier de premier semis}."""
    seeded: dict[str, str] = {}
    for path in sorted(MIG_DIR.glob("*.sql")):
        body = strip_comments(path.read_text(encoding="utf-8"), ".sql")
        for block in SEED_BLOCK_RX.findall(body):
            for key in QUOTED_KEY_RX.findall(block):
                seeded.setdefault(key, path.name)
    return seeded


def collect_deprecated() -> dict[str, str]:
    """{cle: migration qui l'a passee en is_active = false}.

    On ne lit que la clause WHERE : les cles citees dans le SET (a l'interieur
    d'une `description`) ne sont pas des cibles. D'ou le decoupage sur WHERE.
    """
    dead: dict[str, str] = {}
    for path in sorted(MIG_DIR.glob("*.sql")):
        body = strip_comments(path.read_text(encoding="utf-8"), ".sql")
        for block in DEPRECATE_BLOCK_RX.findall(body):
            if not INACTIVE_RX.search(block):
                continue
            _, _, where = block.partition("WHERE")
            for key in WHERE_KEY_RX.findall(where):
                dead.setdefault(key, path.name)
    return dead


def collect_corpus() -> list[tuple[Path, str]]:
    """Le code, commentaires retires. Les semis restent dedans a dessein :
    ils sont retires cle par cle au moment de la recherche (cf. read_hits)."""
    corpus: list[tuple[Path, str]] = []
    for root in READ_ROOTS:
        if not root.exists():
            continue
        for path in root.rglob("*"):
            if not path.is_file() or path.suffix not in READ_SUFFIXES:
                continue
            try:
                text = path.read_text(encoding="utf-8")
            except (UnicodeDecodeError, OSError):
                continue
            corpus.append((path, strip_comments(text, path.suffix)))
    return corpus


def read_hits(key: str, corpus: list[tuple[Path, str]]) -> list[str]:
    """Fichiers qui MENTIONNENT `key` hors semis et hors commentaire.

    Le nom est ancre : `\\b` de part et d'autre, sinon `trading_enabled`
    (lu) ferait passer `match_trading_enabled` (mort) pour vivant.
    """
    anchored = re.compile(r"(?<![A-Za-z0-9_])" + re.escape(key) + r"(?![A-Za-z0-9_])")
    admin_ctx = re.compile(
        r"(?:INSERT\s+INTO|UPDATE)\s+feature_flags\b.*?;", re.IGNORECASE | re.DOTALL
    )
    hits: list[str] = []
    for path, text in corpus:
        # Neutraliser les blocs d'administration du catalogue : SEMER un flag
        # ou le DESACTIVER n'est pas le LIRE. Sans ca, la migration qui
        # constate la mort d'un flag le fait passer pour vivant — le meme
        # piege que les commentaires, une couche plus bas.
        probe = admin_ctx.sub(" ", text) if path.suffix == ".sql" else text
        if anchored.search(probe):
            hits.append(str(path.relative_to(ROOT)))
    return hits


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--json", action="store_true", help="sortie machine")
    ap.add_argument(
        "--key", help="auditer UNE cle et lister ses lecteurs (pour le tri manuel)"
    )
    args = ap.parse_args()

    seeded = collect_seeded()
    deprecated = collect_deprecated()
    corpus = collect_corpus()

    if args.key:
        hits = read_hits(args.key, corpus)
        seed = seeded.get(args.key, "(jamais semee)")
        print(f"{args.key}  — semee dans {seed}")
        if args.key in deprecated:
            print(f"  DESACTIVEE par {deprecated[args.key]} (is_active = false)")
        if hits:
            print(f"  LU par {len(hits)} fichier(s) :")
            for h in hits:
                print(f"    {h}")
        else:
            print("  AUCUN lecteur.")
        return 0

    zombies = {
        k: v
        for k, v in sorted(seeded.items())
        if k not in deprecated and not read_hits(k, corpus)
    }

    if args.json:
        print(
            json.dumps(
                {
                    "seeded": len(seeded),
                    "deprecated": dict(sorted(deprecated.items())),
                    "zombies": zombies,
                },
                indent=1,
                ensure_ascii=False,
                sort_keys=True,
            )
        )
        return 0

    print(f"Flags semes         : {len(seeded)}")
    print(f"Desactives (tries)  : {len(deprecated)}")
    print(f"Sans aucun lecteur  : {len(zombies)}\n")
    for key, seed_file in zombies.items():
        print(f"  {key:38s} {seed_file}")
    print(
        "\nTri manuel — trois issues, ne pas les confondre :"
        "\n  A a brancher (valeur en dur ailleurs)  ~1 h"
        "\n  B a construire (valeur nulle part)     jours"
        "\n  C a desactiver (annonce une AUTRE regle que celle appliquee)"
        "\nDetail d'une cle : --key <nom>"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
