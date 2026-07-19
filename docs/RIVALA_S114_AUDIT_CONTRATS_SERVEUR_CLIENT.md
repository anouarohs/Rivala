# S114 — Audit des contrats SERVEUR ↔ CLIENT (valeurs économiques)

> Rendu du sous-agent `qa-auditor`, **re-vérifié à la main** sur les points P0
> avant d'être retenu. Périmètre : les 10 systèmes économiques, migrations
> `0017→0155`, 5 Edge Functions, `app/lib`.
> **État au commit `6a16644`.**

## Le constat qui prime sur tous les autres

La doctrine du projet dit « l'économie est **server-authoritative** ». Elle ne
l'est pas.

| # | Trou | Preuve | Statut |
|---|---|---|---|
| **D1** | `profiles` UPDATE a une policy `USING (auth.uid() = id)` **sans `WITH CHECK` ni revoke colonne** → tout porteur de JWT peut `PATCH /profiles?id=eq.<soi>` avec `coins_balance: 1e9` ou `division: 'icon'` | `0121_*.sql:31-35` (déf. vivante ; `0002:18` idem) | ✅ **FERMÉ `6f1a82d`** (`0156`) |
| **D1b** | **Trou jumeau non vu au premier audit** : la policy INSERT (`0121:37-39`) a un `WITH CHECK` mais **aucune restriction de colonne non plus** → auto-`INSERT` d'un solde à la création du profil. Fermer UPDATE seul n'aurait rien fermé. | `0121:37-39` | ✅ **FERMÉ `6f1a82d`** (`0156`) |
| **D2** | Le client **frappe sa propre monnaie** : `upsert profiles {'coins_balance': 500}` à l'inscription — hors `credit_coins`, hors `coin_transactions`, donc **hors chaîne `mining_blocks`** | `auth_repository.dart:113` ; dev-login `login_panels.dart:250` (5000) | ✅ **FERMÉ `6f1a82d`** |
| **D3** | Boutique de coins morte : `.order('ordering')` sur une colonne inexistante → 400 → méthode qui lève → 0 pack affiché | `iap_repository.dart` vs `0007:46-55` | ✅ **CORRIGÉ `6a16644`** |
| **D5** | POWER : `claim(adWatched: true)` en dur, **aucune pub jamais diffusée**, serveur paie ×1.0 sur parole du client. **Précision au correctif** : la ligne citée était du code mort (HomePowerChip, 0 import) — le chemin vivant était `my_club_card.dart` → `claim()` sans argument → **défaut `adWatched = true` du service**. Le défaut était le bug. | `power_service.dart:157` ; `0130:260` | ✅ **FERMÉ `a18d7f6`** — `showRewardedFlow()` (earned réel), défaut `false`, skip = ×`power_skip_ad_factor` ; HomePowerChip supprimé ; UX deux chemins câblée `938e2e8` |

⚠️ **`0156` n'a pas été appliquée sur une vraie base** (pas de connexion Postgres
en session). Elle est relue et cohérente avec le schéma cumulé, mais le
comportement exact du `SET` d'`ON CONFLICT` généré par PostgREST reste le point
le moins certain — **à valider sur un environnement de staging avant prod**.

**Tous les P0 sont fermés.** Durcissement restant (P2, founder-gated) : la
vérification d'impression **côté serveur** (SSV AdMob ou ledger type
`ad_reward_claims`) — aujourd'hui le client est honnête par construction
(`showRewardedFlow` est la seule source du booléen), mais un client modifié
peut toujours mentir ; seul le serveur peut le rendre impossible.

## Divergences d'affichage — le client ment au joueur

Ordre = coût pour la confiance, pas difficulté.

| # | Système | Affiché | Versé / réel | Réf. |
|---|---|---|---|---|
| D6 | Inscription | « +50 coins de bienvenue » | **0** (aucun trigger serveur n'existe ; `coins_balance` DEFAULT 0) | `app_router.dart:569` vs `0038:9` |
| D7 | Parrainage | 500 au parrain / 200 au filleul | **250 / 100**, et le 2ᵉ tombe à l'application du code, pas à la 1ʳᵉ victoire | `referral_card.dart:72` vs `0132:139`, `0049:241` |
| D8 | Streak | bonus **50** | escalator réel **10 → 200** selon le jour (J1 = 10, soit ×5 de trop) | `arena_streak_banner.dart:25-27` vs `0152:135-141` |
| ~~D9~~ | ~~Roue~~ | ~~`+50 / +100 / +250 / MYSTERY`~~ | ✅ **CORRIGÉ `5274fa1`** — la face ET l'angle d'arrêt descendent de la table serveur ; le 9ᵉ segment existe, le 45° en dur est devenu inexprimable | `wheel_segments.dart` |
| D10 | Scratch | cooldown **24 h** | flag **12 h** → 1 gratuit/jour perdu | `scratch_card_screen.dart:74` vs `0073:12` |
| D11 | Avatar `referee` | **gratuit (0)** | débité **500** par `cosmetic_price_floor` | `avatar_repository.dart:68` vs `0135:146-148` |
| D13 | Divisions | icon = **500** victoires ; aucun taux de réussite | icon = **300** ; **chaque palier exige un win-rate** (30→60 %) jamais montré | `divisions_screen.dart:19` vs `0032:203-218` |
| D14 | Missions | « double coins on qualification matches » | **règle inexistante côté serveur** (+ copy WC2026 interdite S97) | `missions_views.dart:160,171-172` |

**D12 est une fuite serveur, pas client** : `shootout-engine:72` fait
`min(free_shots_today, cap)` sur un compteur qui part de **5** et décrémente —
`min(5,3)=3>0` reste « gratuit », donc le flag `shootout_free_cap_per_day=3`
**ne mord jamais** et 5 tirs sont réellement offerts.

## Ce que le serveur sait et que l'écran ne dit pas

- Roue : le **9ᵉ segment** (10 coins, 2 %) n'existe pas dans le painter ; jackpot
  **1000** jamais chiffré ; cooldown gratuit **72 h** jamais affiché.
- Divisions : l'exigence de **win-rate** — un joueur à 150 W / 40 % ne montera
  jamais et l'UI ne lui dira jamais pourquoi.
- Streak : les multiplicateurs POWER **×1.2 → ×2.5** (`0130:236-242`) — le levier
  de rétention n°1, invisible.
- Premium : le bonus **×1.5** sur POWER, absent du paywall ; et
  `activate_premium_coins_v1` (premium à **5000 coins**, `0074:42`) n'a **aucun
  bouton**.
- Parrainage : les états `fraud` / `review` (parrain non payé) n'ont aucun retour UI.

## Flags financés puis jamais branchés

`signup_bonus_coins` 500 · `welcome_bonus_coins` 100 · `first_win_bonus_coins`
500 · `mission_daily_reward_cap` 200 · `quiz_daily_reward_coins` 50 ·
`shootout_free_limit` 5 (doublon) · `premium_monthly_coins_cost` 5000 ·
`cosmetic_price_*` · `contest_entry_cost` 250 · `ad_coin_topup_amount` 50 ·
`ad_derby_dd_discount_pct` 50 · `store_lead_with` · `coin_packs_role`
→ **0 lecteur, ni SQL ni Edge Function ni Dart.**

Et `streak_daily_bonus` = 50 est **lu par le client mais par aucune fonction
serveur** : c'est la source exacte de D8.

## Le patron à généraliser (il existe déjà, il est bon)

`rewarded_ad_banner.dart:350-383` — lit le flag **et** l'état réel serveur, avec
un fallback aligné sur la valeur semée. Le **Derby** est le seul système où prix
et récompenses descendent intégralement du serveur
(`derby_repository.dart:100`). Tout le reste code ses prix en dur : sur les 14
flags que `app/lib` lit, **aucun** n'est un prix ou une récompense.

## Ordre d'attaque — état

1. ✅ **D1 + D1b + D2** — `0156` : `WITH CHECK` + GRANT au niveau colonne sur
   UPDATE **et** INSERT, mint client supprimé. *(à valider en staging)*
2. ✅ **D3** — boutique de coins ressuscitée.
3. ✅ **D9** — roue pilotée par le serveur.
4. ⏭️ **D6/D7/D8/D10/D11** — aligner le reste de l'affichage sur le serveur. Ce
   lot recoupe exactement l'intégration visuelle en cours (scratch, streak,
   parrainage, avatars). **D6 est déjà résolu par construction** : il n'y a plus
   de bonus d'inscription à mentir dessus — reste à retirer la célébration
   « +50 » de `app_router.dart:569`.
5. ⏭️ **D5** — le dernier P0. Décision founder.
6. ⏭️ **D12/D13/D14** — fuite shootout, seuils divisions + win-rate, copy WC2026.

---
*Méthode : chaque ligne est citée `fichier:ligne`. Les P0 ont été re-vérifiés
manuellement ; D3 l'a été jusqu'au schéma complet des migrations avant correction.*
