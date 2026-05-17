# RIVALA — Brand Voice Guide

**Owner**: Anouar Ohsain · **Last updated**: 2026-05-17
**Applies to**: all user-facing copy (app, push, ASO, web, social)

---

## Core principles

| #   | Principle                     | Do                                           | Don't                                               |
| --- | ----------------------------- | -------------------------------------------- | --------------------------------------------------- |
| 1   | **Direct over decorative**    | "Predict every match. Climb every division." | "Embark on a thrilling journey of football fandom." |
| 2   | **Rivalry-positive**          | "Ton rival est un fan comme toi."            | "Écrase tes ennemis."                               |
| 3   | **No gambling promises**      | "100% virtual coins, no real money."         | "Win big!", "Jackpot!", "Cash out!"                 |
| 4   | **Second-person direct (tu)** | "Verrouille ton pick."                       | "L'utilisateur peut verrouiller son pick."          |
| 5   | **Sentence-case preferred**   | "Continuer" / "Voir tout"                    | "CONTINUER" (exception: badge labels)               |

---

## Tone spectrum

| Context                        | Tone                          | Example                                        |
| ------------------------------ | ----------------------------- | ---------------------------------------------- |
| **Hype** (goal, win, streak)   | Celebratory, short, punchy    | "BUT ! +200 R-Coins"                           |
| **Insight** (stats, H2H, IA)   | Factual, confident, concise   | "Maroc 68% win probability"                    |
| **FOMO** (limited, expiring)   | Urgent but honest             | "Dernière chance — pack WC2026 expire dans 2h" |
| **Reward** (coins, XP, badge)  | Warm, congratulatory          | "Badge débloqué : Prédicteur d'élite"          |
| **Error** (failure, network)   | Empathetic, solution-oriented | "Connexion perdue. On réessaie ?"              |
| **Empty** (no data, first use) | Encouraging, action-oriented  | "Aucun pick encore. Fais ton premier !"        |

---

## Banned words (Apple 5.3.4 + BRAND.md LAW-13)

Never use in any user-facing surface:

`bet` · `betting` · `wager` · `gamble` · `gambling` · `jackpot` · `odds` ·
`parier` · `pari` · `mise` · `cote` · `gain réel` · `cashout` · `retrait` ·
`مراهنة` · `قمار` · `رهان`

---

## Locale inflection

| Locale | Person                     | Formality          | Notes                                |
| ------ | -------------------------- | ------------------ | ------------------------------------ |
| FR     | `tu` (2nd person singular) | Informal, friendly | No vouvoiement                       |
| EN     | `you` (2nd person)         | Casual, direct     | US-English spelling                  |
| AR     | 3rd person or imperative   | Slightly formal    | MSA base, Maghrebi flavor acceptable |

---

## CTA conventions

- Primary CTA: sentence-case, max 3 words, action verb first
  - ✅ "Verrouiller mon pick" · "Voir le match" · "Rejoindre"
  - ❌ "CLIQUEZ ICI" · "SUBMIT" · "GO"
- Secondary CTA: muted, lowercase, max 4 words
  - ✅ "Passer" · "Plus tard" · "Restaurer mes achats"
- Destructive CTA: red accent, explicit consequence
  - ✅ "Supprimer mon compte" · "Confirmer la suppression"

---

## Push notification voice

| Type          | Cadence           | Tone           | Example                                              |
| ------------- | ----------------- | -------------- | ---------------------------------------------------- |
| Match start   | 15min pre-kickoff | Hype           | "Maroc vs Brésil dans 15min — verrouille ton pick !" |
| Pick settled  | Post-match        | Reward/Insight | "Pick correct ! +180 R-Coins"                        |
| Streak danger | D+1 no activity   | FOMO           | "Ta série de 7j est en danger. 1 pick suffit."       |
| Re-engagement | H+18 / D+3        | Warm           | "Le match du jour t'attend. Reviens dans l'arène."   |

Max 1 push/day. Quiet hours 23h-7h enforced via `PushTiming`.

---

## Error copy pattern

```
[Emoji-free] [What happened] · [What to do]
```

Examples:

- "Connexion perdue. Vérifie ton réseau."
- "Solde insuffisant. Recharge tes R-Coins."
- "Match verrouillé. Le kickoff est passé."

---

## Empty state copy pattern

```
[Title: what's missing] + [Subtitle: what to do next]
```

Examples:

- Title: "Aucun pick" · Subtitle: "Fais ta première prédiction sur un match live."
- Title: "Pas encore de badges" · Subtitle: "Complète des missions pour débloquer."

---

## References

- `shared/brand/README.md` — asset inventory + hand-off checklist
- `docs/BRAND.md` — full brand identity (colors, typography, taglines)
- `docs/ASO_METADATA.md` — App Store / Play Store copy
- `scripts/copy_audit.py` — LAW-13 banned-words enforcement
- `app/assets/translations/{fr,en,ar}.json` — runtime i18n keys

---

_Document generated 2026-05-17 · Kiro CTO Master_
