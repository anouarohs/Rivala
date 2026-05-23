# RIVALA v18.0.6 → v1.0.0 — Master CTO Sprint Package

**Généré : 2026-05-23**
**Target : hard launch 2026-06-10 (WC2026 kickoff)**
**Source HEAD : 9f55950 (v18.0.5)**

---

## 📦 Contenu du package

| Fichier | Usage |
|---|---|
| `RIVALA_v18_0_6_MASTER_CTO_PROMPT.md` | **Le master prompt complet.** 23 sections, 15 PASSES atomiques, 300+ QA items, hard rules, execution order. À coller dans Claude Code / Kiro / Gemini comme contexte de session. |
| `QUICK_START_PROMPT.md` | Version 1-page condensée. À utiliser quand le master est déjà committé dans le repo et que tu veux relancer une session rapidement. |
| `scripts/i18n_audit.py` | Script Python détecte mojibake / parity / placeholders. PASSE P04. |
| `scripts/rls_audit.sql` | SQL d'audit Supabase RLS + indexes + SECURITY DEFINER. PASSE P07. |

---

## 🚀 Comment utiliser

### Étape 1 — Commit dans le repo
```bash
cd C:\RivalaNoSpace
cp /chemin/vers/RIVALA_v18_0_6_MASTER_CTO_PROMPT.md docs/
cp /chemin/vers/QUICK_START_PROMPT.md docs/
cp /chemin/vers/scripts/i18n_audit.py scripts/
cp /chemin/vers/scripts/rls_audit.sql scripts/
git add docs/RIVALA_v18_0_6_MASTER_CTO_PROMPT.md docs/QUICK_START_PROMPT.md scripts/i18n_audit.py scripts/rls_audit.sql
git commit -m "docs(v18.0.6): master CTO prompt + audit scripts"
git push origin main
```

### Étape 2 — Démarrer une session Claude Code
Ouvre une nouvelle conversation dans Claude Code (ou Kiro) avec ce prompt initial :

```
Anouar Rivala solo founder, sprint v18.0.6 → v1.0.0 production WC2026 launch.

Read in this order:
1. docs/QUICK_START_PROMPT.md (1 min)
2. docs/RIVALA_v18_0_6_MASTER_CTO_PROMPT.md (15 min, full reading required)

Then execute PASS P01 (POWER rebrand). Ping me when ready.

Communication: casual French + EN technical terms. No blabla.
```

### Étape 3 — Exécution séquentielle
Chaque PASSE = 1 commit = 1 doc d'acceptance. L'agent attend ton OK entre chaque PASSE.

```
P01 POWER (2h) → ping
P02 Seed (30min) → ping
P03 Empty states (1h) → ping
P04 i18n (1h30) → ping
P05 Liquid Glass (3h) → ping
P06 Performance (2h) → ping
P07 Supabase audit (2h) → ping
P08 Observability (1h30) → ping
P09 Monetization (3h) → ping
P10 Privacy (1h30) → ping
P11 ASO pack (3h) → ping
P12 CI release (2h) → ping
P13 Web + domaine (2h) → ping
P14 TestFlight + Play (1h) → ping
P15 QA gate (4h) → ping → SUBMIT FOR REVIEW
```

Total ~30h de travail technique. 19 jours = très large marge.

---

## ⚠️ Critical path humain

Ces items NE SONT PAS dans le sprint code, mais sont indispensables. Démarre-les EN PARALLÈLE :

| Item | Cost | Délai | Quand démarrer |
|---|---|---|---|
| Apple Developer Program | $99/an | 3–10 jours review | **D-19, aujourd'hui** |
| Google Play Developer | $25 one-time | < 24h | D-19 |
| LLC US Delaware ou UK Ltd | $50–$500 | 1–5 jours | D-19 |
| D-U-N-S Number | Free | 1–3 jours | D-19 |
| Domaine rivala.app | $12/an | < 1h | D-19 |
| Supabase Pro | $25/mo | Instant | D-15 |
| API-Football Pro | $19/mo | Instant | D-15 |
| Sentry Team | $26/mo | Instant | D-15 |
| Privacy + ToS templates | $50–$200 | < 1 jour | D-12 |
| Trademark RIVALA USPTO | $250–$350 | 8–12 mois (file early) | D-10 |

**Le plus critique : Apple Developer.** Si tu n'as pas commencé l'enrollment d'ici demain, le hard launch slip. Apple peut prendre 10 jours pour valider une identité LLC.

---

## 📊 KPIs locked

| Métrique | Cible D+0 launch | Cible D+30 |
|---|---|---|
| Installs | 1 000 | 10 000 |
| D7 retention | 25 % | maintenu |
| Crash-free rate | 99,5 % | 99,7 % |
| App Store rating | 4,5+ | 4,5+ |
| ARPDAU | $0,015 | $0,030 |
| Premium conversion | 1 % | 1,5 % |

---

## 🚫 Drop list (ne PAS shipper en v1.0.0)

Pour rester focused D-19 :

- Mini-jeux wheel / scratch / shootout (feature-flag OFF, code reste)
- Match Detail mega-screen split (defer v18.1)
- Real stadium photography sourcing (use gradient placeholder)
- $RIV tokenisation work (post-launch v2)
- Voice notes in chat (v18.1)
- Tipster ROI dashboard advanced (v18.1)
- Carrier billing Vodafone Cash / STC Pay (descoped)
- Real club logos (legal risk, never)

---

## 🤝 Support

Si l'agent bloque > 15 min sur un point, il doit **escalate** avec :
- Le contexte précis (commit, file, line)
- Les logs / traces complètes
- 2–3 plans de remédiation

Toi tu tranches. L'agent exécute.

---

**Mantra : Ship in 19 days. Premium AAA+. Zero rejection. Zero placeholder. Zero scope creep.**

— Anouar, solo founder mode. WC2026 wave.
