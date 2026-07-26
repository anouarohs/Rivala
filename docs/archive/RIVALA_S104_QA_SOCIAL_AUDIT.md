# S104 — AUDIT QA SOCIAL (board P0/P1)

> 2026-07-05 · qa-auditor refute-first, 38 cas tracés fichier:ligne (rapport
> complet dans le transcript session). Ce doc = le board actionnable.
> Verdict : le « backend fini » de S103 avait un angle mort — les politiques
> RLS permissives du chat se combinaient en OR.

## ✅ CORRIGÉ CETTE SESSION

| # | Trouvaille (sév) | Fix |
|---|---|---|
| 1 | **Trou permissive-OR chat** : `lounge_write_verified_only` (0008) OR-annulait TOUT `msg_insert_self_rate_limited` (0140) — ban, shadow-ban, self-ownership, burst cap morts sur toutes les rooms non-lounge ; gate lounge mort aussi. + mute perdu au 0120 + shadow-ban sans filtre lecture = no-op (C02-C08, P0/P1) | **0153** : une politique INSERT canonique ANDée (self+ban+shadow+mute+lounge+burst) ; SELECT cache les auteurs shadow-bannés aux autres ; index partiel |
| 2 | **Leaderboard jamais rafraîchi + DoS** : aucun cron n'appelait `refresh_leaderboard_snapshots` (board vide au launch) et GRANT authenticated (0022) = recalcul client-déclenchable (C24-C25, P1) | **0154** : REVOKE authenticated/anon + 3 crons quotidiens (weekly/monthly/global, avant assign-stands) |

## 👤 FOUNDER-GATED (changent l'économie/produit — ne pas appliquer sans décision)

| # | Trouvaille (sév) | Options |
|---|---|---|
| 3 | ✅ **RÉSOLU** (0155, f9bbfc6) : moteur trust_score = ROI odds-weighted + shrinkage bayésien + confidence(volume×ancienneté) − signalements multiplicatifs. Cron 03:13 avant promote 0142. 9 poids tunables via feature_flags. **Reste founder** : calibrer les défauts (seed recherche) sur données réelles — `UPDATE feature_flags`, zéro migration. Doc RIVALA_S104_TRUST_SCORE.md |
| 4 | **Anti-farm referral** : 🔶 **IP réactivée** (544c460 : signup_ip_hash peuplé server-side dans l'EF apply-referral → check ip_cluster de 0132 vivant, burner-farm même-IP throttlé). Reste `device_installations` (same_device hard check) = fingerprint CLIENT Flutter → founder-gated (touche onboarding). + exclure `referral_signup_bonus` de l'auto-mine (0123) — P2 |
| 5 | **Leaderboard = SUM sans normalisation** : le grinder gros-volume-favoris dépasse le skill malgré ×0.7 (C22, P2) | cap de picks comptés/période ou blend bayésien — formule = décision produit |

## ✏️ PETITS RESTES (P2, mécaniques)

- ✅ **CORRIGÉ** (e8fea03) : `assign-leaderboard-stands` lisait la table
  inexistante `tipster_of_the_week` → lit `totw_weeks.winner_user_id`. Les
  scopes country/league restent non écrits mais dégradent proprement
  (stands vacants, pas de crash) — scopes = feature future.
- ✅ **CORRIGÉ** (a2007b4) : Lounge « write-dead » — composer visible pour
  verified/sponsor/founder (myRoleProvider) + bannière localisée ×3.
- Bypass payé sans plafond/minute pendant la fenêtre (trigger 0098:53) —
  le ceiling 16/10s de 0153 le couvre désormais côté RLS.
- SSV rewarded-ad du bypass = stub longueur≥8 (ADX-035 différé).
- Label semaine TOTW : WEEK vs ISOYEAR (0064:145) — cosmétique.

## ✅ SAIN (vérifié, rien à faire)
TOTW anti double-vote + reward idempotent · reaction boosts (FOR UPDATE +
caps) · amplification (gates complets) · notifs trilingues résolues par
locale · self-referral bloqué 2 chemins · trigger de pacing chat (0098).
