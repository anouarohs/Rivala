# S104 B16 — Le moteur de trust_score (recherche + décision)

> 2026-07-05 · Migration `0155`. Débloque l'économie verified (le gate 0142
> `trust_score>=60` tournait à vide car la colonne n'était jamais calculée).
> Recherche scout citée (OLBG, Metaculus, arXiv 2604.08251, IMDb Bayes,
> Stack Overflow) — condensée ici pour ne jamais re-scraper.

## Le piège que ça évite (arXiv 2604.08251)
Le **win-rate brut est farmable** : spammer des favoris à 1.15 donne ~85% de
réussite mais il faut gagner >86.9% pour être rentable → net-négatif tout en
dominant un classement au win-rate. La donnée réelle : des influenceurs à
« 60-70% » perdent de l'argent une fois la cote prise en compte. **Le signal
de skill = le ROI/yield, jamais le strike-rate.**

## La formule (0155, poids dans feature_flags)
```
edge(pick réglé, avec cote) = gagné ? (cote − 1) : −1        # P&L en unités
roi = avg(edge)                                              # ROI/pick
bayes_roi = (n/(n+m))·roi + (m/(n+m))·0                      # shrinkage → 0
confidence = min(1, ln(1+n)/ln(1+200)) · min(1, jours/90)   # volume × ancienneté
raw = 50 + clamp(bayes_roi/0.12, −1, 1)·45·(0.40 + 0.60·confidence)
trust = clamp( raw · (1 − report_frac·0.5), 0, 100 )         # signalements ×multiplicatif
```
- **Skill = seule voie** : bayes_roi ~0 (favori-spam) → trust reste ~50, jamais 60.
- **Volume/ancienneté amplifient** un edge réel via `confidence`, n'en fabriquent pas.
- **Shrinkage m=50** (médiane conseillée) : 5/5 sur un rookie ne bat pas 200 picks à +ROI.
- **Volume saturant** (ln, V_sat=200) : spammer au-delà de 200 picks n'ajoute rien.
- **Signalements multiplicatifs** : 3 signalements actionnés → score ×0.5 → un
  tipster signalé plafonne ~50, ne peut plus être vérifié (modèle downvote SO).

## Poids tunables (feature_flags — ajuste sans code)
| Flag | Défaut | Effet |
|---|---|---|
| trust_base | 50 | départ neutre |
| trust_span | 45 | amplitude du skill |
| trust_roi_target | 0.12 | ROI/pick qui sature le skill |
| trust_bayes_m | 50 | prudence petit échantillon (↑ = plus conservateur) |
| trust_vol_sat | 200 | picks où le volume sature |
| trust_tenure_days | 90 | jours d'ancienneté saturants |
| trust_conf_floor | 0.40 | part du skill créditée sans confidence |
| trust_report_cap | 0.5 | facteur ×score à pleine pénalité |
| trust_report_sat | 3 | signalements actionnés = pénalité max |

## Ce que ça débloque
Le cron `recompute_trust_daily` (03:13 UTC) écrit `trust_score`, 10 min avant
`promote_tipsters_daily` (0142, 03:23) → les tipsters méritants franchissent
enfin le gate 60 → badge vérifié + lounge (débloqué en a2007b4) + amplification.

## Sécurité
N'écrit QUE `profiles.trust_score` — jamais `coins_balance`, aucun mint, aucun
backfill de solde. Réversible (retirer l'entrée cron). SECURITY DEFINER,
REVOKE authenticated. Append-only (LAW-06).

## Décision founder restante
Les défauts sont des valeurs de départ (recherche = seed, pas fitté sur données
réelles). À calibrer après quelques semaines de picks réels : `m`, `roi_target`,
et le seuil de vérification (le gate 60 ≈ top 25-30% attendu). Tout se règle par
`UPDATE feature_flags` — zéro nouvelle migration.
