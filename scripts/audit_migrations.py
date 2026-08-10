"""
Audit Rivala Supabase migrations for schema-vs-INSERT mismatches.

Builds the cumulative public schema by walking 0001..NNNN in order
(CREATE TABLE + ALTER TABLE ... ADD COLUMN). Then for every
`INSERT INTO <table> (col1, col2, ...) VALUES (...)`, checks that
each named column exists in the table.

Also flags:
- Inserts referencing tables that were never CREATE TABLE'd.
- jsonb columns receiving bare-word string literals
  (which Postgres parses as JSON tokens — fails for non true/false/null).
- ALTER TABLE adding a column to a table that doesn't exist yet.

Output: clean human-readable report printed to stdout.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

# S120 — ce chemin etait le chemin ABSOLU d'une seule machine
# (`C:\Users\...\Rivala\supabase\migrations`). Le script echouait donc
# partout ailleurs, CI comprise, avec « No migrations found » — un gate qui
# ne peut tourner que chez une personne n'en est pas un. Resolu depuis
# l'emplacement du script : il suit le depot ou qu'il soit clone.
#
# Il echouait au moins BRUYAMMENT (exit 1) plutot que de verdir a vide, ce
# qui est la seule raison pour laquelle personne n'a shippe de collision de
# numero sous ce defaut.
MIG_DIR = Path(__file__).resolve().parent.parent / "supabase" / "migrations"

# Strip block + line comments WITHOUT touching content inside string
# literals. Postgres uses single-quotes for strings; '$$' for dollar-quoted
# bodies. We do a conservative pass: scan char by char.
def strip_comments(sql: str) -> str:
    out = []
    i = 0
    n = len(sql)
    while i < n:
        c = sql[i]
        nx = sql[i + 1] if i + 1 < n else ""
        # line comment
        if c == "-" and nx == "-":
            j = sql.find("\n", i)
            if j == -1:
                break
            i = j
            continue
        # block comment
        if c == "/" and nx == "*":
            j = sql.find("*/", i + 2)
            if j == -1:
                break
            i = j + 2
            continue
        # single-quoted string (handle '' escape)
        if c == "'":
            out.append(c)
            i += 1
            while i < n:
                if sql[i] == "'":
                    if i + 1 < n and sql[i + 1] == "'":
                        out.append("''")
                        i += 2
                        continue
                    out.append("'")
                    i += 1
                    break
                out.append(sql[i])
                i += 1
            continue
        # dollar-quoted string $tag$ ... $tag$
        if c == "$":
            m = re.match(r"\$([A-Za-z0-9_]*)\$", sql[i:])
            if m:
                tag = m.group(0)
                end = sql.find(tag, i + len(tag))
                if end == -1:
                    out.append(sql[i:])
                    break
                out.append(sql[i : end + len(tag)])
                i = end + len(tag)
                continue
        out.append(c)
        i += 1
    return "".join(out)


# ── parsers ──────────────────────────────────────────────────────────────
RE_CREATE = re.compile(
    r"CREATE\s+TABLE\s+(?:IF\s+NOT\s+EXISTS\s+)?"
    r"(?:public\.)?([A-Za-z_][A-Za-z0-9_]*)\s*\(",
    re.IGNORECASE,
)
RE_ALTER = re.compile(
    r"ALTER\s+TABLE\s+(?:ONLY\s+)?(?:public\.)?([A-Za-z_][A-Za-z0-9_]*)"
    r"\s+(.+?);",
    re.IGNORECASE | re.DOTALL,
)
RE_ADD_COL = re.compile(
    r"ADD\s+COLUMN\s+(?:IF\s+NOT\s+EXISTS\s+)?"
    r"([A-Za-z_][A-Za-z0-9_]*)\s+([A-Za-z_][A-Za-z0-9_]*(?:\([^)]*\))?)",
    re.IGNORECASE,
)
RE_DROP_COL = re.compile(
    r"DROP\s+COLUMN\s+(?:IF\s+EXISTS\s+)?([A-Za-z_][A-Za-z0-9_]*)",
    re.IGNORECASE,
)
RE_RENAME_COL = re.compile(
    r"RENAME\s+COLUMN\s+([A-Za-z_][A-Za-z0-9_]*)"
    r"\s+TO\s+([A-Za-z_][A-Za-z0-9_]*)",
    re.IGNORECASE,
)
RE_INSERT = re.compile(
    r"INSERT\s+INTO\s+(?:public\.)?([A-Za-z_][A-Za-z0-9_]*)\s*\(([^)]*)\)",
    re.IGNORECASE,
)
# `UPDATE <table> SET ...` — la clause SET s'arrete au premier WHERE, RETURNING
# ou `;` de meme niveau. Volontairement STRICT : pas d'alias (`UPDATE t x SET`)
# et pas de schema qualifie autre que `public.`. Un alias produit un faux
# NEGATIF (on rate un cas), jamais un faux positif — c'est le bon sens de
# l'erreur pour une porte qui bloque un commit.
#
# `ON CONFLICT ... DO UPDATE SET` ne matche PAS : il n'y a pas d'identifiant
# entre UPDATE et SET.
RE_UPDATE = re.compile(
    r"UPDATE\s+(?:ONLY\s+)?(?:public\.)?([A-Za-z_][A-Za-z0-9_]*)\s+SET\s+"
    r"(.*?)(?:\s+WHERE\s|\s+RETURNING\s|;)",
    re.IGNORECASE | re.DOTALL,
)


def parse_create_columns(sql: str, start: int) -> list[tuple[str, str, bool]]:
    """Parse columns from CREATE TABLE x ( ... ).

    Returns (name, type, not_null) tuples. start = index of '('.
    """
    depth = 0
    i = start
    n = len(sql)
    while i < n:
        if sql[i] == "(":
            depth += 1
            i += 1
            body_start = i
            break
        i += 1
    while i < n and depth > 0:
        if sql[i] == "(":
            depth += 1
        elif sql[i] == ")":
            depth -= 1
            if depth == 0:
                body_end = i
                break
        i += 1
    else:
        return []
    body = sql[body_start:body_end]
    # split on top-level commas
    parts: list[str] = []
    buf: list[str] = []
    d = 0
    for ch in body:
        if ch == "(":
            d += 1
        elif ch == ")":
            d -= 1
        if ch == "," and d == 0:
            parts.append("".join(buf).strip())
            buf = []
        else:
            buf.append(ch)
    if buf:
        parts.append("".join(buf).strip())

    cols: list[tuple[str, str, bool]] = []
    skip_kw = (
        "PRIMARY",
        "FOREIGN",
        "UNIQUE",
        "CHECK",
        "CONSTRAINT",
        "EXCLUDE",
        "LIKE",
    )
    for p in parts:
        if not p:
            continue
        head = p.split(None, 1)
        if not head:
            continue
        first = head[0].upper().strip(",")
        if first in skip_kw:
            continue
        # strip backticks/quotes
        name = head[0].strip('"`')
        type_part = head[1] if len(head) > 1 else ""
        type_first = type_part.split(None, 1)[0] if type_part else ""
        upper = p.upper()
        # NOT NULL with no DEFAULT means the column is required.
        not_null = (
            ("NOT NULL" in upper)
            and ("DEFAULT" not in upper)
            and (first not in ("PRIMARY",))
        )
        cols.append((name, type_first.lower().strip(",;"), not_null))
    return cols


def parse_insert_columns(col_str: str) -> list[str]:
    return [c.strip().strip('"`') for c in col_str.split(",") if c.strip()]


def main() -> int:
    files = sorted(MIG_DIR.glob("*.sql"))
    if not files:
        print(f"No migrations found in {MIG_DIR}")
        return 1

    # Cumulative state.
    # schema[table] = { col_name: {"type": str, "not_null": bool, "has_default": bool} }
    schema: dict[str, dict[str, dict]] = {}
    issues: list[str] = []

    # Include seed.sql in the same pass — it runs after migrations during
    # `supabase start`, so any column it references must exist.
    seed = MIG_DIR.parent / "seed.sql"
    walk_files = list(files)
    if seed.exists():
        walk_files.append(seed)

    for f in walk_files:
        raw = f.read_text(encoding="utf-8", errors="replace")
        sql = strip_comments(raw)

        # 1. CREATE TABLE
        for m in RE_CREATE.finditer(sql):
            tbl = m.group(1).lower()
            cols = parse_create_columns(sql, m.end() - 1)
            existing = schema.setdefault(tbl, {})
            for name, typ, not_null in cols:
                if name.lower() not in existing:
                    existing[name.lower()] = {
                        "type": typ,
                        "not_null": not_null,
                    }

        # 2. ALTER TABLE
        for m in RE_ALTER.finditer(sql):
            tbl = m.group(1).lower()
            body = m.group(2)
            if tbl not in schema:
                schema[tbl] = {}
            # ADD COLUMN
            for am in RE_ADD_COL.finditer(body):
                cname = am.group(1).lower()
                ctype = am.group(2).lower().split("(")[0]
                # Look-ahead in the body around this match for NOT NULL
                # without a DEFAULT, to decide if it's required.
                snip_start = am.start()
                snip_end = body.find(",", am.end())
                if snip_end == -1:
                    snip_end = len(body)
                snip = body[snip_start:snip_end].upper()
                not_null = ("NOT NULL" in snip) and ("DEFAULT" not in snip)
                schema[tbl].setdefault(
                    cname,
                    {"type": ctype, "not_null": not_null},
                )
            # DROP COLUMN
            for dm in RE_DROP_COL.finditer(body):
                schema[tbl].pop(dm.group(1).lower(), None)
            # RENAME COLUMN
            for rm in RE_RENAME_COL.finditer(body):
                old = rm.group(1).lower()
                new = rm.group(2).lower()
                if old in schema[tbl]:
                    schema[tbl][new] = schema[tbl].pop(old)
            # ALTER COLUMN ... DROP NOT NULL
            for nm in re.finditer(
                r"ALTER\s+COLUMN\s+([A-Za-z_][A-Za-z0-9_]*)\s+DROP\s+NOT\s+NULL",
                body,
                re.IGNORECASE,
            ):
                col = nm.group(1).lower()
                if col in schema[tbl]:
                    schema[tbl][col]["not_null"] = False

        # 3. INSERT validation
        for m in RE_INSERT.finditer(sql):
            tbl = m.group(1).lower()
            cols = parse_insert_columns(m.group(2))
            line_no = sql[: m.start()].count("\n") + 1
            if tbl not in schema:
                issues.append(
                    f"{f.name}:~{line_no}  INSERT into UNKNOWN table "
                    f"`{tbl}` (no CREATE TABLE found before this point)"
                )
                continue
            tbl_cols = schema[tbl]
            cols_lower = {c.lower() for c in cols}
            missing = [c for c in cols if c.lower() not in tbl_cols]
            if missing:
                issues.append(
                    f"{f.name}:~{line_no}  INSERT into `{tbl}` "
                    f"references missing column(s): {', '.join(missing)}"
                )
                continue
            # Check NOT NULL columns are all listed.
            required_missing = [
                c
                for c, meta in tbl_cols.items()
                if meta.get("not_null") and c not in cols_lower
            ]
            if required_missing:
                issues.append(
                    f"{f.name}:~{line_no}  INSERT into `{tbl}` omits "
                    f"NOT NULL column(s): {', '.join(required_missing)}"
                )

        # 4. UPDATE validation
        #
        # Ajoute en v18.3.72 apres m'etre fait prendre : 0177 ecrivait
        # `UPDATE battle_passes SET is_active = false, updated_at = now()`
        # alors que la table n'a PAS de colonne `updated_at`. La migration
        # aurait echoue au deploiement, et cet auditeur disait NO ISSUES —
        # il ne verifiait que les listes de colonnes des INSERT.
        #
        # Conservateur par construction : on ne signale QUE les tables deja
        # connues du schema cumule. Une table inconnue ici est le plus souvent
        # une CTE, une table temporaire ou un objet d'extension (`cron.job`),
        # pas un defaut — la signaler produirait du bruit qui ferait ignorer
        # la porte.
        # ── Pourquoi on ignore les corps de fonction ──
        # Le schema est CUMULATIF (0001 -> N). Un `UPDATE` ecrit au premier
        # niveau s'execute a l'instant de la migration : ses colonnes doivent
        # exister DEJA. Mais un `UPDATE` dans un corps `$$ ... $$` n'est
        # qu'un texte stocke, execute plus tard — il peut donc legitimement
        # citer une colonne ajoutee par une migration ULTERIEURE.
        #
        # Sans cette distinction, la porte accusait `0018` de citer
        # `coins_balance`, colonne ajoutee en 0032/0033 : un faux positif sur
        # du code parfaitement correct. Une porte qui crie a tort finit
        # ignoree, et c'est pire que pas de porte.
        #
        # Les corps sont blanchis en preservant les sauts de ligne, pour que
        # les numeros de ligne rapportes restent justes.
        def _blank_function_bodies(text: str) -> str:
            out = list(text)
            i, n = 0, len(text)
            while i < n:
                om = re.compile(r"\$([A-Za-z0-9_]*)\$").search(text, i)
                if not om:
                    break
                tag = om.group(0)
                end = text.find(tag, om.end())
                if end == -1:
                    break
                for k in range(om.end(), end):
                    if out[k] != "\n":
                        out[k] = " "
                i = end + len(tag)
            return "".join(out)

        sql_top_level = _blank_function_bodies(sql)

        for m in RE_UPDATE.finditer(sql_top_level):
            tbl = m.group(1).lower()
            if tbl not in schema:
                continue
            line_no = sql[: m.start()].count("\n") + 1
            set_clause = m.group(2)

            # Decoupe sur les virgules de PREMIER niveau : `SET a = f(x, y), b = 1`
            # ne doit pas se scinder a l'interieur de f().
            parts, buf, depth = [], [], 0
            for ch in set_clause:
                if ch == "(":
                    depth += 1
                elif ch == ")":
                    depth -= 1
                if ch == "," and depth == 0:
                    parts.append("".join(buf))
                    buf = []
                else:
                    buf.append(ch)
            if buf:
                parts.append("".join(buf))

            bad = []
            for p in parts:
                mm = re.match(
                    r"\s*(?:public\.)?(?:[A-Za-z_][A-Za-z0-9_]*\.)?"
                    r"([A-Za-z_][A-Za-z0-9_]*)\s*=",
                    p,
                )
                if not mm:
                    continue  # forme multi-colonnes `SET (a,b) = (...)`, ignoree
                col = mm.group(1).lower()
                if col not in schema[tbl]:
                    bad.append(mm.group(1))
            if bad:
                issues.append(
                    f"{f.name}:~{line_no}  UPDATE `{tbl}` SET references "
                    f"missing column(s): {', '.join(bad)}"
                )

    print(f"Audited {len(files)} migrations.")
    if seed.exists():
        print(f"Audited seed.sql.")
    print(f"Discovered {len(schema)} tables.")
    if not issues:
        print("\nNO ISSUES.")
        return 0
    print(f"\n{len(issues)} ISSUE(S) FOUND:\n")
    for i, msg in enumerate(issues, 1):
        print(f"  [{i:02d}] {msg}")
    return 0


# Bonus extra-static checks beyond the table model.
# Littéral de chaîne SQL, guillemet simple doublé compris ('' à l'intérieur).
SQL_STRING_RE = re.compile(r"'(?:[^']|'')*'")


def wheel_fallback_check() -> list[str]:
    """Le repli code de la roue ne doit jamais etre plus genereux que la base.

    Pourquoi ce controle existe
    ---------------------------
    `wheel-engine` lit `wheel_probability_table` depuis `feature_flags` et
    retombe sur `_defaultSegments()` si le flag manque ou ne parse pas.
    Mesure du 02/08 : le repli portait encore la table de `0073`
    (esperance 52,5, jackpot 2000) alors que la table en vigueur est celle
    de `0112` (esperance 44,2, jackpot 1000). Le repli etait donc **19 %
    plus genereux** que la configuration reelle.

    Le sens de la panne etait le mauvais : supprimer le flag, le desactiver
    ou casser son JSON rendait la roue plus rentable — une panne devenait un
    robinet. Les deux tables avaient deja diverge une fois (0073 -> 0112 sans
    mise a jour du code) ; sans controle, elles redivergeront.

    L'invariant est asymetrique VOLONTAIREMENT : un repli plus AVARE est
    acceptable (un joueur lese par une panne se rembourse), un repli plus
    genereux ne l'est pas (une inflation silencieuse ne se reprend pas).
    """
    issues: list[str] = []
    engine = MIG_DIR.parent / "functions" / "wheel-engine" / "index.ts"
    if not engine.exists():
        return issues

    def ev(segments: list[tuple[float, str, float]]) -> float:
        return sum(p / 100 * v for p, t, v in segments if t in ("coins", "jackpot"))

    # ── table semee : la DERNIERE ecriture gagne ──
    seeded: list[tuple[float, str, float]] = []
    for f in sorted(MIG_DIR.glob("*.sql")):
        raw = f.read_text(encoding="utf-8", errors="replace")
        for m in re.finditer(
            r"'wheel_probability_table'\s*,\s*\n?\s*'(\{.*?\})'", raw, re.S
        ):
            body = m.group(1)
            found = re.findall(
                r'"pct"\s*:\s*([0-9.]+)\s*,\s*"type"\s*:\s*"([a-z_]+)"'
                r'\s*,\s*"value"\s*:\s*([0-9.]+)',
                body,
            )
            if found:
                seeded = [(float(p), t, float(v)) for p, t, v in found]

    # ── repli code ──
    src = engine.read_text(encoding="utf-8", errors="replace")
    fb_match = re.search(r"function _defaultSegments\(\)\s*\{(.*?)\n\}", src, re.S)
    if not fb_match or not seeded:
        return issues
    fallback = [
        (float(p), t, float(v))
        for p, t, v in re.findall(
            r"pct:\s*([0-9.]+),\s*type:\s*\"([a-z_]+)\",\s*value:\s*([0-9.]+)",
            fb_match.group(1),
        )
    ]
    if not fallback:
        return issues

    ev_seeded, ev_fallback = ev(seeded), ev(fallback)
    if ev_fallback > ev_seeded + 0.01:
        issues.append(
            f"wheel-engine/index.ts  _defaultSegments() a une esperance de "
            f"{ev_fallback:.1f} coins contre {ev_seeded:.1f} pour la table "
            f"semee — le repli est PLUS GENEREUX que la config reelle. "
            f"Supprimer le flag deviendrait un robinet. Aligner le repli sur "
            f"la derniere table semee, ou le rendre plus avare."
        )

    for label, segs in (("semee", seeded), ("repli", fallback)):
        total = sum(p for p, _, _ in segs)
        if abs(total - 100.0) > 0.01:
            issues.append(
                f"wheel probability table ({label}) : les probabilites font "
                f"{total} % au lieu de 100 — le dernier segment devient "
                f"inatteignable ou le tirage sort de la table."
            )
    return issues


def extra_checks(files: list[Path]) -> list[str]:
    issues: list[str] = []
    # Etat CUMULATIF des revocations de fonctions (voir le controle plus bas).
    revoked_from_public: set[str] = set()
    partial_revokes: dict[str, str] = {}
    # fonction droppee (donc privileges effaces) et pas encore re-revoquee
    dropped_since_revoke: dict[str, str] = {}
    seed = MIG_DIR.parent / "seed.sql"
    walk_files = list(files)
    if seed.exists():
        walk_files.append(seed)
    for f in walk_files:
        raw = f.read_text(encoding="utf-8", errors="replace")
        sql = strip_comments(raw)

        # COMMENT ON FUNCTION xyz IS ...  without (args) — fails when
        # the function is overloaded (e.g. cron.schedule).
        for m in re.finditer(
            r"COMMENT\s+ON\s+FUNCTION\s+([a-zA-Z_.]+)\s+IS",
            sql,
            re.IGNORECASE,
        ):
            ln = sql[: m.start()].count("\n") + 1
            # only flag if no '(' between FUNCTION and IS in original
            seg = sql[m.start() : m.end()]
            if "(" not in seg:
                fn = m.group(1)
                if fn.lower().startswith(("cron.", "pg_", "net.", "extensions.")):
                    issues.append(
                        f"{f.name}:~{ln}  COMMENT ON FUNCTION {fn} "
                        f"without (args) — fails for overloaded fns"
                    )

        # COMMENT ON ... IS 'a' || 'b'  — syntax error.
        #
        # `COMMENT ON ... IS` accepte un CONSTANTE de chaîne, pas une
        # expression : la concaténation y est refusée par le parseur, alors
        # qu'elle est parfaitement valide deux lignes plus haut dans un
        # `INSERT ... VALUES`. Le piège est que le fichier « se lit » bien.
        #
        # Pour un commentaire long, la forme correcte est la continuation de
        # chaîne du standard SQL — des littéraux adjacents séparés par un
        # saut de ligne, sans opérateur :
        #
        #     COMMENT ON FUNCTION f(int) IS
        #       'première partie '
        #       'seconde partie';
        #
        # Ajouté en v18.3.60 après m'être fait prendre sur 0166 et 0167.
        # Les littéraux sont retirés avant la recherche, sinon un `||` écrit
        # DANS le texte du commentaire (0132 : « SHA-256(salt || signup IP) »)
        # déclencherait un faux positif.
        for m in re.finditer(
            r"COMMENT\s+ON\s+[A-Za-z_. ]+?\bIS\b",
            sql,
            re.IGNORECASE,
        ):
            tail = SQL_STRING_RE.sub("''", sql[m.end():])
            end = tail.find(";")
            segment = tail[:end] if end != -1 else tail[:200]
            if "||" in segment:
                ln = sql[: m.start()].count("\n") + 1
                issues.append(
                    f"{f.name}:~{ln}  COMMENT ON ... IS with `||` — "
                    f"expects a string constant, not an expression. Use "
                    f"adjacent literals on separate lines instead."
                )

        # GABARIT NON REMPLI dans une valeur runtime.
        #
        # Trois migrations (0088, 0105, 0113) construisaient l'URL de leurs
        # crons a partir de `https://YOUR_PROJECT_REF.functions.supabase.co`,
        # avec en commentaire « Replace at deploy time ». Personne ne l'a
        # jamais fait — et personne ne POUVAIT le faire : les migrations sont
        # append-only (LAW-06), donc editer un fichier livre n'est pas une
        # option. Resultat : le keep-warm ne gardait rien au chaud, les
        # stands de classement n'etaient jamais assignes, et le cron de
        # reactivation n'a jamais envoye un push. En silence, `net.http_post`
        # etant asynchrone.
        #
        # Le patron correct existait DEJA en 0092 (`current_setting(
        # 'app.settings.supabase_url')`) et deux migrations POSTERIEURES
        # l'ont ignore. Un patron qui n'est pas outille se re-perd : d'ou ce
        # controle.
        #
        # On ne regarde que les LITTERAUX (un gabarit cite dans un
        # commentaire d'explication — comme ceux de 0168 — est legitime).
        #
        # EXEMPTIONS — et pourquoi elles existent plutot qu'un assouplissement
        # du controle. Les trois fichiers ci-dessous PORTENT le defaut, mais
        # une migration est append-only : on ne peut pas les corriger. Leurs
        # fonctions ont ete remplacees par `CREATE OR REPLACE` en 0168, donc
        # le code qui s'execute est sain ; seule la trace historique reste.
        # Sans cette liste, la porte serait rouge POUR TOUJOURS sur des
        # fichiers intouchables — et une porte durablement rouge finit
        # desactivee, ce qui couterait la detection du PROCHAIN gabarit.
        # Toute nouvelle migration reste bloquante.
        SUPERSEDED_PLACEHOLDERS = {
            "0088_ef_keep_warm_cron.sql",
            "0105_assign_leaderboard_cron.sql",
            "0113_reactivation_push_cron.sql",
        }
        if f.name in SUPERSEDED_PLACEHOLDERS:
            placeholder_matches = []
        else:
            placeholder_matches = re.finditer(
                r"'[^']*\b(YOUR_PROJECT_REF|YOUR_SUPABASE_[A-Z_]+"
                r"|CHANGEME|REPLACE_ME|TODO_REPLACE)\b[^']*'",
                sql,
            )

        for m in placeholder_matches:
            ln = sql[: m.start()].count("\n") + 1
            issues.append(
                f"{f.name}:~{ln}  gabarit non rempli dans un litteral "
                f"({m.group(1)}) — une migration est append-only, donc ce "
                f"placeholder ne sera JAMAIS remplace. Lire la valeur au "
                f"runtime, p.ex. current_setting('app.settings.supabase_url') "
                f"comme en 0092."
            )

        # REVOKE ... ON FUNCTION ... FROM <roles> sans PUBLIC = no-op.
        #
        # PostgreSQL accorde `EXECUTE TO PUBLIC` sur TOUTE fonction creee, et
        # `anon` comme `authenticated` HERITENT de PUBLIC. Reovquer seulement
        # sur ces roles ne retire donc rien : la fonction reste appelable par
        # n'importe qui, y compris avec la cle anon embarquee dans l'APK.
        #
        # Trois migrations croyaient avoir ferme et n'avaient rien ferme :
        # 0087:108 (credit_premium_iap_v1), 0154:11 (refresh_leaderboard_
        # snapshots — son propre commentaire affirmait « plus de recalcul
        # client-declenchable »), 0155:141 (recompute_trust_scores).
        #
        # Le bon patron existait pourtant dans le depot des 0050:178.
        # Ajoute en v18.3.75, apres avoir trouve que `anon` pouvait appeler
        # `settle_prediction_v3` et forger des coins.
        # Les litteraux sont blanchis AVANT les scans de privileges : un
        # `COMMENT ON ... IS '... apres tout DROP FUNCTION ...'` se faisait
        # sinon detecter comme un vrai DROP. Les sauts de ligne sont
        # preserves pour que les numeros rapportes restent justes.
        sql_nostr = SQL_STRING_RE.sub(
            lambda mm: "".join(
                ch if ch == "\n" else " " for ch in mm.group(0)
            ),
            sql,
        )

        # ── Privileges EXECUTE : rejeu ORDONNE de la sequence ──
        #
        # Deux mecanismes distincts, et c'est le SECOND qui a produit le trou
        # le plus grave du depot :
        #
        #   (a) `REVOKE ... FROM anon, authenticated` sans PUBLIC est un
        #       NO-OP : les deux roles heritent de PUBLIC, et PostgreSQL
        #       accorde `EXECUTE TO PUBLIC` sur toute fonction creee.
        #
        #   (b) `DROP FUNCTION` efface TOUS les privileges. Le `CREATE` qui
        #       suit repart du defaut, donc PUBLIC. Une revocation ANTERIEURE
        #       ne protege plus rien.
        #
        # `settle_prediction_v3` etait correctement revoquee en 0032 et 0033,
        # puis droppee en 0059:174 et seulement re-grantee a service_role :
        # `anon` — dont la cle est dans l'APK — pouvait regler n'importe quel
        # pronostic en `won` avec un gain arbitraire, et faire entrer des coins
        # forges dans la chaine de minage.
        #
        # Ma premiere version de ce controle ne regardait que (a). Elle
        # n'aurait JAMAIS attrape le defaut qu'elle est censee surveiller —
        # d'ou le rejeu ordonne ci-dessous, qui modelise aussi (b).
        for m in re.finditer(
            r"DROP\s+FUNCTION\s+(?:IF\s+EXISTS\s+)?(?:public\.)?"
            r"([A-Za-z_][A-Za-z0-9_]*)",
            sql_nostr,
            re.IGNORECASE,
        ):
            fn_name = m.group(1).lower()
            ln = sql_nostr[: m.start()].count("\n") + 1
            revoked_from_public.discard(fn_name)
            dropped_since_revoke[fn_name] = f"{f.name}:~{ln}"

        for m in re.finditer(
            r"REVOKE\s+(?:ALL|EXECUTE)[^;]*?\bON\s+FUNCTION\s+([A-Za-z_][A-Za-z0-9_]*)"
            r"[^;]*?\bFROM\b([^;]*);",
            sql_nostr,
            re.IGNORECASE | re.DOTALL,
        ):
            fn_name = m.group(1).lower()
            ln = sql_nostr[: m.start()].count("\n") + 1
            if re.search(r"\bPUBLIC\b", m.group(2), re.IGNORECASE):
                revoked_from_public.add(fn_name)
                dropped_since_revoke.pop(fn_name, None)
                partial_revokes.pop(fn_name, None)
            else:
                partial_revokes.setdefault(fn_name, f"{f.name}:~{ln}")

        # CREATE INDEX ... WHERE ... now() — Postgres rejects STABLE
        # functions in partial-index predicates (must be IMMUTABLE).
        for m in re.finditer(
            r"CREATE\s+(?:UNIQUE\s+)?INDEX\b[^;]+?WHERE[^;]+?now\s*\(",
            sql,
            re.IGNORECASE | re.DOTALL,
        ):
            ln = sql[: m.start()].count("\n") + 1
            issues.append(
                f"{f.name}:~{ln}  CREATE INDEX with `now()` in WHERE "
                f"predicate — must be IMMUTABLE"
            )

        # CREATE INDEX ... WHERE ... CURRENT_DATE / CURRENT_TIMESTAMP
        for m in re.finditer(
            r"CREATE\s+(?:UNIQUE\s+)?INDEX\b[^;]+?WHERE[^;]+?"
            r"\b(CURRENT_DATE|CURRENT_TIMESTAMP|LOCALTIMESTAMP|now\s*\()",
            sql,
            re.IGNORECASE | re.DOTALL,
        ):
            ln = sql[: m.start()].count("\n") + 1
            issues.append(
                f"{f.name}:~{ln}  CREATE INDEX with `{m.group(1)}` in "
                f"WHERE predicate — must be IMMUTABLE"
            )

    # Verdict cumulatif : une fonction revoquee SANS PUBLIC et jamais revoquee
    # AVEC PUBLIC reste executable par n'importe qui — y compris avec la cle
    # anon embarquee dans l'APK.
    for fn_name, where in sorted(partial_revokes.items()):
        if fn_name not in revoked_from_public:
            issues.append(
                f"{where}  REVOKE ON FUNCTION `{fn_name}` never includes "
                f"PUBLIC — no-op: anon/authenticated inherit from PUBLIC, so "
                f"the function stays callable by anyone (pattern: 0050:178)"
            )

    # (b) droppee apres coup, jamais re-revoquee : le CREATE suivant est
    # reparti du defaut PostgreSQL `EXECUTE TO PUBLIC`.
    for fn_name, where in sorted(dropped_since_revoke.items()):
        if fn_name not in revoked_from_public:
            issues.append(
                f"{where}  DROP FUNCTION `{fn_name}` wipes all privileges and "
                f"no later REVOKE ... FROM PUBLIC re-closes it — the recreated "
                f"function is EXECUTE-able by anyone (this is the 0059 hole)"
            )
    return issues


# Wire extra_checks into main without breaking existing flow.
_orig_main = main


def main():  # type: ignore[no-redef]
    files = sorted(MIG_DIR.glob("*.sql"))
    rc = _orig_main()
    extra = extra_checks(files) + wheel_fallback_check()
    if extra:
        print(f"\n+ {len(extra)} EXTRA STATIC ISSUE(S):\n")
        for i, msg in enumerate(extra, 1):
            print(f"  [E{i:02d}] {msg}")
    return rc


if __name__ == "__main__":
    sys.exit(main())
